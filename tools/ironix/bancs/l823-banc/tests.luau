--!nocheck
-- Banc l823 (L-823, Clément 12/12, accepté par Cantin le 14/12) : un non-propriétaire ne doit plus se retrouver dans une
-- boutique verrouillée (« sorti, puis verrou, puis rentré à travers la grille »). Faux Roblox du banc a11 ; vrais
-- Features, ShopInside, ShopGlassExit, ShopGlassExitController (client) et AdminTargetService (serveur, voisins en
-- bouchons). PASSE = "allume" (arbre tel quel, jeu DEV) ou "coupe" (copie de src, ShopLockNoReentry et …Dev à false) :
-- coupé, le banc constate le défaut ; allumé, qu'il a disparu. Attentes écrites en dur pour chaque passe.

local ON = PASSE == "allume"
local function expect(cond, label)
	check(cond, (if ON then "[allumé] " else "[coupé] ") .. label)
end

local NOW = 1000
Methods.GetServerTimeNow = function()
	return NOW
end
Methods.GetBoundingBox = function(self)
	local lo, hi
	for _, d in Methods.GetDescendants(self) do
		if isA(d, "BasePart") then
			local p, s = d.CFrame.Position, d.Size / 2
			local a, b = p - s, p + s
			lo = if lo then Vector3.new(math.min(lo.X, a.X), math.min(lo.Y, a.Y), math.min(lo.Z, a.Z)) else a
			hi = if hi then Vector3.new(math.max(hi.X, b.X), math.max(hi.Y, b.Y), math.max(hi.Z, b.Z)) else b
		end
	end
	return CFrame.new((lo + hi) / 2), hi - lo
end
local HEARTBEAT = newSignal()
games.client:GetService("RunService").Heartbeat = HEARTBEAT

SOURCES["stub/ProductIdsDev"] = "return { IsDev = true }"
SOURCES["stub/SkillTree"] = "return { Lock = { UntilAttribute = \"LockedUntil\" }, LockOn = function() return true end }"
SOURCES["stub/ShopGrowth"] = "return { MinBack = 8 }"
SOURCES["stub/WindowService"] = "return WINDOWSTUB"
SOURCES["stub/PlotService"] = "return PLOTSTUB"

local function section(t)
	print("-- " .. t)
end

-- Arbre Shared du jeu DEV : vrais Features, DeepFreeze, ShopInside, ShopGlassExit, Admin, AdminAbuse, AdminTarget.
local shared = make("Folder", { Name = "Shared" }, ReplicatedStorage)
local config = make("Folder", { Name = "Config" }, shared)
moduleScript(config, "Features", "shared/Config/Features.luau")
moduleScript(config, "DeepFreeze", "shared/Config/DeepFreeze.luau")
moduleScript(config, "ProductIds", "stub/ProductIdsDev")
moduleScript(config, "SkillTree", "stub/SkillTree")
moduleScript(config, "ShopGrowth", "stub/ShopGrowth")
moduleScript(config, "Admin", "shared/Config/Admin.luau")
moduleScript(config, "AdminAbuse", "shared/Config/AdminAbuse.luau")
moduleScript(config, "AdminTarget", "shared/Config/AdminTarget.luau")
moduleScript(shared, "ShopInside", "shared/ShopInside.luau")
moduleScript(shared, "ShopGlassExit", "shared/ShopGlassExit.luau")

section("0. passe")
local Features = requireModule(config.Features, "client")
local Exit = requireModule(shared.ShopGlassExit, "client")
expect(Features.ShopLockNoReentry == ON, "PROD : ShopLockNoReentry = " .. tostring(ON) .. " (dépôt : true depuis l'alignement du 17/12 tard ; la passe coupe le remet à false avec …Dev ; avant : false, décision C2)")
expect(Features.ShopLockNoReentryDev == ON, "ShopLockNoReentryDev = " .. tostring(ON))
expect((Exit.NoReentry ~= nil and Exit.NoReentry()) == ON, "règle du jeu DEV : " .. (if ON then "allumée" else "éteinte"))
expect(Exit.ExitMargin == 3 and Exit.NearMargin == 4, "V0 de Cantin inchangés : 3 studs pour être sorti, 4 autour de Bounds")

-- Bob (UserId 2) chez Alice (UserId 1) : vitre de la porte en z = -40, rue vers -Z, dedans vers +Z.
local bob = make("Player", { Name = "Bob", UserId = 2 }, Players)
Players.LocalPlayer = bob
local character = make("Model", { Name = "Bob" }, Workspace)
local root = make("Part", { Name = "HumanoidRootPart", Size = Vector3.new(2, 2, 1), CFrame = CFrame.new(0, 3, -60), CanCollide = false }, character)
bob.Character = character

local plot = make("Model", { Name = "Plot_1", WorldPivot = CFrame.new(0, 0, 0) }, Workspace)
plot:SetAttribute("OwnerUserId", 1)
plot:SetAttribute("PlotIndex", 1)
make("Part", { Name = "Bounds", CFrame = CFrame.new(0, 18, 0), Size = Vector3.new(64, 36.3, 80), CanCollide = false }, plot)
local door = make("Model", { Name = "PlotDoor" }, plot)
local window = make("Model", { Name = "Window" }, door)
local glassL = make("Part", { Name = "Glass", CFrame = CFrame.new(-3, 5, -40), Size = Vector3.new(6, 10, 0.4), CanCollide = true }, make("Model", { Name = "Leaf_L" }, window))
local glassR = make("Part", { Name = "Glass", CFrame = CFrame.new(3, 5, -40), Size = Vector3.new(6, 10, 0.4), CanCollide = true }, make("Model", { Name = "Leaf_R" }, window))
window:SetAttribute("Broken", false)
CollectionService:AddTag(plot, "PlayerPlot")

local Controller = requireModule(moduleScript(make("Folder", { Name = "Controllers" }, StarterPlayer), "ShopGlassExitController", "client/Controllers/ShopGlassExitController.luau"), "client")
Controller.Start()

-- at : un relevé complet (10 fois par seconde) ; frame : une image seule (16 ms, sous le relevé de 0,1 s).
local function at(z)
	root.CFrame = CFrame.new(0, 3, z)
	HEARTBEAT:Fire(0.2)
end
local function frame(z)
	root.CFrame = CFrame.new(0, 3, z)
	HEARTBEAT:Fire(0.016)
end
local function solid()
	return glassL.CanCollide == true and glassR.CanCollide == true
end
local function open()
	return glassL.CanCollide == false and glassR.CanCollide == false
end
local function reset()
	plot:SetAttribute("LockedUntil", nil)
	at(-70)
	at(-70)
end

section("1. sortie normale : marche toujours (à préserver)")
reset()
at(-60)
expect(solid(), "dehors loin : solide")
at(-40.7)
expect(solid(), "dehors collé au verre : solide (de dehors, on n'entre pas)")
at(-30)
expect(open(), "dedans, porte intacte : la vitre se traverse")
at(-39.5)
expect(open(), "dans le verre en sortant : traversable")
at(-40.5)
expect(open(), "0,5 stud dehors : traversable")
at(-41.5)
expect(open(), "1,5 stud dehors : traversable (sortie en cours)")
at(-41.2)
expect(open(), "petit recul de 0,3 stud (à-coup) : toujours traversable")
at(-42.5)
expect(open(), "2,5 studs dehors : traversable")
at(-43.5)
expect(solid(), "3,5 studs dehors : sorti, solide")

section("2. le défaut : sorti, puis revenu à travers la vitre sans casser la porte")
reset()
at(-30)
at(-41.5)
expect(open(), "sorti de 1,5 stud : traversable")
at(-40.6)
if ON then
	expect(solid(), "revient vers la vitre (0,9 stud) : droit perdu, solide")
else
	expect(open(), "DÉFAUT : revient vers la vitre (0,9 stud) : toujours traversable")
end
at(-40.6)
if ON then
	expect(solid(), "toujours contre la vitre, dehors : solide")
	at(-38)
	expect(open(), "(s'il se retrouvait dedans quand même) dedans : il peut ressortir, jamais enfermé")
else
	at(-38)
	expect(open(), "DÉFAUT : rentré à 2 studs dans la boutique à travers la vitre intacte")
end

section("3. retour en un seul relevé (de 1,5 stud dehors à 2 studs dedans)")
reset()
at(-30)
at(-41.5)
at(-38)
if ON then
	expect(solid(), "revenu à travers entre deux relevés : droit perdu à ce relevé")
else
	expect(open(), "DÉFAUT : revenu à travers entre deux relevés : traversable")
end

section("4. retour vu à l'image près (entre deux relevés de 0,1 s)")
reset()
at(-30)
at(-42)
expect(open(), "2 studs dehors : traversable")
frame(-41)
if ON then
	expect(solid(), "une image plus tard, 1 stud de retour : solide avant qu'il repasse la vitre")
else
	expect(open(), "DÉFAUT : pas revu avant le relevé suivant, toujours traversable")
end
frame(-41)
at(-41)

section("5. le cas de Clément : sorti, puis verrou, puis rentré")
reset()
at(-30)
at(-41.5)
expect(open(), "sorti de 1,5 stud, il attend devant la porte : traversable")
plot:SetAttribute("LockedUntil", NOW + 30) -- la propriétaire verrouille (SkillTreeService)
at(-41.5)
expect(solid(), "verrou posé : solide (comme avant)")
at(-41.5)
expect(solid(), "pendant le verrou : solide")
NOW += 31 -- fin du verrou ; la grille remonte en 0,6 s (ShopLockGateController)
at(-41.5)
if ON then
	expect(solid(), "verrou fini, resté devant : le droit a été retiré par le verrou, solide")
else
	expect(open(), "DÉFAUT : verrou fini, la grille remonte encore : il rentre à travers")
end
at(-40.6)
if ON then
	expect(solid(), "verrou fini, il s'avance contre la vitre : toujours solide de dehors")
else
	expect(open(), "DÉFAUT : il s'avance contre la vitre : traversable")
	at(-38)
	expect(open(), "DÉFAUT : rentré dans la boutique sans casser la porte")
end

section("6. interdiction (RobCooldown) : même chose")
reset()
at(-30)
at(-41.5)
bob:SetAttribute("RobCooldown_1", NOW + 20)
at(-41.5)
expect(solid(), "interdit : solide (comme avant)")
bob:SetAttribute("RobCooldown_1", nil)
at(-41.5)
if ON then
	expect(solid(), "interdiction finie, resté devant : solide")
else
	expect(open(), "DÉFAUT : interdiction finie, resté devant : traversable")
end

section("7. dedans quand le verrou tombe : le serveur le sort ; resté dedans après (sortie ratée), il peut sortir")
reset()
at(-30)
plot:SetAttribute("LockedUntil", NOW + 30)
at(-30)
expect(solid(), "verrou posé, dedans : solide (le serveur le sort, PvPService.ejectStep)")
NOW += 31
at(-30)
expect(open(), "verrou fini, encore dedans : il peut sortir à pied")

section("8. propriétaire : rien ici")
reset()
plot:SetAttribute("OwnerUserId", 2)
at(-30)
expect(solid() and #Controller.GetPassable() == 0, "ma boutique : rien de touché")
plot:SetAttribute("OwnerUserId", 1)
reset()

-- 9. Serveur : méga lock d'un admin sur une boutique à la porte cassée (AdminTargetService).
section("9. méga lock sur une porte cassée")
WINDOWSTUB = {
	broken = { ["W_Plot_9"] = true },
	rebuilt = {},
	gates = {},
	AddHitGate = function(gate)
		table.insert(WINDOWSTUB.gates, gate)
	end,
	GetWindowId = function(model)
		return if model == PLOT9 then "W_Plot_9" else nil
	end,
	IsBroken = function(id)
		return WINDOWSTUB.broken[id] == true
	end,
	Rebuild = function(id)
		if WINDOWSTUB.broken[id] ~= true then
			return false
		end
		WINDOWSTUB.broken[id] = false
		table.insert(WINDOWSTUB.rebuilt, id)
		return true
	end,
}
PLOT9 = make("Model", { Name = "Plot_9" }, Workspace)
local alice = make("Player", { Name = "Alice", UserId = 1 }, Players)
local admin = make("Player", { Name = "Admin", UserId = 7 }, Players)
PLOTSTUB = {
	GetPlot = function(player)
		return if player == alice then PLOT9 else nil
	end,
}
local services = make("Folder", { Name = "Services" }, ServerScriptService)
moduleScript(services, "WindowService", "stub/WindowService")
moduleScript(services, "PlotService", "stub/PlotService")
local AdminTargetService = requireModule(moduleScript(services, "AdminTargetService", "server/Services/AdminTargetService.luau"), "server")
local ok = AdminTargetService.Command(admin, "MegaLock", alice, nil, "1h")
expect(ok == true and PLOT9:GetAttribute("LockedUntil") == NOW + 3600, "méga lock posé : LockedUntil = +3600 s (grille chez tous)")
if ON then
	expect(WINDOWSTUB.broken["W_Plot_9"] == false and #WINDOWSTUB.rebuilt == 1, "porte cassée refaite (PvPService sort alors les non-propriétaires)")
else
	expect(WINDOWSTUB.broken["W_Plot_9"] == true and #WINDOWSTUB.rebuilt == 0, "DÉFAUT : grille tombée mais porte toujours cassée, on entre librement")
end
ok = AdminTargetService.Command(admin, "MegaLock", alice, nil, "1h")
expect(ok == true and #WINDOWSTUB.rebuilt == (if ON then 1 else 0), "relancé, porte intacte : rien de plus")

section("10. câblage")
local pvp = SOURCES["server/Services/PvPService.luau"]
check(string.find(pvp, "ShopInside.Enabled()) and not glassExitWalks(plot) then", 1, true) ~= nil, "PvPService : porte intacte et verrou, les non-propriétaires sont sortis (inchangé)")
check(string.find(pvp, "if glassExitWalks(model) then\n\t\treturn", 1, true) ~= nil, "PvPService : reconstruction d'une boutique verrouillée, sortie (inchangé)")

print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))
if FAILS > 0 then
	print("Sortie des modules :")
	dumpLog()
end
