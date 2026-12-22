---------------------------------------------------------------- banc vitres889, partie « reflets » (L-869, 13/12)
-- Après le monde du banc a16 (magasin A « STORE_Z1_Superette », vitre MeshPart, joueur local LOCAL, autre joueur OTHER) :
-- un Decal FX_WindowGlints (Transparency 0,2) et un autre Decal sur la vitre A, puis les vrais WindowService (serveur),
-- WindowController et ShatterController (client). REFLETS_MODE = "on" : tels quels (allumé) ; "off" : coupé.
local ON = REFLETS_MODE == "on"
local A = "STORE_Z1_Superette"

local function known(inst, key, value)
	rawget(inst, "_known")[key] = true
	rawget(inst, "_props")[key] = value
end

local function main()
	print(`== Banc vitres889, reflets FX_WindowGlints (interrupteur {if ON then "allumé" else "coupé"})`)
	local windowA = Workspace.Map.STORE_Z1_Superette.Window
	local glints = new("Decal", { Name = "FX_WindowGlints", Transparency = 0.2 }, windowA)
	known(glints, "LocalTransparencyModifier", 0)
	local other = new("Decal", { Name = "Logo", Transparency = 0.3 }, windowA)
	known(other, "LocalTransparencyModifier", 0)
	-- 22/12 : propriétés réelles que le faux Roblox du banc a16 ne connaît pas, lues par WindowController (barre de PV L-889).
	for _, gui in ReplicatedStorage.Assets.UI:GetDescendants() do
		if gui:IsA("BillboardGui") then
			known(gui, "SizeOffset", Vector2.new(0, 0))
		end
	end
	known(Workspace.CurrentCamera, "ViewportSize", Vector2.new(1280, 720))
	known(Workspace.CurrentCamera, "WorldToViewportPoint", function(_, _p)
		return Vector3.new(640, 360, 10), true
	end)

	local WS = requireModule(MODULES["server/Services/WindowService.luau"], "server")
	WS.Init()
	taskLib.spawn(WS.Start)
	local WC = requireModule(MODULES["client/Controllers/WindowController.luau"], "client")
	local SC = requireModule(MODULES["client/Controllers/ShatterController.luau"], "client")
	WC.Init()
	taskLib.spawn(WC.Start)
	taskLib.spawn(SC.Start)
	step(0.5)
	check(windowA:GetAttribute("WindowId") == A, "vitre A enregistrée par le serveur")

	local hitHandlers = FAKE_REMOTES.HitWindow.serverHandlers
	local function serverHit(player, windowId)
		for _, handler in hitHandlers do
			taskLib.spawn(handler, player, windowId)
		end
	end
	local OTHER = Players:FindFirstChild("Clement")

	print("\n== 1. Premier coup d'un autre joueur : la vitre se creuse (vraie vitre cachée en local)")
	DAMAGE[OTHER] = 1
	serverHit(OTHER, A)
	step(0.15)
	check(windowA.LocalTransparencyModifier == 1, "vraie vitre cachée en local (verre creusé à sa place)")
	if ON then
		check(glints.LocalTransparencyModifier == 1, "FX_WindowGlints caché avec elle (LocalTransparencyModifier 1)")
	else
		check(glints.LocalTransparencyModifier == 0, "coupé : FX_WindowGlints reste visible, comme avant")
	end
	check(other.LocalTransparencyModifier == 0 and glints.Transparency == 0.2, "autre Decal intact ; Transparency de FX_WindowGlints inchangée côté serveur")

	print("\n== 2. Casse : le serveur cache la vitre ; le verre creusé part, la vitre revient en local")
	DAMAGE[OTHER] = 1000
	serverHit(OTHER, A)
	step(0.5)
	check(windowA:GetAttribute("Broken") == true and windowA.Transparency == 1, "vitre cassée côté serveur")
	check(windowA.LocalTransparencyModifier == 0, "vraie vitre rendue en local (cachée par le serveur)")
	check(glints.LocalTransparencyModifier == 0, "LocalTransparencyModifier de FX_WindowGlints rendu (0)")
	if ON then
		check(glints.Transparency == 1, "FX_WindowGlints caché par le serveur (Transparency 1)")
	else
		check(glints.Transparency == 0.2, "coupé : FX_WindowGlints reste en l'air, comme avant (Transparency 0,2)")
	end
	check(other.Transparency == 0.3, "autre Decal jamais touché")

	print("\n== 3. Reconstruction : valeur d'avant rendue")
	WS.Rebuild(A)
	step(0.2)
	check(windowA:GetAttribute("Broken") == false and windowA.Transparency == 0.55, "vitre reconstruite (verre de Clément)")
	check(glints.Transparency == 0.2 and glints.LocalTransparencyModifier == 0, `FX_WindowGlints rendu à 0,2 (lu : {glints.Transparency})`)

	print("\n== 4. Encore un tour : creusée, puis vitre neuve à la reconstruction")
	DAMAGE[OTHER] = 1
	serverHit(OTHER, A)
	step(0.15)
	check(glints.LocalTransparencyModifier == (if ON then 1 else 0), "deuxième creux : même règle")
	DAMAGE[OTHER] = 1000
	serverHit(OTHER, A)
	step(0.5)
	WS.Rebuild(A)
	step(0.2)
	check(glints.Transparency == 0.2 and glints.LocalTransparencyModifier == 0, "après la deuxième casse : rendu à 0,2")
	summary()
end

local ok, err = pcall(main)
if not ok then
	FAILS += 1
	print("  ÉCHEC erreur : " .. tostring(err))
	summary()
end
