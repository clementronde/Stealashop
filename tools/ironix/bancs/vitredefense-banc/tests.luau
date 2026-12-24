--!nocheck
-- Banc vitredefense (24/12, L-1044 : frapper à travers la vitre de sa boutique le joueur qui la casse). SCENARIO : voir run.sh.
-- Attentes en littéraux. Boutique aux mesures lues dans la place DEV le 24/12 (PLOT_Shop_01 et gabarit) ; Config : batte à 7 studs,
-- recharge 0,8 s, étourdi 2 s, projection 60 studs en 0,6 s (100 studs/s), interdiction 60 s. Deux durées de Config/PvP changées pour
-- enchaîner les essais : interdiction 5 s au lieu de 60, marque 600 s au lieu de 10.

local MUTANT = if string.sub(SCENARIO, 1, 4) == "mut-" then SCENARIO else nil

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

---------------------------------------------------------------- mutants : une règle cassée dans le vrai code
local function mutate(file, from, to)
	local text = SOURCES[file]
	local a, b = string.find(text, from, 1, true)
	assert(a, `mutant : ligne introuvable dans {file} : {from}`)
	SOURCES[file] = string.sub(text, 1, a - 1) .. to .. string.sub(text, b + 1)
end
local PVP, BAT = "server/Services/PvPService.luau", "server/Services/BatService.luau"
local OWN, REACH = "server/Services/PvP/OwnGlass.luau", "shared/CatchReach.luau"
-- { scénario joué, casse }
local MUTANTS = {
	["mut-vitrine"] = { "on", function() mutate(OWN, "if window ~= nil and (part == window or part:IsDescendantOf(window)) then", "if false then") end },
	["mut-marque"] = { "on", function() mutate(PVP, "not PvPService.IsInside(hitter, plot) or not isIntruder(hitter, target)", "not PvPService.IsInside(hitter, plot)") end },
	["mut-dedans"] = { "on", function() mutate(PVP, "plot == nil or not PvPService.IsInside(hitter, plot) or", "plot == nil or") end },
	["mut-retour"] = { "on", function() mutate(BAT, "BatService.GlassPass(hitter, other) else nil", "(BatService.GlassPass(hitter, other) or BatService.GlassPass(other, hitter)) else nil") end },
	["mut-ami"] = { "on", function() mutate(PVP, "local plot = PlotService.GetPlot(hitter)\n\t\t\t\tif plot == nil or not PvPService.IsInside(hitter, plot) or not isIntruder(hitter, target) then", "local plot = nil\n\t\t\t\tfor _, p in PlotService.GetPlots() do if PvPService.IsInside(hitter, p) then plot = p end end\n\t\t\t\tif plot == nil or not isIntruder(PlotService.GetOwner(plot), target) then") end },
	["mut-autre-vitre"] = { "on", function() mutate(OWN, "part:IsDescendantOf(window)", "part:IsDescendantOf(window) or part.Name == \"Glass\"") end },
	["mut-mur"] = { "on", function() mutate(OWN, "if not isBarrier(plot, part) then\n\t\t\treturn false", "if not isBarrier(plot, part) then\n\t\t\treturn true") end },
	["mut-sans-vitre"] = { "on", function() mutate(OWN, "if crosses(pane, from, to) then", "if true then") end },
	["mut-cachee"] = { "on", function() mutate(OWN, "if ShopGlass.Shown(pane) then", "if true then") end },
	["mut-derriere"] = { "on", function() mutate(REACH, "hit = Workspace:Raycast(from, direction, beyond)", "hit = nil") end },
	["mut-touche"] = { "on", function() mutate(OWN, "part:IsDescendantOf(window)) then\n\t\t\treturn true", "part:IsDescendantOf(window)) then\n\t\t\t(part :: any).CanCollide = false\n\t\t\treturn true") end },
	["mut-equipement"] = { "on", function() mutate(BAT, "if swing and hitter then BatService.GlassPass", "if hitter then BatService.GlassPass") end },
	["mut-traverse"] = { "on", function() mutate(PVP, "local thrown = not glass and hitter ~= nil", "local thrown = hitter ~= nil") end },
	["mut-sens"] = { "on", function() mutate(PVP, "attack.Direction(bounds.Position, root.Position,", "attack.Direction(root.Position, bounds.Position,") end },
	["mut-duel"] = { "on", function() mutate(BAT, "if BatService.HitPaused(hitter, other) then", "if not blocked and BatService.HitPaused(hitter, other) then") end },
	["mut-vu"] = { "on-vu", function() mutate(BAT, "through = BatRewind.Clear(view, seen, rayParams(), pass)", "through = BatRewind.Clear(view, seen, rayParams())") end },
	["mut-coupe"] = { "off", function() mutate(PVP, "if not ownGlass.On() then", "if false then") end },
}
local PLAY = SCENARIO
if MUTANT then
	local mutant = MUTANTS[SCENARIO]
	assert(mutant, `mutant inconnu : {SCENARIO}`)
	PLAY = mutant[1]
	mutant[2]()
end
local ON = string.sub(PLAY, 1, 2) == "on"
local SEEN = string.sub(PLAY, -3) == "-vu"
local TURNED = PLAY == "on-tourne"

---------------------------------------------------------------- interrupteurs, réglages et modules
setFeature("HitThroughOwnGlass", ON, true) -- absent du code d'avant (VITREDEFENSE_BASE)
setFeature("HitThroughOwnGlassDev", false, true)
for _, name in { "BatFreePvP", "BatReachV2", "SafeZoneBat", "SafeHitInPlace", "ShopAttackerMark", "ShopDefenseFling", "ShopGlassThrow", "ShopInsideBackWall", "NoIntactDoorEject", "ShopGlassExitThrough", "ShopGlassRebuildWithInside", "BeginnerRobShield", "RagdollCap", "UpperGlassBurst" } do
	both(name, true) -- comme dans le jeu au 24/12
end
both("ShopDefenseMark", false)
both("BatServerRewind", SEEN)
local function setPvP(name, from, to)
	local text, n = string.gsub(SOURCES["shared/Config/PvP.luau"], "\n(%s+)" .. name .. " = " .. from .. ",", "\n%1" .. name .. " = " .. to .. ",")
	assert(n == 1, `PvP.{name} = {from} introuvable ({n})`)
	SOURCES["shared/Config/PvP.luau"] = text
end
setPvP("KickRobCooldown", "60", "5")
setPvP("AttackerMarkDuration", "10", "600")
-- Temps de jeu lu par la protection de la boutique d'un débutant (PvPService) : 2 h, sauf BEGINNER[joueur].
BEGINNER = {}
mutate("stub/NightCycleService", "return NightCycleService", "function NightCycleService.GetShieldPlayed(player) return if BEGINNER[player] then 60 else 7200 end\nreturn NightCycleService")

local pvpFolder = folder(SERVICES, "PvP")
for _, name in { "BatRewind", "ShopAttack", "OwnGlass" } do
	if SOURCES[`server/Services/PvP/{name}.luau`] then
		moduleScript(pvpFolder, name, `server/Services/PvP/{name}.luau`)
	end
end
moduleScript(SERVICES, "GlassThrowService", "server/Services/GlassThrowService.luau")

-- Absents du faux Roblox d'a32 : aucune pièce ne contient la cible ; groupes de collision (GlassThrowService).
OverlapParams = { new = function() return { FilterType = "Enum.RaycastFilterType.Exclude", FilterDescendantsInstances = {} } end }
Methods.GetPartsInPart = function() return {} end
SOURCES["stub/Services"] = "return { Physics = game:GetService(\"PhysicsService\") }"
local fake = requireModule(moduleScript(folder(ServerScriptService, "BancAide"), "Services", "stub/Services"), "server")
fake.Physics.GetRegisteredCollisionGroups = function()
	local list = {}
	for name in COLLISION_GROUPS do
		table.insert(list, { name = name })
	end
	return list
end
fake.Physics.CollisionGroupsAreCollidable = function(_, a, b)
	return COLLIDABLE[a .. "|" .. b] ~= false
end

---------------------------------------------------------------- les boutiques aux mesures de la place (repère de la boutique, rue vers −Z)
local function block(entry, parent, name, x, y, z, sx, sy, sz, props)
	local part = make("Part", { Name = name, Anchored = true, CFrame = entry.S.origin * CFrame.new(x, y, z), Size = Vector3.new(sx, sy, sz), CollisionGroup = "Default" }, parent)
	for key, value in props or {} do
		part[key] = value
	end
	return part
end
local GLASS = { CanCollide = false, CanQuery = false, Transparency = 0.65 }
local WALL = { Transparency = 1 }
local function pane(entry, parent, name, x, y, z, sx, sy, sz, side)
	local part = block(entry, parent, name, x, y, z, sx, sy, sz, GLASS)
	if side then
		addTag(part, "ShopGlass")
		part:SetAttribute("GlassSide", side)
	end
	return part
end
local function measured(entry)
	local shop, door = entry.model, entry.model:FindFirstChild("PlotDoor")
	local bounds = shop:FindFirstChild("Bounds")
	bounds.CFrame = entry.S.origin * CFrame.new(0, 18.45, 0)
	bounds.Size = Vector3.new(64, 36.3, 80)
	local window = door:FindFirstChild("Window")
	for name, x in { Leaf_L = -4.5, Leaf_R = 4.5 } do
		local leaf = window:FindFirstChild(name)
		for _, child in leaf:GetChildren() do
			child:Destroy()
		end
		block(entry, leaf, "Glass", x, 5.9, -39.5, 8.4, 9.9, 0.6, { Transparency = 0.55 })
		block(entry, leaf, "Rail_Bottom", x, 0.8, -39.5, 8.4, 0.3, 0.6)
		block(entry, leaf, "Rail_Top", x, 11, -39.5, 8.4, 0.3, 0.6)
	end
	block(entry, window.Leaf_L, "Stile_A", -8.9, 5.9, -39.5, 0.3, 10.5, 0.6)
	block(entry, window.Leaf_L, "Stile_B", -0.2, 5.9, -39.5, 0.3, 10.5, 0.6)
	block(entry, window.Leaf_R, "Stile_A", 0.1, 5.9, -39.5, 0.3, 10.5, 0.6)
	block(entry, window.Leaf_R, "Stile_B", 8.9, 5.9, -39.5, 0.3, 10.5, 0.6)
	block(entry, door, "Post_L", -9.5, 5.7, -39.5, 1, 10.8, 2.1)
	block(entry, door, "Post_R", 9.5, 5.7, -39.5, 1, 10.8, 2.1)
	block(entry, door, "Header", 0, 20.1, -39.5, 20.1, 18.1, 2)
	local walls = shop:FindFirstChild("PlotBarrier")
	for _, child in walls:GetChildren() do
		child:Destroy()
	end
	block(entry, walls, "Barrier_L1", -31.9, 18.45, -16, 0.3, 36.3, 48, WALL)
	block(entry, walls, "Barrier_R1", 31.9, 18.45, -16, 0.3, 36.3, 48, WALL)
	block(entry, walls, "Barrier_B1", 0, 18.45, 7.8, 64, 36.3, 0.4, WALL)
	block(entry, walls, "Barrier_FL", -20.5, 18.45, -39.8, 23, 36.3, 0.4, WALL)
	block(entry, walls, "Barrier_FR", 20.5, 18.45, -39.8, 23, 36.3, 0.4, WALL)
	block(entry, walls, "Barrier_FTop", 0, 26.1, -39.8, 18, 20.9, 0.4, WALL)
	block(entry, walls, "Barrier_Lid1", 0, 36.8, -16, 64, 0.5, 48, WALL)
	local frame = make("Model", { Name = "Frame" }, make("Model", { Name = "Stage_1" }, shop))
	pane(entry, frame, "Pane_FL", -20.4, 11.7, -39.6, 20.7, 20.6, 0.3, "Front")
	pane(entry, frame, "Pane_FR", 20.4, 11.7, -39.6, 20.7, 20.6, 0.3, "Front")
	pane(entry, frame, "Pane_L_01", -31.6, 11.7, -27.6, 0.3, 20.6, 22.4, "Left")
	pane(entry, frame, "Pane_R_01", 31.6, 11.7, -27.6, 0.3, 20.6, 22.4, "Right")
	pane(entry, frame, "Pane_B", 0, 11.7, 7.1, 61.4, 20.6, 0.3, "Back")
	block(entry, frame, "Column_FL", -31.4, 12, -39.5, 1.4, 23.4, 1.4)
	block(entry, frame, "Column_FR", 31.4, 12, -39.5, 1.4, 23.4, 1.4)
end
for _, entry in SHOPS do
	measured(entry)
end

startServer()
-- La vitre se répare toute seule : à la demande du banc seulement (REGEN).
local REGEN = 0
WindowService.GetPlotRegen = function()
	return REGEN
end
local PAUSED = {}
PvPService.HitsPaused = function(player) -- LockTrapService le remplace ainsi (écran de duel, banc duel2412)
	return PAUSED[player] == true
end

local first, second
if TURNED then
	first, second = join("Un", newProfile()), join("Deux", newProfile()) -- boutiques 1 et 2 : Ada a la 3, tournée de 90°
end
local ada = join("Ada", victimProfile())
local bob = join("Bob", newProfile()) -- voisin, propriétaire de la suivante
local eve = join("Eve", newProfile()) -- la voleuse
local dan = join("Dan", newProfile()) -- un passant
advance(1.2)

local plot = shopOf(ada)
local id = windowIdOf(plot)
local S = refsOfShop(plot)
local B = refsOfShop(shopOf(bob))
local bounds = plot:FindFirstChild("Bounds")
local entryOfAda
for _, entry in SHOPS do
	if entry.model == plot then
		entryOfAda = entry
	end
end
local function P(x, y, z)
	return S.origin * Vector3.new(x, y, z)
end
local function PB(x, y, z)
	return B.origin * Vector3.new(x, y, z)
end
-- Repère de la boutique d'Ada : place, et vitesse à plat.
local function localOf(position)
	return S.origin:PointToObjectSpace(position)
end
local function localDir(v)
	return S.origin:VectorToObjectSpace(v)
end
-- Loin de tout et l'un de l'autre : personne d'autre que les deux joueurs d'un essai ne peut recevoir le coup.
local function scatter(a, b)
	for i, player in { ada, bob, eve, dan } do
		if player ~= a and player ~= b then
			moveTo(player, Vector3.new(250, 3, -60 + 20 * i))
		end
	end
end
for _, player in { ada, bob, eve, dan } do
	giveBat(player).Parent = player.Character
end
scatter()

local hits = {}
BatService.OnHit(function(hitter, target, usage, payload, glass)
	table.insert(hits, { hitter = hitter, target = target, usage = usage, payload = payload, glass = glass == true })
end)
local passCalls = 0
if BatService.GlassPass then
	local real = BatService.GlassPass
	BatService.GlassPass = function(...)
		passCalls += 1
		return real(...)
	end
end

-- Part des coups que la vitre d'Ada tient encore (ce que voit une voleuse devant elle), 0 si cassée.
local function glassLeft()
	if WindowService.IsBroken(id) then
		return 0
	end
	local was = rootOf(dan).Position
	moveTo(dan, P(0, 3, -44))
	local kind, model, share = WindowService.NearestIntact(dan, 10)
	moveTo(dan, was)
	return if kind == "Plot" and model == plot then share else -1
end
local function near2(a, b)
	return type(a) == "number" and math.abs(a - b) < 0.01
end
-- `player`, devant la porte de `shop` (celle d'Ada par défaut), frappe sa vitre `n` fois.
local function hitDoor(player, n, windowId, at)
	moveTo(player, at or P(0, 3, -43), nil)
	local tool = giveTool(player)
	for _ = 1, n do
		fireAs(player, "HitWindow", windowId or id)
		advance(0.21)
	end
	tool:Destroy()
end
local function marked(player)
	return player:GetAttribute("ShopMark_" .. plot:GetAttribute("PlotIndex")) ~= nil
end
-- `hitter` et `target` se placent, se tournent l'un vers l'autre, puis `hitter` frappe (vrai remote SwingBat, recharge et
-- étourdissement finis). Rend le coup compté (ou nil) ; `reason` : ce que BatService écrit d'un coup dans le vide.
local reason = nil
local function strike(hitter, target, from, to, away)
	advance(1) -- recharge
	local flatLook = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	scatter(hitter, target)
	moveTo(hitter, from, if away then -flatLook else flatLook)
	moveTo(target, to, -flatLook)
	advance(0.6, 1 / 60) -- places relevées (BatServerRewind)
	target:SetAttribute("BatPush", nil)
	clearLog()
	local count = #hits
	fireAs(hitter, "SwingBat")
	flush()
	reason = nil
	for _, line in LOG do
		local found = string.match(line.text, target.Name .. " : (.-)[;%)]")
		if string.find(line.text, "dans le vide", 1, true) and found then
			reason = string.gsub(found, "%s+$", "")
		end
	end
	return if #hits > count and hits[#hits].target == target then hits[#hits] else nil
end
local function unharmed(player)
	return player:GetAttribute("BatStun") == nil and player:GetAttribute("BatPush") == nil and not BatService.IsRagdolled(player)
end
local WALL_REASON = "un mur entre eux"
-- Refus « un mur entre eux », sans aucun effet sur la cible.
local function blocked(hit, target)
	return hit == nil and reason == WALL_REASON and unharmed(target)
end
-- Lancer relevé juste après le coup (repère de la boutique) : vitesse à plat, et son chemin sur 0,6 s sans mur ni boutique.
local function flightOf(player)
	local root = rootOf(player)
	local v = root.AssemblyLinearVelocity
	local flatV = Vector3.new(v.X, 0, v.Z)
	local ray = flatV * 0.6
	local params = { FilterType = "Enum.RaycastFilterType.Exclude", FilterDescendantsInstances = {}, RespectCanCollide = true }
	for _, other in { ada, bob, eve, dan } do
		table.insert(params.FilterDescendantsInstances, other.Character)
	end
	local free = ray.Magnitude < 1e-3 or Workspace:Raycast(root.Position, ray, params) == nil
	local stop = localOf(root.Position + ray)
	local inside = math.abs(stop.X) < 31.7 and stop.Z > -39.5 and stop.Z < 7.6
	return localDir(flatV), v.Y, free and not inside
end
local function rest()
	advance(6) -- relevée, plus étourdie, interdiction (5 s) finie
end
local function mark(n)
	hitDoor(eve, n or 1)
	assert(not ON or marked(eve) or MUTANT, "Eve pas marquée")
end
local HIT = if ON then "le coup porte à travers la vitre" else "coupé : la vitre bloque"
-- Un coup d'Ada, chez elle, sur Eve marquée, de l'autre côté d'une vitre. Allumé : il porte ; coupé : « un mur entre eux ».
local function throughGlass(label, from, to)
	local before = glassLeft()
	local leaf = plot.PlotDoor.Window.Leaf_L.Glass
	local collide, look = leaf.CanCollide, leaf.Transparency
	local shots = #remotes("WindowHit") + #remotes("WindowBroken")
	local hit = strike(ada, eve, from, to)
	if ON then
		check(hit ~= nil and hit.usage == "Intruder" and hit.glass, `{label} : {HIT} ({hit and hit.usage or reason})`)
		check(eve:GetAttribute("BatStun") == "Stun" and ada:GetAttribute("BatStun") == nil, `{label} : Eve étourdie, pas Ada`)
	else
		check(blocked(hit, eve), `{label} : {HIT} ({hit and hit.usage or reason})`)
	end
	local v, up, clear = flightOf(eve)
	check(near2(glassLeft(), before) and leaf.CanCollide == collide and leaf.Transparency == look and #remotes("WindowHit") + #remotes("WindowBroken") == shots, `{label} : la vitre n'a rien pris ({glassLeft()} avant {before})`)
	return hit, v, up, clear
end

---------------------------------------------------------------- 1. la vitre de la porte
section("vitre intacte : Eve l'a frappée une fois, elle s'est réparée ; Ada est chez elle, Eve devant")
REGEN = 1
mark(1)
advance(4.5)
REGEN = 0
check(near2(glassLeft(), 1) and marked(eve), `vitre pleine, Eve encore marquée ({glassLeft()})`)
local hit, v, up, clear = throughGlass("vitre intacte", P(4, 3, -37), P(4, 3, -42))
if ON then
	check(BatService.IsRagdolled(eve) and v.Magnitude > 99 and v.Magnitude < 100.5, `projetée comme dehors, 100 studs/s ({math.round(v.Magnitude * 10) / 10})`)
	check(v.Z < -95 and up > 50 and clear, `vers la rue, sans mur ni boutique sur son chemin ({v})`)
	advance(0.1)
	local left = PvPService.GetRobCooldown(eve, plot)
	check(left > 4 and left <= 5 and not marked(eve), `interdiction posée une fois, marque retirée (reste {left})`)
	check(#notifies(eve, "Bonked!") == 1, "Eve lit « Bonked! »")
	advance(1.7)
	check(eve:GetAttribute("BatStun") == "Stun", "encore étourdie après 1,8 s")
	advance(0.4)
	check(eve:GetAttribute("BatStun") == nil and not BatService.IsRagdolled(eve), "relevée après 2 s")
	check(localOf(rootOf(eve).Position).Z < -41, "jamais entrée dans la boutique")
end
rest()

section("vitre fissurée (il lui reste un coup) : même coup, et elle tient toujours")
local hitsMax = 0
while glassLeft() > 0.05 and hitsMax < 60 do
	hitDoor(eve, 1)
	hitsMax += 1
end
check(glassLeft() > 0 and glassLeft() <= 0.05, `vitre presque cassée ({glassLeft()})`)
hit, v, up, clear = throughGlass("vitre fissurée", P(-4, 3, -37.5), P(-4, 3, -43))
if ON then
	check(v.Z < -95 and clear, "vers la rue")
end
check(not WindowService.IsBroken(id), "le coup de batte ne la casse pas")
rest()

section("vitre cassée : le coup passe comme avant, sans la règle")
hitDoor(eve, 2)
if not WindowService.IsBroken(id) then
	hitDoor(eve, 3)
end
check(WindowService.IsBroken(id), "Eve casse la vitre")
local calls = passCalls
hit = strike(ada, eve, P(4, 3, -37), P(4, 3, -42))
check(hit ~= nil and hit.usage == "Intruder" and not hit.glass and passCalls == calls, `le coup porte par l'ouverture ({hit and hit.usage or reason})`)
v, up, clear = flightOf(eve)
check(v.Magnitude > 99 and v.Z < -95 and clear, "projetée vers la rue, comme avant")
rest()
check(not WindowService.IsBroken(id), "vitre refaite, comme avant")

---------------------------------------------------------------- 2. les autres vitres de sa boutique
section("façade à côté de la porte, côté, fond (vitres sans collision, mur invisible devant)")
mark(1)
hit, v, up, clear = throughGlass("façade", P(-20, 3, -37), P(-20, 3, -42.5))
if ON then
	check(v.Z < -85 and clear, `façade : vers la rue ({v})`)
end
rest()
mark(1)
hit, v, up, clear = throughGlass("vitre de côté", P(29, 3, -27), P(34, 3, -27))
if ON then
	check(v.X > 70 and v.Z < 0 and clear, `côté : loin du mur de côté ({v})`)
end
rest()
mark(1)
local GlassThrow = serverModule("GlassThrowService")
hit, v, up, clear = throughGlass("vitre du fond", P(6, 3, 4), P(6, 3, 10))
if ON then
	check(not GlassThrow.IsThrown(eve) and v.Z > 70 and clear, `fond (encore dans le volume Bounds) : pas projetée à travers la boutique ({v})`)
end
rest()

section("un mur dans la rue : elle s'arrête devant")
mark(1)
local street = block(entryOfAda, Workspace, "MurRue", 0, 5, -56, 60, 10, 1)
hit, v = throughGlass("mur à 13,5 studs", P(0, 3, -37), P(0, 3, -42))
if ON then
	check(v.Z < -15 and v.Z > -19.5, `vitesse réduite : 11,5 studs parcourus en 0,6 s ({v.Z})`)
end
street:Destroy()
rest()

section("étage : mur invisible seul, puis vitre cachée, puis vitre montrée")
mark(1)
hit = strike(ada, eve, P(20, 30, -37), P(20, 30, -42.5))
check(blocked(hit, eve), `pas d'étage posé, pas de vitre à cette hauteur : le mur invisible bloque ({reason})`)
local floor2 = make("Model", { Name = "Floor_2" }, plot)
local upstairs = pane(entryOfAda, make("Model", { Name = "Frame_Etage" }, floor2), "Pane_FR", 20.3, 31.8, -39.6, 20.7, 14, 0.3)
upstairs.Transparency = 1
hit = strike(ada, eve, P(20, 30, -37), P(20, 30, -42.5))
check(blocked(hit, eve), `vitre de l'étage cachée : bloqué ({reason})`)
upstairs.Transparency = 0.65
hit, v = throughGlass("vitre de l'étage", P(20, 30, -37), P(20, 30, -42.5))
if ON then
	check(v.Z < -85, "vers la rue")
end
floor2:Destroy()
rest()

---------------------------------------------------------------- 3. chaque interdit
section("un joueur ni casseur ni marqué")
hit = strike(ada, dan, P(4, 3, -37), P(4, 3, -42))
check(blocked(hit, dan), `Ada ne touche pas Dan, qui passe devant ({hit and hit.usage or reason})`)
BatService.IsDisguised = function(player)
	return player == dan
end
hit = strike(ada, dan, P(4, 3, -37), P(4, 3, -42))
check(blocked(hit, dan), `déguisé non plus ({hit and hit.usage or reason})`)
BatService.IsDisguised = function()
	return false
end

section("la casseuse ne frappe pas Ada à travers la vitre ; un ami dans la boutique ne la frappe pas")
mark(1)
hit = strike(eve, ada, P(4, 3, -42), P(4, 3, -37))
check(blocked(hit, ada), `Eve ne touche pas Ada ({hit and hit.usage or reason})`)
hit = strike(bob, eve, P(4, 3, -37), P(4, 3, -42))
check(blocked(hit, eve), `Bob, invité chez Ada, ne touche pas Eve ({hit and hit.usage or reason})`)

section("Ada dehors, Eve dedans derrière la vitre refaite ; Ada chez Bob, Eve devant la vitre de Bob")
hit = strike(ada, eve, P(4, 3, -42), P(4, 3, -37))
check(blocked(hit, eve) and localOf(rootOf(eve).Position).Z > -38, `de dehors, sa vitre bloque comme avant ({hit and hit.usage or reason})`)
hit = strike(ada, eve, PB(4, 3, -37), PB(4, 3, -42))
check(blocked(hit, eve), `la vitre de Bob bloque ({hit and hit.usage or reason})`)

section("murs, poteau, meuble et vitre d'un présentoir")
hit = strike(ada, eve, P(9.5, 3, -37), P(9.5, 3, -42.5))
check(blocked(hit, eve), `poteau de la porte ({reason})`)
hit = strike(ada, eve, P(31.4, 3, -37), P(31.4, 3, -42.5))
check(blocked(hit, eve), `colonne d'angle ({reason})`)
local shelf = block(entryOfAda, plot, "Meuble", 4, 4, -38.5, 6, 8, 0.5)
hit = strike(ada, eve, P(4, 3, -37), P(4, 3, -42))
check(blocked(hit, eve), `meuble devant la vitre ({reason})`)
shelf.Name = "Glass"
hit = strike(ada, eve, P(4, 3, -37), P(4, 3, -42))
check(blocked(hit, eve), `vitre d'un présentoir devant la vitrine ({reason})`)
shelf:Destroy()
local wall = block(entryOfAda, Workspace, "MurDehors", 4, 4, -41, 8, 8, 0.4)
hit = strike(ada, eve, P(4, 3, -37), P(4, 3, -42.5))
check(blocked(hit, eve), `mur derrière la vitre ({reason})`)
wall:Destroy()

section("ni équipement, ni bot")
moveTo(ada, P(4, 3, -37), S.front)
moveTo(eve, P(4, 3, -42), -S.front)
advance(0.3)
local candidate, why = BatService._Gear.Candidate(ada, rootOf(ada), false, eve, now())
check(candidate == nil and why == WALL_REASON, `équipement ({why})`)
local realBot = BatService.IsBotIntruder
BatService.IsBotIntruder = function()
	return true
end
local botHit, botWhy = BatService.BotSwing(plot, rootOf(ada), eve, bounds)
check(botHit == false and botWhy == WALL_REASON, `bot ({botWhy})`)
BatService.IsBotIntruder = realBot

section("portée, angle, recharge")
hit = strike(ada, eve, P(4, 3, -35.5), P(4, 3, -43))
check(hit == nil and unharmed(eve), `7,5 studs : trop loin ({reason})`)
hit = strike(ada, eve, P(4, 3, -37), P(4, 3, -42), true)
check(hit == nil and unharmed(eve), `Ada lui tourne le dos ({reason})`)

section("écran de duel et ouverture d'un colis")
PAUSED[ada] = true
hit = strike(ada, eve, P(4, 3, -37), P(4, 3, -42))
check(hit == nil and unharmed(eve) and reason == (if ON then "écran de duel du verrou" else WALL_REASON), `Ada voit l'écran : refusé ({reason})`)
PAUSED[ada] = nil
if ON then
	fireAs(ada, "SwingBat")
	flush()
	check(eve:GetAttribute("BatStun") == "Stun", "recharge rendue : le coup suivant, tout de suite, porte")
	rest()
	mark(1)
end
PAUSED[eve] = true
hit = strike(ada, eve, P(4, 3, -37), P(4, 3, -42))
check(hit == nil and unharmed(eve), `Eve voit l'écran : refusé ({reason})`)
PAUSED[eve] = nil
eve:SetAttribute("RevealProtected", true)
hit = strike(ada, eve, P(4, 3, -37), P(4, 3, -42))
check(hit == nil and unharmed(eve), `Eve ouvre un colis : refusé ({reason})`)
eve:SetAttribute("RevealProtected", nil)

section("deux coups de suite : la recharge compte")
hit = strike(ada, eve, P(4, 3, -37), P(4, 3, -42))
check((hit ~= nil) == ON, `premier coup ({hit and hit.usage or reason})`)
local count = #hits
advance(0.3)
fireAs(ada, "SwingBat")
flush()
check(#hits == count, "0,3 s plus tard : rien")
rest()

section("boutique d'un débutant protégé : ses casseurs ne sont pas marqués, donc pas frappés à travers la vitre")
if marked(eve) then -- coupé : aucun coup n'a encore effacé sa marque
	strike(ada, eve, P(4, 3, -47), P(4, 3, -43))
	rest()
end
BEGINNER[ada] = true
local full = glassLeft()
hitDoor(eve, 3)
check(near2(glassLeft(), full) and not marked(eve), "les coups d'Eve ne comptent pas")
hit = strike(ada, eve, P(4, 3, -37), P(4, 3, -42))
check(blocked(hit, eve), `Ada ne la touche pas ({hit and hit.usage or reason})`)
BEGINNER[ada] = nil

section("la voleuse qui porte l'objet d'Ada, dehors, vitre refaite")
hitDoor(eve, 2)
local guard = 0
while not WindowService.IsBroken(id) and guard < 60 do
	hitDoor(eve, 1)
	guard += 1
end
moveTo(eve, P(-20, 3, -28))
advance(0.3)
local index = plot:GetAttribute("PlotIndex")
standBy(eve, plot, 1)
fireAs(eve, "StealItem", index, 1, "Begin")
advance(1)
fireAs(eve, "StealItem", index, 1, "End")
flush()
check(CarryService.IsCarrying(eve), "Eve tient la Canette de soda d'Ada")
moveTo(eve, P(4, 3, -42))
advance(0.2)
WindowService.Rebuild(id)
advance(0.2)
hit = strike(ada, eve, P(4, 3, -37), P(4, 3, -42))
if ON then
	check(hit ~= nil and hit.usage == "Defend" and hit.glass and not CarryService.IsCarrying(eve), `l'objet lui échappe ({hit and hit.usage or reason})`)
	check(DataService.Get(ada).Display["1"] == "v-soda" and not GlassThrow.IsThrown(eve), "il est de retour sur son présentoir")
else
	check(blocked(hit, eve) and CarryService.IsCarrying(eve), `coupé : la vitre bloque, elle garde l'objet ({hit and hit.usage or reason})`)
	CarryService.Drop(eve, rootOf(eve).Position)
end
rest()

---------------------------------------------------------------- 4. ce qui ne change pas
section("dehors tous les deux, dedans tous les deux : comme avant")
calls = passCalls
mark(1)
hit = strike(ada, eve, P(4, 3, -47), P(4, 3, -43))
check(hit ~= nil and hit.usage == "Intruder" and not hit.glass, `dehors, sans vitre entre elles ({hit and hit.usage or reason})`)
v = flightOf(eve)
check(v.Magnitude > 99 and v.Z < -95, `projetée vers la rue, comme avant ({v})`)
rest()
moveTo(eve, P(0, 3, -20))
hit = strike(ada, eve, P(0, 3, -16), P(0, 3, -20))
check(hit ~= nil and hit.usage == "Intruder" and not hit.glass and GlassThrow.IsThrown(eve), `dedans : projetée à travers une vitre, comme avant ({hit and hit.usage or reason})`)
check(passCalls == calls, "la vitre n'est regardée que pour un coup arrêté par un mur")
rest()

section("sortie")
check(not logHas("tick :", "WARN") and not logHas("ERREUR"), "aucune erreur dans les boucles des services")
check(not logHas("BatService.Fling", "WARN") and not logHas("GlassThrowService.Throw", "WARN"), "projections sans erreur")
if VERBOSE then
	for i, h in hits do
		print(`    coup {i} : {h.hitter.Name} -> {h.target.Name} {h.usage}`)
	end
end
summary(`scénario {SCENARIO}`)
