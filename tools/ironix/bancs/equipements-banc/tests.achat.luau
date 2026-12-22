-- Banc equipements, passe « achat » (22/12) : vrai DataService (faux ProfileStore), le plus cher des équipements, session
-- fermée puis rouverte. Attentes en littéraux.
do
	BENCH_PRODUCT_IDS.Pick = function() return 0 end
	function Methods.GetNetworkPing() return 0.05 end
	function Methods.Kick() error("joueur expulsé") end
	FAKE_NET.Server.UseGear = { Connect = function() end }
	FAKE_NET.Server.BuyGear = { Connect = function() end }
	local Data = requireModule(MODULES["server/Services/DataService.luau"], "server")
	local G = requireModule(MODULES["server/Services/GearService.luau"], "server")
	SPEED[A], SPEED[B] = {}, {}
	Data.Init()
	G.Init()
	step(3)
	local data = Data.Get(A)
	check(data ~= nil and data.Gear == nil and A:GetAttribute("GearOwned") == "", "A1 profil neuf : aucun équipement")
	data.Cash = 60e15
	data.Gear = { "Jetpack", "Slap", "Jetpack2" } -- deux Id d'une version plus récente
	check(G.Buy(A, "Invisible") == true, "A2 cape à 50 Qa achetée")
	check(Data.Get(A).Cash == 10e15, `A3 60 Qa - 50 Qa = 10 Qa (lu {Data.Get(A).Cash})`)
	check(not G.Buy(A, "Invisible") and Data.Get(A).Cash == 10e15, "A4 pas payée deux fois")
	check(#ECO == 1 and ECO[1].amount == 50e15 and ECO[1].balance == 10e15, "A5 télémétrie : 50 Qa, solde 10 Qa")

	local function comeBack(old)
		Players.PlayerRemoving:Fire(old)
		old.Character:Destroy()
		old:Destroy()
		step(1)
		local fresh = addPlayer(old.Name, old.UserId)
		SPEED[fresh] = {}
		Players.PlayerAdded:Fire(fresh)
		step(3)
		return fresh
	end
	local again = comeBack(A)
	local saved = Data.Get(again)
	check(table.concat(saved.Gear, ",") == "Jetpack,Slap,Jetpack2,Invisible", `A6 profil relu : rien d'effacé (lu {table.concat(saved.Gear, ",")})`)
	check(saved.Cash == 10e15 and G.Owns(again, "Invisible") and G.Owns(again, "Slap") and again:GetAttribute("GearOwned") == "Slap,Invisible", "A7 argent et équipements retrouvés")

	Data.Get(B).Cash = 50e15 - 8 -- le nombre juste en dessous de 50 Qa (écart de 8 à cette taille)
	check(not G.Buy(B, "Invisible") and Data.Get(B).Cash == 50e15 - 8 and Data.Get(B).Gear == nil, "A8 un cran sous 50 Qa : refusé, rien débité")
	Data.Get(B).Cash = 50e15
	check(G.Buy(B, "Invisible") and Data.Get(B).Cash == 0 and #Data.Get(B).Gear == 1, "A9 50 Qa tout juste : achetée, reste 0")
	local backB = comeBack(B)
	check(G.Owns(backB, "Invisible") and Data.Get(backB).Cash == 0, "A10 gardée après le retour")
	summary()
end
