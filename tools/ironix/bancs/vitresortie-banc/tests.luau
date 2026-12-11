--!nocheck
-- Scenarios du banc « vitre traversable en sortant » (Cantin 11/12) : Shared/ShopGlassExit, ShopGlassExitController
-- (client) et les deux sorties de PvPService. Ajouts purs au faux Roblox : GetServerTimeNow, GetBoundingBox, Heartbeat.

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
SOURCES["stub/ProductIdsProd"] = "return { IsDev = false }"
SOURCES["stub/SkillTree"] = "return { Lock = { UntilAttribute = \"LockedUntil\" }, LockOn = function() return LOCKSTATE.on end }"
SOURCES["stub/ShopGrowth"] = "return { MinBack = 8 }"
LOCKSTATE = { on = true }

-- Arbre Shared minimal : vrais Features, DeepFreeze, ShopInside et ShopGlassExit ; ProductIds, SkillTree et ShopGrowth bouchons.
local function sharedTree(name, parent, dev)
	local shared = make("Folder", { Name = name }, parent)
	local config = make("Folder", { Name = "Config" }, shared)
	moduleScript(config, "Features", "shared/Config/Features.luau")
	moduleScript(config, "DeepFreeze", "shared/Config/DeepFreeze.luau")
	moduleScript(config, "ProductIds", if dev then "stub/ProductIdsDev" else "stub/ProductIdsProd")
	moduleScript(config, "SkillTree", "stub/SkillTree")
	moduleScript(config, "ShopGrowth", "stub/ShopGrowth")
	moduleScript(shared, "ShopInside", "shared/ShopInside.luau")
	moduleScript(shared, "ShopGlassExit", "shared/ShopGlassExit.luau")
	return shared
end

local function section(t) print("-- " .. t) end

section("1. interrupteur")
check(SOURCES["shared/Config/DeepFreeze.luau"] ~= nil, "Config/DeepFreeze present")
local prodShared = sharedTree("Shared", ServerScriptService, false)
local ExitProd = requireModule(prodShared.ShopGlassExit, "server")
local FeaturesProd = requireModule(prodShared.Config.Features, "server")
check(FeaturesProd.ShopGlassExitThrough == false and FeaturesProd.ShopGlassExitThroughDev == true, "PROD coupe, DEV allume (convention des voisins)")
check(ExitProd.On() == false, "jeu PROD : regle eteinte")
check(ExitProd.LetsWalkOut(make("Model", { Name = "P" }), NOW) == false, "jeu PROD : le serveur sort comme avant")

-- 2. geometrie : vitre de la porte en z = -40 (epaisseur sur Z), Bounds au centre de la boutique.
section("2. geometrie (cote rue / dedans)")
local devShared = sharedTree("Shared", ReplicatedStorage, true)
local Exit = requireModule(devShared.ShopGlassExit, "client")
check(Exit.On() == true, "jeu DEV : regle allumee")
local glassCf, glassSize, boundsCenter = CFrame.new(0, 5, -40), Vector3.new(12, 10, 1), Vector3.new(0, 18, 0)
check(math.abs(Exit.Outward(glassCf, glassSize, boundsCenter, Vector3.new(0, 3, -30)) + 10) < 1e-9, "dedans : -10")
check(math.abs(Exit.Outward(glassCf, glassSize, boundsCenter, Vector3.new(3, 3, -50)) - 10) < 1e-9, "rue : +10")
-- Boutique tournee de 90 degres : vitre en x = 40, epaisseur sur X dans son repere, rue vers +X.
local turned = CFrame.new(40, 5, 0) * CFrame.Angles(0, math.rad(90), 0)
check(Exit.Outward(turned, Vector3.new(12, 10, 1), Vector3.new(0, 18, 0), Vector3.new(35, 3, 0)) < 0, "tournee : dedans negatif")
check(Exit.Outward(turned, Vector3.new(12, 10, 1), Vector3.new(0, 18, 0), Vector3.new(45, 3, 2)) > 0, "tournee : rue positif")
check(Exit.Outward(CFrame.new(40, 5, 0), Vector3.new(1, 10, 12), Vector3.new(0, 18, 0), Vector3.new(44, 3, 0)) > 0, "epaisseur sur X : rue positif")

section("3. droit de traverser (Latch)")
local M = Exit.ExitMargin
check(M == 3 and Exit.NearMargin == 4, "V0 : 3 studs pour etre sorti, 4 autour de Bounds")
check(Exit.Latch(false, true, true, -5) == true, "dedans derriere la vitre : acquis")
check(Exit.Latch(false, true, true, 0.5) == false, "dans Bounds mais devant la vitre : rien (de dehors on ne passe pas)")
check(Exit.Latch(false, false, true, 1) == false, "dehors pres de la vitre : rien")
check(Exit.Latch(true, false, true, 1) == true, "en train de sortir (1 stud devant) : garde")
check(Exit.Latch(true, false, true, M - 0.01) == true, "juste avant la marge : garde")
check(Exit.Latch(true, false, true, M) == false, "a la marge : sorti")
check(Exit.Latch(true, false, false, 1) == false, "loin de Bounds (sur le cote) : sorti")

section("4. verrou et interdiction")
local plotL = make("Model", { Name = "PL" })
plotL:SetAttribute("PlotIndex", 3)
check(Exit.Locked(plotL, NOW) == false and Exit.LetsWalkOut(plotL, NOW) == true, "sans verrou : on sort a pied")
plotL:SetAttribute("LockedUntil", NOW + 30)
check(Exit.Locked(plotL, NOW) == true and Exit.LetsWalkOut(plotL, NOW) == false, "verrouillee : grille, le serveur sort comme avant")
check(Exit.Locked(plotL, NOW + 31) == false, "verrou fini")
LOCKSTATE.on = false
check(Exit.Locked(plotL, NOW) == false, "Features.ShopLock coupe : le verrou ne compte pas")
LOCKSTATE = { on = true }
local someone = make("Player", { Name = "X", UserId = 9 }, nil)
someone:SetAttribute("RobCooldown_3", NOW + 20)
check(Exit.Banned(someone, plotL, NOW) == true and Exit.Banned(someone, plotL, NOW + 21) == false, "interdiction RobCooldown_<PlotIndex>")

-- 5. Controleur client : moi = Bob (UserId 2), boutique d'Alice (UserId 1).
section("5. controleur : dehors bloque, dedans traverse, sorti ne revient pas")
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
local leafL = make("Model", { Name = "Leaf_L" }, window)
local leafR = make("Model", { Name = "Leaf_R" }, window)
local glassL = make("Part", { Name = "Glass", CFrame = CFrame.new(-3, 5, -40), Size = Vector3.new(6, 10, 0.4), CanCollide = true }, leafL)
local glassR = make("Part", { Name = "Glass", CFrame = CFrame.new(3, 5, -40), Size = Vector3.new(6, 10, 0.4), CanCollide = true }, leafR)
local trim = make("Part", { Name = "Trim", CFrame = CFrame.new(0, 10.2, -40), Size = Vector3.new(12, 0.4, 0.4), CanCollide = false }, window)
window:SetAttribute("Broken", false)
CollectionService:AddTag(plot, "PlayerPlot")

local controllerModule = moduleScript(make("Folder", { Name = "Controllers" }, StarterPlayer), "ShopGlassExitController", "client/Controllers/ShopGlassExitController.luau")
local Controller = requireModule(controllerModule, "client")
Controller.Start()

local function at(x, y, z)
	root.CFrame = CFrame.new(x, y, z)
	HEARTBEAT:Fire(0.2)
end
local function solid()
	return glassL.CanCollide == true and glassR.CanCollide == true
end
local function open()
	return glassL.CanCollide == false and glassR.CanCollide == false
end

at(0, 3, -60)
check(solid(), "dehors loin : vitre solide")
at(0, 3, -40.7)
check(solid(), "dehors contre la vitre (racine collee au verre) : solide, on n'entre pas")
at(0, 3, -30)
check(open(), "dedans, porte intacte : la vitre se traverse")
check(trim.CanCollide == false, "piece deja sans collision : laissee telle quelle")
check(#Controller.GetPassable() == 1 and Controller.GetPassable()[1] == "Plot_1", "GetPassable : Plot_1")
at(0, 3, -39.5)
check(open(), "en train de passer : traversable")
at(0, 3, -41.5)
check(open(), "1,5 stud dehors : toujours traversable (sortie en cours)")
at(0, 3, -43.5)
check(solid(), "3,5 studs dehors : sorti, la vitre redevient solide")
at(0, 3, -41.5)
check(solid(), "revenu contre la vitre : solide, il ne peut pas revenir a travers")
at(0, 3, -40.7)
check(solid(), "collee au verre de dehors : toujours solide")
check(trim.CanCollide == false, "piece sans collision jamais remise")

section("6. voleur qui porte un objet : meme regle (le portage ne change rien ici)")
local carried = make("Part", { Name = "ITM_Carried", CFrame = CFrame.new(0, 8, -30), Size = Vector3.new(2, 2, 2), CanCollide = false }, character)
at(0, 3, -30)
check(open(), "porteur dedans : traverse")
at(0, 3, -45)
check(solid(), "porteur sorti : solide")
carried.Parent = nil

section("7. vitre cassee : rien ne change")
window:SetAttribute("Broken", true)
glassL.CanCollide = false
glassR.CanCollide = false -- WindowService.hideGlass
at(0, 3, -30)
check(open() and #Controller.GetPassable() == 0, "cassee, dedans : rien de touche par le client")
at(0, 3, -50)
check(open(), "cassee, sorti : le client ne la rend pas solide (c'est le serveur qui la refait)")
at(0, 3, -30)
window:SetAttribute("Broken", false)
glassL.CanCollide = true
glassR.CanCollide = true -- WindowService.restoreGlass, joueur dedans (reconstruction forcee)
HEARTBEAT:Fire(0.2)
check(open(), "reconstruite avec moi dedans : je peux sortir a travers")
at(0, 3, -45)
check(solid(), "puis sorti : solide")

section("8. grille du verrou et interdiction : pas de traversee")
plot:SetAttribute("LockedUntil", NOW + 30)
at(0, 3, -30)
check(solid(), "verrouillee : la vitre reste solide (le serveur le sort, comme avant)")
NOW += 31
HEARTBEAT:Fire(0.2)
check(open(), "verrou fini : traversable")
bob:SetAttribute("RobCooldown_1", NOW + 20)
HEARTBEAT:Fire(0.2)
check(solid(), "interdit de cette boutique : solide (sorti par le serveur, comme avant)")
bob:SetAttribute("RobCooldown_1", nil)
HEARTBEAT:Fire(0.2)
check(open(), "interdiction finie : traversable")

section("9. proprietaire : rien ici (PlotDoorController)")
plot:SetAttribute("OwnerUserId", 2)
HEARTBEAT:Fire(0.2)
check(solid() and #Controller.GetPassable() == 0, "ma boutique : ce controleur rend tout et ne touche plus rien")
plot:SetAttribute("OwnerUserId", 1)
at(0, 3, -60)

section("10. boutique libre et fond de boutique")
plot:SetAttribute("OwnerUserId", 0)
at(0, 3, -30)
check(open(), "parcelle libre : on sort aussi a travers")
at(0, 3, 20)
check(solid(), "derriere le mur du fond (ShopInside) : pas dedans, rien")
at(0, 3, -60)

section("11. cablage serveur (PvPService)")
local pvp = SOURCES["server/Services/PvPService.luau"]
check(string.find(pvp, "ShopInside.Enabled()) and not glassExitWalks(plot) then", 1, true) ~= nil, "sortie porte intacte : sautee si on sort a pied")
check(string.find(pvp, "if glassExitWalks(model) then\n\t\treturn", 1, true) ~= nil, "reconstruction : plus de teleportation si on sort a pied")
check(string.find(pvp, "for _, player in ejectFrom(plot, owner, banned) do", 1, true) ~= nil, "joueur interdit : toujours sorti")
check(string.find(pvp, 'Shared:FindFirstChild("ShopGlassExit")', 1, true) ~= nil, "module protege (absent : comme avant)")
local skill = SOURCES["shared/Config/SkillTree.luau"]
check(string.find(skill, 'UntilAttribute = "LockedUntil"', 1, true) ~= nil and string.find(skill, "LockOn = lockOn", 1, true) ~= nil, "SkillTree : meme attribut et LockOn que le bouchon")

print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))
if FAILS > 0 then
	print("Sortie des modules :")
	dumpLog()
end
