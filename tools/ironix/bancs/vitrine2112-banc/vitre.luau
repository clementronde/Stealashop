-- vitrine2112, scénarios client (vrais WindowService, WindowController, ShatterController, UI/LocalHide ; monde du banc a16) :
-- la vitrine est refaite par le serveur ; est-elle visible chez ce joueur ? Un effet (film d'ouverture, FilmEaseWalls) la
-- cache par UI/LocalHide, un AUTRE joueur la frappe, le film finit, l'autre la casse, le serveur la refait.
--   vitre       visible une fois refaite, et aux casses suivantes ; un film en cours la garde cachée
--   vitrecoupe  WindowGlassUnstick coupé : refaite mais invisible, pour toujours (le symptôme)
local ON = VITRE_MODE == "vitre"
local ID = "STORE_Z1_Superette"

local function main()
	local WS = requireModule(MODULES["server/Services/WindowService.luau"], "server")
	WS.Init()
	taskLib.spawn(WS.Start)
	local WC = requireModule(MODULES["client/Controllers/WindowController.luau"], "client")
	local SC = requireModule(MODULES["client/Controllers/ShatterController.luau"], "client")
	local Hide = requireModule(MODULES["client/Controllers/UI/LocalHide.luau"], "client")
	WC.Init()
	taskLib.spawn(WC.Start)
	taskLib.spawn(SC.Start)
	step(0.5)
	local glass = WC.GetWindow(ID)
	local base = glass.Transparency
	check(glass.LocalTransparencyModifier == 0 and base < 1, "V0 au départ : visible")
	local function hitOnce()
		for _, handler in FAKE_REMOTES.HitWindow.serverHandlers do
			taskLib.spawn(handler, OTHER, ID)
		end
		step(0.25)
	end
	local function breakIt()
		DAMAGE[OTHER] = 1000
		hitOnce()
		check(WS.IsBroken(ID), "   cassée par l'autre joueur")
		step(1)
	end
	local function rebuild()
		check(WS.Rebuild(ID) == true and glass:GetAttribute("Broken") == false and glass.Transparency == base, "   refaite par le serveur")
		step(0.5)
	end
	Hide.Hide("FilmEaseWalls#1", glass)
	DAMAGE[OTHER] = 0.5
	hitOnce()
	check(not WS.IsBroken(ID), "V1 frappée pendant le film, pas cassée")
	Hide.ShowAll("FilmEaseWalls#1")
	step(0.2)
	breakIt()
	rebuild()
	print(string.format("  mesure %s : vitrine refaite, masque local %.2f", VITRE_MODE, glass.LocalTransparencyModifier))
	check((glass.LocalTransparencyModifier == 0) == ON, if ON then "V2 refaite : visible chez ce joueur" else "V2 coupé : refaite mais invisible")
	breakIt()
	rebuild()
	check((glass.LocalTransparencyModifier == 0) == ON, if ON then "V3 casse suivante : visible" else "V3 coupé : toujours invisible à la casse suivante")
	if ON then
		glass.LocalTransparencyModifier = 1 -- masque oublié par un autre effet (remis après coup)
		breakIt()
		rebuild()
		check(glass.LocalTransparencyModifier == 0, "V4 masque oublié : retiré à la vitrine refaite")
		breakIt()
		Hide.Hide("FilmEaseWalls#2", glass)
		rebuild()
		check(glass.LocalTransparencyModifier == 1, "V5 refaite pendant un film : reste cachée pour le film")
		Hide.ShowAll("FilmEaseWalls#2")
		check(glass.LocalTransparencyModifier == 0, "V6 fin du film : visible")
	end
	summary()
end
main()
