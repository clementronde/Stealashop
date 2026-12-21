--!nocheck
-- Banc lockchase (Cantin 21/12, réserve, lot N5). SCENARIO (posé par run.sh) :
--   on    OwnerWindowExit, UpperGlassBurst et LockChase allumés ;
--   off   les trois coupés : le mini-jeu d'avant (propriétaire arrêté par ses murs, étage sans éclat, textes, HUD intact) ;
--   mut-* « on » avec une ligne du vrai code cassée.
-- Attentes en littéraux. Vitres et étage aux mesures de la place DEV (21/12) : bas de y 1,4 à 22, étage de 24,8 à 38,8, sol de
-- l'étage à 23,65 (corps à 26,6), plans à x ±31,6 et z −39,5, bords de Bounds à ±32 et ±40.
-- Le faux Roblox n'a pas de collisions : « peut traverser » = ses pièces dans GlassThrown et les murs dans GlassThrowBarrier.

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
local ON = SCENARIO ~= "off"
for _, name in { "OwnerWindowExit", "UpperGlassBurst", "LockChase" } do
	setFeature(name, ON)
	setFeature(name .. "Dev", false)
end
setFeature("ShopLock", true)
setFeature("LockTrapGame", true)
setFeature("LockTrapGameDev", false)
for _, name in { "LongLockFactor", "LockPlusFive", "ShopLockFloorButton", "LockShopServerRange", "ShopInsideBackWall" } do
	both(name, false)
end
for _, name in { "LockBrokenDoor", "LockNoCooldown", "LockNoGap", "ShopGlassExitThrough", "ShopGlassRebuildWithInside", "LockExitNoReentry", "ShopGlassThrow" } do
	both(name, true)
end

-- Mutants : une ligne du vrai code cassée.
local function mutate(file, from, to)
	local text = SOURCES[file]
	local a, b = string.find(text, from, 1, true)
	assert(a, `mutant : ligne introuvable dans {file}`)
	SOURCES[file] = string.sub(text, 1, a - 1) .. to .. string.sub(text, b + 1)
end
local TRAP, THROW = "server/Services/LockTrapService.luau", "server/Services/GlassThrowService.luau"
local MUTANTS = {
	["mut-hauteur"] = function() mutate(THROW, "return ShopGlass.AtHeight(bounds, panes, from)", "return panes") end,
	["mut-etage"] = function() mutate(THROW, "table.insert(panes, pane)", "") end,
	["mut-bond"] = function() mutate(TRAP, "from, reach = last, reach + move.Magnitude", "") end,
	["mut-saut"] = function() mutate(TRAP, "burst(record, box, root.Position) -- sorti", "-- sorti") end,
	["mut-retour"] = function() mutate(TRAP, "closePass(chase) -- dehors", "-- dehors") end,
	["mut-delai"] = function() mutate(TRAP, "or now >= chase.EndsAt or", "or") end,
	["mut-dehors"] = function() mutate(TRAP, "want.State ~= STATES.Escaping or plot == nil", "plot == nil and false") mutate(TRAP, "or (want ~= nil and want.State ~= STATES.Escaping)", "") mutate(TRAP, "owners[record.Owner] = { State = STATES.Hunt, EndsAt = record.EndsAt }", "owners[record.Owner] = { State = STATES.Hunt, EndsAt = record.EndsAt } plots[record.Owner] = plot") end,
	["mut-masque"] = function() mutate("client/Controllers/LockTrapController.luau", "HudMask.Pop(MASK_KEY)", "") end,
}
if MUTANTS[SCENARIO] then
	MUTANTS[SCENARIO]()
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
moduleScript(CONTROLLERS:FindFirstChild("UI"), "HudMask", "client/Controllers/UI/HudMask.luau")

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
local GlassThrowService = serverModule("GlassThrowService")
local ShopInside = sharedModule("ShopInside")
WindowService.GetPlotRegen = function()
	return 0
end

local ada = join("Ada", victimProfile())
local eve = join("Eve", newProfile())
local bob = join("Bob", newProfile())
local dan = join("Dan", newProfile())
advance(1.2)

-- Écrans de Clément (noms de StarterGui) chez Eve, la joueuse locale : un masqué par le mini-jeu, un gardé, et le HUD.
local gui = eve.PlayerGui
local function screen(name, parts)
	local made = gui:FindFirstChild(name) or make("ScreenGui", { Name = name, Enabled = true }, gui)
	made.Enabled = true
	for _, part in parts do
		if made:FindFirstChild(part) == nil then
			make("Frame", { Name = part, Visible = true }, made)
		end
		made:FindFirstChild(part).Visible = true
	end
	return made
end
local nextPurchase = screen("UI_NextPurchase", {})
local hotbar = screen("UI_Hotbar", {})
local hud = screen("UI_HUD", { "BottomLeft", "DropButton", "HeistTimer" })
startClient(eve)
local Counter = clientModule("LockTrapController")
advance(0.5)

local plot = shopOf(ada)
local id = windowIdOf(plot)
local S = refsOfShop(plot)
local bounds = plot:FindFirstChild("Bounds")
bounds.CFrame = S.origin * CFrame.new(0, 18.45, 0)
bounds.Size = Vector3.new(64, 36.3, 80)
local function P(x, y, z)
	return S.origin * Vector3.new(x, y, z)
end
local function pane(parent, name, x, y, z, sx, sy, sz, tagged)
	local part = make("Part", { Name = name, Anchored = true, CanCollide = false, Transparency = 0.65, CFrame = S.origin * CFrame.new(x, y, z), Size = Vector3.new(sx, sy, sz) }, parent)
	if tagged then
		addTag(part, "ShopGlass")
	end
	return part
end
local lowL = pane(plot, "Pane_L_01", -31.6, 11.7, -27.6, 0.3, 20.6, 22.4, true)
local lowR = pane(plot, "Pane_R_01", 31.6, 11.7, -27.6, 0.3, 20.6, 22.4, true)
local floor2 = make("Model", { Name = "Floor_2" }, plot)
local frame2 = make("Model", { Name = "Frame_Etage" }, floor2)
local upL = pane(frame2, "Pane_L", -31.6, 31.8, -27.6, 0.3, 14, 22.4, false)
local upR = pane(frame2, "Pane_R", 31.6, 31.8, -27.6, 0.3, 14, 22.4, false)
local upC = pane(floor2, "Pane_Etage_C", 0, 31.8, -39.5, 20, 14, 0.3, false)
for _, d in Workspace:GetDescendants() do
	if d:IsA("BasePart") and d.CollisionGroup == nil then
		d.CollisionGroup = "Default" -- comme dans Roblox (faux Roblox d'a32 : nil)
	end
end
local walls = plot:FindFirstChild("PlotBarrier")

local function serverNow()
	return Workspace:GetServerTimeNow()
end
local function advanceUntil(t)
	if t > serverNow() then
		advance(t - serverNow())
	end
end
local function lock(seconds)
	local ok, reason = SkillTreeService.LockFor(ada, seconds)
	assert(ok, tostring(reason))
	return serverNow()
end
local function unlock()
	plot:SetAttribute("LockedUntil", nil)
	advance(0.3)
end
local function stateOf(player)
	return player:GetAttribute("LockTrapState")
end
local function groupsOf(instance)
	local set = {}
	for _, d in instance:GetDescendants() do
		if d:IsA("BasePart") then
			set[d.CollisionGroup or "(aucun)"] = true
		end
	end
	local names = {}
	for name in set do
		table.insert(names, name)
	end
	table.sort(names)
	return table.concat(names, ",")
end
local function passes(player)
	return groupsOf(player.Character) == "GlassThrown" and groupsOf(walls) == "GlassThrowBarrier"
end
local function holes()
	return remotes("GlassThrow", function(e)
		return e.args[1] == "Hole"
	end)
end
local function lastHole()
	local list = holes()
	return list[#list]
end
local function enter(player, position)
	if not WindowService.IsBroken(id) then
		assert(breakDoor(player, plot, 400), `{player.Name} n'a pas cassé la porte`)
	end
	moveTo(player, position)
end
local function at(player, position)
	return (rootOf(player).Position - position).Magnitude < 0.01
end
local function textOf()
	return Counter.GetState().Text
end

section(`verrou avec Eve dedans, Ada dans sa boutique (passe {SCENARIO})`)
enter(eve, P(-20, 26.6, -27)) -- à l'étage
moveTo(ada, P(0, 3, -27))
advance(0.3)
local t0 = lock(600)
advance(0.3)
check(stateOf(eve) == "Trapped" and stateOf(ada) == "Hunt", "Eve enfermée, Ada « Hunt »")
advanceUntil(t0 + 5.5)
check(textOf() == (if ON then "Locked in! Escape through the window in 10 s" else "Locked in! Escape in 10 s"), `compteur d'Eve à 5,5 s : « {tostring(textOf())} »`)
local v0 = gui:FindFirstChild("LockTrapV0")
local big = if v0 then v0:FindFirstChild("Timer") else nil
check(if ON then big ~= nil and big.Text == "10s" else big == nil, "secondes en grand dans le repli : seulement allumé")
check(nextPurchase.Enabled == not ON and hud.BottomLeft.Visible == not ON, `HUD pendant le décompte : {if ON then "allégé" else "intact"}`)
check(hotbar.Enabled == true and hud.Enabled == true and hud.DropButton.Visible == true and hud.HeistTimer.Visible == true, "barre d'outils, bouton de dépôt et chrono toujours là")
check(groupsOf(ada.Character) == "Default" and groupsOf(walls) == "Default", "pendant le décompte : murs solides, Ada aussi")
advanceUntil(t0 + 14.5)
check(groupsOf(ada.Character) == "Default", "à 14,5 s : Ada ne traverse pas encore")

section("fin du décompte")
advanceUntil(t0 + 15.4)
check(stateOf(eve) == "Escape" and passes(eve), "Eve peut sortir")
check(textOf() == (if ON then "Escape through the window!" else "Smash through a window to escape!"), `texte d'Eve : « {tostring(textOf())} »`)
check(v0:FindFirstChild("Timer") == nil, "plus de secondes en grand")
check(stateOf(ada) == (if ON then "Chase" else "Escaping"), `état d'Ada : {tostring(stateOf(ada))}`)
check(groupsOf(ada.Character) == (if ON then "GlassThrown" else "Default"), "Ada traverse ses vitres : seulement allumé")
check(Counter.Text("Chase", nil, 0) == "Jump through a window to chase them!", "texte du propriétaire")
check(groupsOf(bob.Character) == "Default", "Bob, dehors : rien")

section("Eve saute par la vitre de l'étage")
walkTo(eve, P(-36, 26.6, -27))
advance(0.3)
if ON then
	local hole = lastHole()
	check(#holes() == 1 and hole.args[2] == upL and hole.args[5] == eve and hole.args[7] == true, "la vitre de l'étage éclate, une fois")
	check(hole ~= nil and math.abs(hole.args[3].Y - 27.8) < 0.01, `trou au bas de la vitre de l'étage, bord compris : 24,8 + 0,4 + 2,6 (Y {hole and hole.args[3].Y})`)
else
	check(#holes() == 0, "coupé : rien n'éclate à l'étage (le défaut d'avant)")
end
check(stateOf(eve) == nil and groupsOf(eve.Character) == "Default" and at(eve, P(-36, 26.6, -27)), "Eve dehors, à pied : état et passage retirés")
check(textOf() == nil and gui:FindFirstChild("LockTrapV0") == nil, "texte d'Eve retiré")
check(nextPurchase.Enabled == true and hud.BottomLeft.Visible == true, "HUD rendu tel qu'il était")

section("Ada poursuit")
if ON then
	check(stateOf(ada) == "Chase" and passes(ada), "Eve partie : Ada garde sa sortie")
	walkTo(ada, P(20, 3, -27))
	check(#holes() == 1, "loin de la vitre : rien")
	walkTo(ada, P(33, 3, -27))
	check(#holes() == 2 and lastHole().args[2] == lowR and lastHole().args[5] == ada, "la vitre du bas éclate pour Ada (pas celle de l'étage)")
	check(passes(ada), "encore dans le mur : passage gardé")
	walkTo(ada, P(37, 3, -27))
	advance(0.2)
	check(groupsOf(ada.Character) == "Default" and groupsOf(walls) == "Default", "Ada dehors : ses murs redeviennent solides pour tous")
	check(stateOf(ada) == nil and at(ada, P(37, 3, -27)), "Ada dehors, à pied, plus d'état")
	walkTo(ada, P(32.5, 3, -27))
	check(groupsOf(ada.Character) == "Default" and #holes() == 2, "de dehors : ni passage ni éclat")
	moveTo(ada, P(0, 3, -27)) -- rentrée par sa porte
	advance(0.2)
	check(passes(ada), "rentrée avant 10 s : sortie rouverte")
	advance(10.5)
	check(groupsOf(ada.Character) == "Default" and groupsOf(walls) == "Default" and stateOf(ada) == nil, "10 s après le départ d'Eve : sortie d'Ada refermée")
else
	check(stateOf(ada) == nil and groupsOf(ada.Character) == "Default" and groupsOf(walls) == "Default", "coupé : Ada n'a jamais de passage")
	walkTo(ada, P(31, 3, -27))
	check(#holes() == 0, "coupé : aucune vitre n'éclate pour Ada")
end

section("vitre passée d'un bond entre deux relevés (joueur rapide), en bas")
unlock()
enter(dan, P(-20, 3, -27))
moveTo(bob, P(20, 3, -27))
moveTo(ada, S.outside)
advance(0.3)
local t1 = lock(600)
advanceUntil(t1 + 15.4)
check(stateOf(dan) == "Escape" and stateOf(bob) == "Escape", "Dan et Bob peuvent sortir")
check(stateOf(ada) == "Escaping" and groupsOf(ada.Character) == "Default", "Ada, dehors : « Escaping », aucun passage")
local before = #holes()
moveTo(dan, P(-28, 3, -27))
advance(0.1)
moveTo(dan, P(-34, 3, -27)) -- 6 studs d'un coup, vitre comprise, encore à moins de 3 studs de Bounds
advance(0.1)
check(#holes() == before + (if ON then 1 else 0), `bond court à travers la vitre : {if ON then "elle éclate" else "rien, comme avant"}`)
check(not ON or lastHole().args[2] == lowL, "la vitre de gauche du bas")
moveTo(bob, P(27, 3, -27))
advance(0.1)
moveTo(bob, P(37, 3, -27)) -- 10 studs d'un coup, déjà « dehors »
advance(0.1)
check(#holes() == before + (if ON then 2 else 0), `bond de 10 studs : {if ON then "elle éclate" else "rien, comme avant"}`)
check(stateOf(bob) == nil and groupsOf(bob.Character) == "Default", "Bob dehors")
moveTo(dan, P(-37, 3, -27))
advance(0.3)
check(stateOf(dan) == nil and groupsOf(walls) == "Default", "tous dehors : murs rendus")

section("téléportation, boutique vide, mort d'Ada, fin du verrou")
unlock()
moveTo(eve, S.outside)
moveTo(ada, P(0, 3, -27))
lock(600)
advance(16)
check(stateOf(ada) == nil and groupsOf(ada.Character) == "Default", "verrou sans intrus : Ada n'a aucun passage")
unlock()
enter(dan, P(20, 3, -27))
moveTo(ada, P(0, 3, -27))
advance(0.3)
local t2 = lock(600)
advanceUntil(t2 + 15.4)
before = #holes()
moveTo(dan, P(80, 3, -27)) -- 60 studs : une téléportation
advance(0.2)
check(#holes() == before, "téléporté loin : aucune vitre n'éclate")
check(groupsOf(ada.Character) == (if ON then "GlassThrown" else "Default"), "Ada : sa sortie")
kill(ada)
advance(0.2)
check(groupsOf(walls) == "Default", "Ada morte : murs rendus")
advance(12)
unlock()
spawnCharacter(ada)
advance(0.5)
for _, d in ada.Character:GetDescendants() do
	if d:IsA("BasePart") then
		d.CollisionGroup = "Default"
	end
end
enter(dan, P(20, 3, -27))
moveTo(ada, P(0, 3, -27))
advance(0.3)
local t3 = lock(20)
advanceUntil(t3 + 15.4)
check(groupsOf(ada.Character) == (if ON then "GlassThrown" else "Default"), "nouveau verrou : Ada")
advance(6)
check(groupsOf(ada.Character) == "Default" and groupsOf(walls) == "Default" and stateOf(ada) == nil, "verrou fini : passage d'Ada retiré")

section("projection depuis l'étage (coup du propriétaire)")
advance(8)
moveTo(dan, P(20, 26.6, -27))
moveTo(ada, P(14, 26.6, -27))
advance(0.1)
before = #holes()
check(GlassThrowService.Throw(ada, dan, plot, bounds) == true, "Dan projeté")
local thrown = remotes("GlassThrow", function(e) return e.args[1] == "Throw" end)
check(#thrown == 1 and thrown[1].args[2] == (if ON then upR else lowR), `vitre visée : {if ON then "celle de l'étage" else "celle du bas, comme avant"}`)

section("départ d'Ada")
leave(ada)
advance(2)
check(groupsOf(walls) == "Default", "boutique rendue : murs rendus")

section("sortie")
check(not logHas("tick :", "WARN"), "aucune erreur dans les boucles des services")
check(not logHas("[LockTrapService] passage", "WARN"), "aucune erreur dans LockTrapService")
check(not logHas("[LockTrapController]", "WARN"), "aucune erreur dans LockTrapController")
check(not logHas("mal formé", "WARN"), "aucun envoi de remote mal formé")
summary(`scénario {SCENARIO}`)
