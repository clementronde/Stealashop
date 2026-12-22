---------------------------------------------------------------- ouvriers2212 : ce que chaque joueur voit
-- Après le monde du banc l953casse (faux Roblox d'a53 ; magasins STORE_Z1_Banc en 0 et STORE_Z1_Autre en x = 300). Vrais
-- WindowRepairController, Nuage, Ouvriers et Cadence de Clément. client : allumé. clientcoupe : WindowRepairWorkers coupé
-- (magasin PNJ après capture seulement, NpcCatchWorkers allumé).
local ON = SMASH_PASS == "client"
section(SMASH_PASS)
Methods.GetPivot = Methods.GetPivot or function(self) return self.CFrame end
INPUT = { PreferredInput = Enum.PreferredInput.KeyboardAndMouse }
local input = INPUT
do -- UserInputService, absent du faux Roblox d'a53 (WindowRepairController y lit PreferredInput)
	local g = requireModule(probe, "client")
	local before = g.GetService
	g.GetService = function(self, name)
		return if name == "UserInputService" then INPUT else before(self, name)
	end
end
local repairModule = moduleScript(controllers, "WindowRepairController", "client/Controllers/WindowRepairController.luau")
local PREFIX = "StoreSmash_Repair_"
local function scenes()
	local names = {}
	for _, child in Workspace:GetChildren() do
		if string.sub(child.Name, 1, #PREFIX) == PREFIX then
			table.insert(names, string.sub(child.Name, #PREFIX + 1))
		end
	end
	table.sort(names)
	return table.concat(names, " ")
end
local function now()
	return Workspace:GetServerTimeNow()
end
local function wipe()
	advance(6)
	check(scenes() == "", "   plus rien dans Workspace ensuite")
end
-- Boutique : Bounds 64 × 36 × 80 posé au sol, porte au milieu de la face −Z (la rue), vitres de façade et de côté.
local function plotAt(name, x, z)
	local plot = make("Model", { Name = name }, folder(Workspace, "Hub_" .. name))
	part(plot, "Bounds", Vector3.new(64, 36, 80), Vector3.new(x, 18, z), { Transparency = 1, CanCollide = false })
	local door = make("Model", { Name = "PlotDoor" }, plot)
	part(door, "Window", Vector3.new(18, 10.5, 0.6), Vector3.new(x, 5.9, z - 40), { Transparency = 0.5 })
	local up = folder(folder(plot, "Floor_2"), "Frame")
	local front = part(up, "Pane_FR", Vector3.new(20, 14, 0.3), Vector3.new(x + 20, 26, z - 39.6))
	local side = part(up, "Pane_L_01", Vector3.new(0.3, 14, 22), Vector3.new(x - 31.6, 26, z - 27))
	addTag(plot, "PlayerPlot")
	return plot, front, side
end
local PLOT, FRONT, SIDE = plotAt("PLOT_Shop_01", 0, 160) -- porte en z = 120
shared("Net/Net", "server") -- remotes créés par le serveur avant le client
requireModule(repairModule, "client").Start()
advance(0.2)
check(scenes() == "", "O1 rien avant une réparation")
camera.CFrame = CFrame.new(0, 10, 70)

if ON then
	section("magasin PNJ, réparation prévue (annoncée 5 s avant)")
	shop:SetAttribute("WindowRepairAt", now() + 5)
	advance(4.8)
	check(scenes() == "", "N1 rien avant l'heure")
	advance(0.4)
	check(scenes() == "STORE_Z1_Banc", "N2 ouvriers à l'heure publiée")
	advance(4.5)
	check(scenes() == "STORE_Z1_Banc", "N3 encore là à 4,7 s")
	advance(0.5)
	check(scenes() == "", "N4 tout est retiré à 5,2 s")

	section("recassée pendant la réparation")
	shop:SetAttribute("WindowRepairAt", now())
	advance(2)
	check(scenes() == "STORE_Z1_Banc", "R1 au travail")
	shop:SetAttribute("WindowRepairAt", nil)
	check(scenes() == "", "R2 arrêt net à la casse, tout est retiré")
	shop:SetAttribute("WindowRepairAt", now() + 3)
	advance(1)
	shop:SetAttribute("WindowRepairAt", nil)
	advance(4)
	check(scenes() == "", "R3 réparation annulée avant son début : rien")

	section("boutique d'un joueur : la porte")
	PLOT:SetAttribute("WindowRepairAt", now())
	advance(1)
	check(scenes() == "PLOT_Shop_01_F", "B1 ouvriers devant la boutique")
	local folderB = Workspace:FindFirstChild(PREFIX .. "PLOT_Shop_01_F")
	local count, inside, solid, low, best = 0, 0, 0, math.huge, 0
	for _ = 1, 20 do
		advance(0.1)
		for _, p in folderB:GetDescendants() do
			if p:IsA("BasePart") and p.Transparency < 1 then
				count += 1
				best += 1
				if p.CanCollide then
					solid += 1
				end
				local z = p.CFrame.Position.Z
				if z > 128 then
					inside += 1
				end
				low = math.min(low, p.CFrame.Position.Y)
			end
		end
	end
	print(string.format("  mesure porte : %d pièces lues, %d au fond de la boutique, plus basse %.1f", count, inside, low))
	check(count > 0 and inside == 0, "B2 côté rue (porte en z = 120), jamais au fond de la boutique")
	check(solid == 0, "B3 aucune pièce solide : personne n'est bloqué")
	check(low > -3 and low < 6, "B4 au sol")
	wipe()

	section("vitre de l'étage traversée : réparée 6 s après le trou")
	local serverNet = shared("Net/Net", "server").Server
	serverNet.GlassThrow:FireAll("Hole", FRONT, Vector3.new(20, 26, 120.4), Vector3.new(0, 0, -1), nil, nil, true)
	advance(0.7)
	check(scenes() == "", "E1 rien à 0,7 s")
	advance(0.7)
	check(scenes() == "PLOT_Shop_01_F", "E2 ouvriers de 1 s à 6 s")
	advance(4.3)
	check(scenes() == "PLOT_Shop_01_F", "E3 encore là à 5,7 s")
	advance(0.6)
	check(scenes() == "", "E4 fini à 6,3 s")
	serverNet.GlassThrow:FireAll("Hole", SIDE, Vector3.new(-31.6, 26, 133), Vector3.new(-1, 0, 0), nil, nil, true)
	advance(2)
	check(scenes() == "PLOT_Shop_01_L", "E5 vitre de côté : ouvriers du bon côté")
	serverNet.GlassThrow:FireAll("Hole", SIDE, Vector3.new(-31.6, 26, 133), Vector3.new(-1, 0, 0), nil, nil, false)
	advance(0.1)
	check(scenes() == "", "E6 retraversée : arrêt net")
	advance(1.3)
	check(scenes() == "PLOT_Shop_01_L", "E7 et une nouvelle réparation")
	wipe()

	section("distance, arrivée tardive, film de sa propre ouverture")
	camera.CFrame = CFrame.new(0, 10, 172) -- façade du magasin en z = 20 : 152 studs
	shop:SetAttribute("WindowRepairAt", now())
	advance(0.2)
	check(scenes() == "", "D1 à 152 studs : rien")
	camera.CFrame = CFrame.new(0, 10, 70)
	shop:SetAttribute("WindowRepairAt", now() - 6)
	advance(0.2)
	check(scenes() == "", "D2 appris 6 s après : rien")
	opener:SetAttribute("RevealProtected", true)
	shop:SetAttribute("WindowRepairAt", now())
	advance(0.2)
	check(scenes() == "", "D3 pendant sa cinématique : rien")
	opener:SetAttribute("RevealProtected", nil)
	shop:SetAttribute("WindowRepairAt", now() - 0.01)
	advance(0.5)
	check(scenes() == "STORE_Z1_Banc", "D4 hors cinématique : ouvriers")
	opener:SetAttribute("RevealProtected", true)
	advance(0.5)
	check(scenes() == "", "D5 cinématique lancée pendant la réparation : retirés")
	opener:SetAttribute("RevealProtected", nil)
	wipe()

	section("aube : tout se répare d'un coup, 6 façades à portée")
	local many = { shop, PLOT }
	for i, x in { -90, 90, -45, 45 } do
		local p = plotAt("PLOT_Shop_1" .. i, x, 160)
		table.insert(many, p)
	end
	advance(0.1)
	local function all()
		for _, m in many do
			m:SetAttribute("WindowRepairAt", now())
		end
		advance(0.3)
		local list = scenes()
		return if list == "" then 0 else #string.split(list, " "), list
	end
	input.PreferredInput = Enum.PreferredInput.Touch
	local n, list = all()
	check(n == 2, "M1 téléphone : 2 scènes (lu " .. n .. ")")
	check(list == "PLOT_Shop_01_F STORE_Z1_Banc", "M2 les deux plus proches (lu " .. list .. ")")
	wipe()
	input.PreferredInput = Enum.PreferredInput.KeyboardAndMouse
	n, list = all()
	check(n == 4, "M3 ordinateur : 4 scènes (lu " .. n .. " : " .. list .. ")")
	wipe()
	check(shop.Window.Transparency == 0.5 and PLOT.PlotDoor.Window.Transparency == 0.5, "O9 les vitres ne sont jamais touchées")
else
	PLOT:SetAttribute("WindowRepairAt", now())
	advance(0.5)
	check(scenes() == "", "K1 coupé : rien devant une boutique")
	local serverNet = shared("Net/Net", "server").Server
	serverNet.GlassThrow:FireAll("Hole", FRONT, Vector3.new(20, 26, 120.4), Vector3.new(0, 0, -1), nil, nil, true)
	advance(2)
	check(scenes() == "", "K2 coupé : rien pour un trou de vitre")
	advance(5)
	shop:SetAttribute("WindowRepairAt", now())
	advance(1)
	check(scenes() == "STORE_Z1_Banc", "K3 coupé : magasin PNJ après capture, comme avant")
	wipe()
end
print(string.format("%d vérification(s), %d échec(s)", CHECKS, FAILS))
