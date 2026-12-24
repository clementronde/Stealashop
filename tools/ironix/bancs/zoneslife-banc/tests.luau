-- Banc zoneslife : les vérifications. Attentes en littéraux, tirées des deux notes de Clément du 24/12 et de la lumière relevée dans la
-- place (jamais de Config/ZoneMoments ni de la recette du module).
local LABEL = "banc zoneslife"
local X = { 60, 200, 400, 600, 850, 1080, 1330, 1600, 1890, 2150, 2500, 2840 } -- un point de chaque rue
local DEV, TEST, LAB, PROD = 10774974820, 10778712931, 10779757060, 10774998269
local OFF = { ZoneCalmMoments = false, ZoneCalmMomentsDev = false, ZoneAmbience = false, ZoneAmbienceDev = false }

-- Un moment en route dans la zone `index`, `t` s après son départ.
local function playing(index, t, opts)
	opts = opts or {}
	opts.at = X[index]
	local W = world(opts)
	if W.till(W.playing, 200) == nil then
		check(false, `mise en place : aucun moment en zone {index}`)
	end
	W.playedAt = now()
	advance(t)
	return W
end
local function rgb(c, r, g, b)
	return near(c.R * 255, r, 0.01) and near(c.G * 255, g, 0.01) and near(c.B * 255, b, 0.01)
end

section("1. chaque zone, du démarrage à la fin")
-- Durées des en-têtes de Clément ; écart au milieu des deux magasins (studs, le long de la rue) 4 s après le départ, lu sur ses courbes.
local EACH = {
	[1] = { "Umbrella", 8.4, 41 },
	[2] = { "Crab", 9, 63 },
	[3] = { "Sleigh", 8.2, -7.4 }, -- traîneau à 2,7 ; ses rennes (12 pièces sur 18) 15,2 studs devant
	[5] = { "Rover", 10, 50.5 },
	[6] = { "Amphora", 7.5, 46 },
	[7] = { "PaperCrane", 10, 23 },
	[8] = { "Hamster", 9.4, 60 },
	[9] = { "Shield", 8, 55 },
	[10] = { "DryGrass", 8.4, 78 - 156 }, -- repère à l'entrée de la rue, 156 studs avant les magasins
	[11] = { "BabyDragon", 9, 12 },
	[12] = { "MantaRay", 12, 38 },
}
local all = {}
for index, spec in EACH do
	all[index] = spec[1]
	local folders = if index == 11 then "BabyDragon Rain" else spec[1]
	ASKED = {}
	local W = world({ at = X[index], dragon = true })
	advance(7)
	check(not W.playing() and W.links() == 0, `zone {index} : rien avant 8 s`)
	check(W.folders() == folders and W.visible() == 0, `zone {index} : les pièces attendent, rangées ({W.folders()})`)
	local wait = W.till(W.playing, 4)
	check(wait ~= nil and wait >= 0.9 and wait <= 2.2, `zone {index} : le moment part entre 8 et 9 s ({wait})`)
	check(W.links() == 1 and W.what() == spec[1], `zone {index} : une seule connexion par image`)
	advance(4)
	check(W.visible() > 0 and near(W.middle() - STORES[index], spec[3], 8), `zone {index} : on le voit, à sa place dans la rue ({W.middle() - STORES[index]} studs des magasins, attendu {spec[3]})`)
	local left = W.till(function() return not W.playing() end, 10)
	check(left ~= nil and near(4 + left, spec[2], 0.25), `zone {index} : il dure {spec[2]} s ({left and 4 + left})`)
	check(W.visible() == 0 and W.links() == 0 and W.folders() == folders, `zone {index} : fini, rangé, plus de travail par image`)
	check(W.sameLight() and W.warnings() == 0 and ENDLESS == 0, `zone {index} : lumière intacte, aucun message`)
	-- Les pièces attendues avant de partir (Config/ZoneMoments) sont exactement celles que le module demande.
	for _, moment in requireModule(ReplicatedStorage.Shared.Config.ZoneMoments, "client").Zones[index] do
		local want, extra = 0, ""
		for _, list in { moment.Pieces, moment.Layers or {} } do
			for _, name in list do
				want += 1
				extra ..= if (ASKED[moment.Model] or {})[name] then "" else " " .. name
			end
		end
		local asked = 0
		for _ in ASKED[moment.Model] or {} do
			asked += 1
		end
		check(asked == want and extra == "", `zone {index}, {moment.Make} : {asked} pièces demandées, {want} attendues{extra}`)
	end
end
do
	local W = world({ at = X[4] })
	advance(30, 0.1)
	check(not W.playing() and W.folders() == "", "zone 4 : ptérodactyle posé mais pas validé, rien")
	check(W.command() == "Warning: Zone 4: no moment now, it is not approved yet." and W.folders() == "", `et « /moment » le dit ({W.shown[1]})`)
	W = world({ at = X[4], approved = true })
	check(W.till(W.playing, 11) ~= nil and W.what() == "Pterodactyl", "son mot Off retiré : il part")
	local left = W.till(function() return not W.playing() end, 10)
	check(left ~= nil and near(left, 8, 0.25) and ENDLESS == 0, `il dure 8 s ({left})`)
	W = world({ at = 0 })
	advance(30, 0.1)
	check(not W.playing() and W.folders() == "", "au lobby : rien")
end

section("2. chaque condition de départ, une par une")
local function guard(W, index, away)
	local model = make("Model", { Name = "NPC_Guard" }, Workspace.ActiveGuards)
	model.PrimaryPart = make("Part", { Name = "HumanoidRootPart", CFrame = CFrame.new(X[index] + away, 3, 0) }, model)
	model:SetAttribute("TargetUserId", 77)
	return model
end
local function vehicle(tag, x, zone)
	local model = make("Model", { Name = tag }, Workspace)
	model.PrimaryPart = make("Part", { Name = "Root", CFrame = CFrame.new(x, 3, 20) }, model)
	model:SetAttribute("Zone", zone)
	addTag(model, tag)
	return model
end
local thing
local function remove()
	thing:Destroy()
end
local CAUSES = {
	{ "dans un magasin", function(W) W.walk(84, 100) end, function(W) W.walk(X[1]) end },
	{ "poursuivi", function(W) W.says.chased = true end, function(W) W.says.chased = false end },
	{ "un vigile poursuit un autre joueur à 89 studs", function(W) thing = guard(W, 1, 89) end, remove },
	{ "événement à thème", function(W) W.theme("Cloverfall", 600) end, function(W) W.theme(nil) advance(4) end },
	{ "décor d'événement", function(W) W.says.decor = "Disco" end, function(W) W.says.decor = nil end },
	{ "camion dans la zone", function() thing = vehicle("EventTruck", 100, 1) end, remove },
	{ "fourgon dans la zone", function() thing = vehicle("ArmoredVan", 100, nil) end, remove },
	{ "ouverture de colis", function(W) W.me:SetAttribute("RevealProtected", true) end, function(W) W.me:SetAttribute("RevealProtected", nil) end },
	{ "fenêtre ouverte", function(W) W.mask.Push("WindowHud", { KeepScreens = {} }) end, function(W) W.mask.Pop("WindowHud") end },
	{ "scène qui tient la caméra", function(W) W.camera.CameraType = Enum.CameraType.Scriptable end, function(W) W.camera.CameraType = Enum.CameraType.Custom end },
	{ "nuit", function() Workspace:SetAttribute("NightPhase", "Night") end, function() Workspace:SetAttribute("NightPhase", "Day") end },
	{ "tuto en cours", function(W) W.me:SetAttribute("TutorialStep", 3) end, function(W) W.me:SetAttribute("TutorialStep", 0) end },
	{ "VISUAL EFFECTS OFF", function(W) W.me:SetAttribute("VfxEnabled", false) end, function(W) W.me:SetAttribute("VfxEnabled", true) end },
	{ "mouvements réduits", function(W) W.gui.ReducedMotionEnabled = true end, function(W) W.gui.ReducedMotionEnabled = false end },
}
for _, cause in CAUSES do
	local W = world({ at = X[1] })
	cause[2](W)
	advance(20)
	check(not W.playing() and W.links() == 0, `{cause[1]} : rien ne part`)
	cause[3](W)
	check(W.till(W.playing, 3) ~= nil, `{cause[1]}, puis plus rien : le moment part`)
end
do
	local W = world({ at = X[1] })
	guard(W, 1, 91)
	vehicle("EventTruck", 200, 2)
	vehicle("ArmoredVan", 200, nil)
	Workspace.ActiveGuards.NPC_Guard:SetAttribute("TargetUserId", 77)
	check(W.till(W.playing, 11) ~= nil, "un vigile à 91 studs, un camion et un fourgon dans la zone d'à côté : le moment part")
	W = world({ at = X[1] })
	guard(W, 1, 20):SetAttribute("TargetUserId", 0)
	check(W.till(W.playing, 11) ~= nil, "un vigile à 20 studs qui ne poursuit personne : le moment part")
	W = world({ at = X[1] })
	Workspace:SetAttribute("NightPhase", "Warning")
	check(W.till(W.playing, 11) ~= nil, "l'alerte du soir n'est pas la nuit : le moment part")
	W = world({ at = 0 })
	advance(20, 0.1)
	W.walk(X[1])
	advance(7)
	check(not W.playing(), "arrivé depuis 7 s : les 8 s se comptent dans la zone")
	check(W.till(W.playing, 3) ~= nil, "puis le moment part")
end

section("3. arrêt en route, pour chaque cause")
local WHOLE = {} -- mort et zone quittée, en plus des causes
for _, cause in CAUSES do
	table.insert(WHOLE, cause)
end
table.insert(WHOLE, { "mort", function(W) W.me.Character.Humanoid.Health = 0 end, function(W) W.me.Character.Humanoid.Health = 100 end })
table.insert(WHOLE, { "zone quittée", function(W) W.walk(X[4]) end, function(W) W.walk(X[1]) end })
for _, cause in WHOLE do
	local W = playing(1, 3)
	local red = Workspace.ZoneLife_Umbrella.Red
	local full = red.Size.X
	cause[2](W)
	local noticed = W.till(W.stopping, 0.6, 1 / 30)
	advance(0.25)
	check(noticed ~= nil and W.playing() and red.CFrame.Y > -300 and red.Size.X < full * 0.95, `{cause[1]} : il rapetisse, il ne disparaît pas d'un coup`)
	local rest = W.till(function() return not W.playing() end, 1, 1 / 30)
	check(rest ~= nil and rest <= 0.35 and W.visible() == 0 and W.links() == 0, `{cause[1]} : fini en 0,5 s, tout rangé`)
	cause[3](W)
	advance(50, 0.1)
	check(not W.playing() and W.sameLight() and W.warnings() == 0, `{cause[1]} : il ne reprend pas, lumière intacte`)
end

section("4. l'intervalle entre deux moments")
for draw, gap in { [0] = 60, [1] = 100 } do
	local W = world({ at = X[2] })
	RAND = draw
	W.till(W.playing, 12)
	W.till(function() return not W.playing() end, 12)
	local wait = W.till(W.playing, 130)
	check(wait ~= nil and wait >= gap - 0.05 and wait <= gap + 1.2, `tirage {draw} : {gap} s après la fin du dernier ({wait})`)
end
do
	local W = playing(1, 3)
	W.walk(X[2])
	advance(20)
	check(not W.playing() and W.folders() == "Crab", `autre zone : ses pièces seulement ({W.folders()}), et l'attente continue`)
	local wait = W.till(W.playing, 60)
	check(wait ~= nil and near(wait + 20, 61, 1.5), `elle vaut pour toutes les zones ({wait and wait + 20})`)
	W.walk(0)
	advance(3)
	check(W.folders() == "" and W.links() == 0, "retour au lobby : plus aucune pièce, plus aucune connexion")
end

section("5. la petite pluie et sa lumière")
do
	local W = world({ at = X[11] })
	advance(178, 0.1)
	check(not W.playing() and W.folders() == "Rain" and W.visible() == 0, "zone 11 : rien pendant les 3 premières minutes")
	local wait = W.till(W.playing, 5)
	check(wait ~= nil, `la première pluie part à 3 minutes ({wait and 178 + wait})`)
	local from = now()
	advance(1.5)
	check(W.atm.Density > 0.3 and W.atm.Density < 0.35 and W.rates() > 0, "elle arrive en douceur")
	advance(10)
	local L, atm, cc = W.L, W.atm, W.cc
	check(near(L.Brightness, 1.76) and rgb(L.OutdoorAmbient, 157, 158.1, 176.9), `à pleine force : Brightness 1,76, ambiance extérieure voilée ({L.Brightness} ; {L.OutdoorAmbient})`)
	check(rgb(atm.Color, 194.35, 206.9, 225.25) and rgb(atm.Decay, 143.25, 161.6, 192.6) and near(atm.Density, 0.35) and near(atm.Haze, 1.5), `air voilé ({atm.Color} ; {atm.Decay} ; {atm.Density} ; {atm.Haze})`)
	check(rgb(cc.TintColor, 238, 243, 250) and near(cc.Saturation, 0.14) and near(cc.Contrast, 0.14), "teinte, saturation et contraste")
	check(L.ClockTime == 14 and L.Ambient == Color3.fromRGB(184, 168, 152) and cc.Brightness == 0.05 and atm.Glare == 0.1, "le reste de la lumière ne bouge pas")
	check(near(W.rates(), 1080, 32), `pleine pluie : 60, 220 et 260 gouttes d'une demi-seconde, à 3 % près ({W.rates()})`)
	check(W.count("Puddle") == 8 and W.count("Crown") == 12 and W.count("Ripple") == 5, "ordinateur : 8 flaques, 12 éclaboussures, 5 ronds")
	W.till(function() return not W.playing() end, 40)
	check(near(now() - from, 37, 0.3), `28 s de pluie, 9 s pour sécher ({now() - from})`)
	check(W.sameLight() and W.visible() == 0 and W.links() == 0 and W.rates() == 0, "finie : lumière rendue à l'identique, tout est rangé")
	local again = W.till(W.playing, 800, 0.25)
	check(again ~= nil and near(now() - from, 480, 1.6), `la suivante 8 minutes après, au plus tôt ({now() - from})`)
	RAND = 1
	W = world({ at = X[11] })
	RAND = 1
	W.till(W.playing, 200)
	from = now()
	advance(3)
	W.till(function() return not W.playing() end, 40)
	W.till(W.playing, 800, 0.25)
	check(near(now() - from, 720, 1.6), `12 minutes au plus tard ({now() - from})`)
end
for _, cause in WHOLE do
	local W = playing(11, 10, {})
	if cause[1] == "zone quittée" then
		W.walk(X[4])
	elseif cause[1] == "dans un magasin" then
		W.walk(2553, 100)
	elseif cause[1] == "un vigile poursuit un autre joueur à 89 studs" then
		guard(W, 11, 89)
	elseif cause[1] == "camion dans la zone" then
		vehicle("EventTruck", 2500, 11)
	elseif cause[1] == "fourgon dans la zone" then
		vehicle("ArmoredVan", 2500, nil)
	else
		cause[2](W)
	end
	W.till(W.stopping, 0.6, 1 / 30)
	advance(0.7)
	local half = W.rates()
	check(half > 0 and half < 900 or cause[1] == "zone quittée" or cause[1] == "dans un magasin", `pluie, {cause[1]} : elle baisse ({half})`)
	advance(0.9)
	check(W.rates() == 0, `pluie, {cause[1]} : arrêtée en 1,5 s`)
	local dry = W.till(function() return not W.playing() end, 14)
	check(dry ~= nil and near(dry + 1.6, 12, 0.3), `pluie, {cause[1]} : le sol sèche, puis tout est rangé ({dry and dry + 1.6})`)
	if cause[1] == "nuit" then
		Workspace:SetAttribute("NightPhase", "Day")
	elseif cause[1] == "événement à thème" then
		W.theme(nil)
	elseif cause[1] == "ouverture de colis" then
		W.me:SetAttribute("RevealProtected", nil)
	end
	advance(5)
	check(W.sameLight() and W.links() == 0 and W.warnings() == 0, `pluie, {cause[1]} : lumière rendue à l'identique`)
end

section("5 bis. zone 11 : le bébé dragon et la pluie")
do
	local W = world({ at = X[11], dragon = true })
	W.till(W.playing, 12)
	check(W.what() == "BabyDragon" and now() - W.startedAt < 10, `avant 3 minutes, le bébé dragon passe ({W.what()})`)
	advance(5)
	check(W.sameLight() and W.rates() == 0, "sans pluie ni voile")
	local rained = W.till(function() return W.what() == "Rain" end, 260)
	local at = now() - W.startedAt
	check(rained ~= nil and at >= 180 and at <= 260, `puis la pluie, après 3 minutes, dès que l'attente entre deux moments le permet ({at})`)
	local alone = true
	while W.playing() do
		advance(0.25, 0.05)
		alone = alone and (W.what() == nil or W.what() == "Rain") and Workspace.ZoneLife_BabyDragon.Body.CFrame.Y < -300
	end
	check(alone, "pas de bébé dragon pendant la pluie, séchage compris")
	local from = now()
	W.till(W.playing, 130)
	check(W.what() == "BabyDragon" and near(now() - from, 60, 1.6), `le bébé dragon revient 60 s après ({W.what()}, {now() - from})`)
	local together, rains, last = true, 0, nil
	for _ = 1, 2400 do
		advance(0.25, 0.25)
		rains += if W.what() == "Rain" and last ~= "Rain" then 1 else 0
		together = together and W.links() <= 1
		last = W.what()
	end
	check(together and rains == 1, `en 10 minutes de plus : une pluie, et jamais deux choses à la fois ({rains})`)
	W.walk(X[12])
	advance(25)
	check(W.folders() == "MantaRay" and W.sameLight(), `zone quittée : les deux ambiances sont détruites ({W.folders()})`)
end
do
	local W = world({ at = X[11], dragon = true })
	QUALITY = 2
	check(W.till(W.playing, 11) ~= nil and W.what() == "BabyDragon", "qualité 2 : le bébé dragon reste")
	advance(300, 0.25)
	check(W.folders() == "BabyDragon" and W.what() ~= "Rain", "qualité 2 : pas de pluie, pas même ses pièces")
	W = world({ at = X[11], dragon = true, switches = { ZoneAmbience = false, ZoneAmbienceDev = false } })
	advance(12)
	check(W.what() == "BabyDragon" and W.folders() == "BabyDragon", "ZoneCalmMoments seul : le bébé dragon seul")
	W = world({ at = X[11], dragon = true, switches = { ZoneCalmMoments = false, ZoneCalmMomentsDev = false } })
	check(W.till(W.playing, 200, 0.25) ~= nil and W.what() == "Rain" and W.folders() == "Rain", "ZoneAmbience seul : la pluie seule")
	W = world({ at = X[11], dragon = true })
	advance(1.5)
	check(W.command() == "Info: Zone 11 moment: Rain.", `« /moment » : la pluie ({W.shown[1]})`)
	W.says.chased = true
	W.till(function() return not W.playing() end, 14)
	W.says.chased = false
	check(W.command() == "Info: Zone 11 moment: BabyDragon." and W.what() == "BabyDragon", `« /moment » de nouveau : le bébé dragon ({W.shown[1]})`)
	W.till(function() return not W.playing() end, 14)
	check(W.command() == "Info: Zone 11 moment: Rain.", `et encore : la pluie ({W.shown[1]})`)
end

section("6. la nuit et les événements passent devant le voile")
do
	local W = playing(11, 10)
	Workspace:SetAttribute("NightPhase", "Night")
	advance(3.5)
	check(W.playing() and W.L.Brightness == 1 and rgb(W.L.OutdoorAmbient, 70, 80, 125) and W.L.ClockTime == 0, `la nuit tombe pendant que le sol sèche : la nuit exacte ({W.L.Brightness} ; {W.L.OutdoorAmbient})`)
	advance(12)
	check(not W.playing() and W.L.Brightness == 1 and rgb(W.L.OutdoorAmbient, 70, 80, 125) and W.atm.Density == 0.3, "puis rien ne bouge plus")
	Workspace:SetAttribute("NightPhase", "Day")
	advance(4)
	check(W.sameLight(), "à l'aube : la lumière du jour, exactement")
end
for mode, switches in { ["plusieurs thèmes"] = { AdminFixes1612 = true }, ["un seul thème"] = { AdminFixes1612 = false, AdminFixes1612Dev = false } } do
	-- Le même thème sans pluie, aux mêmes instants : ce que le jeu montre aujourd'hui.
	local dry = world({ at = 0, switches = switches })
	dry.theme("Cloverfall", 600)
	advance(4)
	local after4 = dry.light()
	advance(16)
	local after20 = dry.light()
	check(near(dry.atm.Density, 0.5, 0.01) and dry.cc.TintColor.R < 0.8, `{mode} : le thème du banc joue`)
	local function like(W, want)
		for i, value in W.light() do
			if not near(value, want[i], 1e-9) then
				print(`    valeur {i} : {value}, attendu {want[i]}`)
				return false
			end
		end
		return true
	end
	local W = playing(11, 10, { switches = switches })
	W.theme("Cloverfall", 600)
	advance(4)
	check(W.playing() and like(W, after4), `{mode} : entré pendant la pluie, il est exactement comme sans elle ({W.atm.Density} ; {W.atm.Color})`)
	W.theme(nil)
	advance(3)
	check(W.playing() and W.atm.Density > 0.3 and W.atm.Density < 0.35, `{mode} : parti avant que le sol soit sec, le voile reprend sa part ({W.atm.Density})`)
	advance(8)
	check(not W.playing() and W.sameLight(), `{mode} : la lumière rendue à l'identique`)
	W = playing(11, 10, { switches = switches })
	W.theme("Cloverfall", 600)
	advance(20)
	check(not W.playing() and like(W, after20), `{mode} : la pluie finie dessous ne le touche pas`)
	W.theme(nil)
	advance(4)
	check(W.sameLight(), `{mode} : sa sortie rend la lumière du jeu, jamais celle du voile`)
	W = playing(11, 10, { switches = switches })
	W.theme("Cloverfall", 600)
	advance(2.5)
	W.me:SetAttribute("RevealProtected", true) -- le voile ne bouge plus : à la sortie du thème, personne d'autre ne le réécrit
	W.theme(nil)
	advance(12)
	check(W.atm.Density > 0.3 and W.atm.Density < 0.35 and W.L.Brightness < 2.2, `{mode} : sorti pendant une ouverture de colis, le voile tenu revient dessous ({W.atm.Density})`)
	W.me:SetAttribute("RevealProtected", nil)
	advance(1.2)
	check(W.sameLight(), `{mode} : puis la lumière est rendue à l'identique`)
end
do -- la soirée DISCO (SkyController.SetEvening) couvre aussi le voile
	local dry = world({ at = 0 })
	dry.sky.SetEvening(1)
	advance(1)
	local evening = dry.L.Brightness
	local W = playing(11, 10)
	W.sky.SetEvening(1)
	advance(1)
	check(evening < 2 and near(W.L.Brightness, evening), `soirée d'un événement pendant la pluie : la soirée seule ({W.L.Brightness}, sans pluie {evening})`)
	W.sky.SetEvening(0)
	advance(40)
	check(W.sameLight(), "puis la lumière du jeu, exactement")
end
do -- cycle jour et nuit coupé : SkyController n'a pas de boucle
	local W = playing(11, 10, { switches = { NightCycle = false } })
	check(near(W.L.Brightness, 1.76), "cycle jour et nuit coupé : le voile s'écrit quand même")
	advance(30)
	check(not W.playing() and W.sameLight(), "et se retire exactement")
end
do -- le film des plus gros objets relit l'air à son départ et le remet à sa fin (ShelfOpen/V29)
	local W = playing(11, 10)
	W.me:SetAttribute("RevealProtected", true)
	local density = W.atm.Density
	local moved = false
	for _ = 1, 150 do
		advance(0.1)
		moved = moved or W.atm.Density ~= density
	end
	check(not W.playing() and not moved and density > 0.34, "ouverture de colis pendant la pluie : le film garde la lumière de son départ")
	W.atm.Density = density -- le film la remet
	W.me:SetAttribute("RevealProtected", nil)
	advance(1.2)
	check(W.sameLight(), "puis la lumière est rendue à l'identique")
end

section("7. téléphone, qualité, réglages")
local LIGHTER = {
	["téléphone"] = function(W) W.input.PreferredInput = Enum.PreferredInput.Touch end,
	["appareil faible"] = function(W) W.says.lowEnd = true end,
	["PERFORMANCE MODE"] = function(W) W.me:SetAttribute("PerfMode", true) end,
}
do
	local W = playing(10, 1)
	check(W.count("Sand") == 18 and W.count("Puff") == 6 and W.count("Gust") == 10, "ordinateur : 18 grains, 6 bouffées, 10 traits")
end
for name, set in LIGHTER do
	local W = playing(10, 1, { before = set })
	check(W.count("Sand") == 9 and W.count("Puff") == 3 and W.count("Gust") == 5, `{name} : boule d'herbes allégée`)
	W = playing(11, 10, { before = set })
	check(W.count("Puddle") == 5 and W.count("Crown") == 6 and near(W.rates(), 486, 15), `{name} : pluie allégée ({W.count("Puddle")} flaques, {W.rates()})`)
end
do
	local W = world({ at = X[10] })
	advance(3)
	W.input.PreferredInput = Enum.PreferredInput.Touch
	W.till(W.playing, 10)
	check(W.count("Sand") == 9 and W.folders() == "DryGrass", "réglage changé avant le départ : refaite à ce réglage, une seule scène")
end
for level = 1, 4 do
	local W = world({ at = X[11] })
	QUALITY = level
	advance(200, 0.1)
	check(W.playing() == (level == 4) and (W.folders() == "Rain") == (level == 4), `qualité {level} : {if level == 4 then "la pluie vient" else "pas de pluie"}`)
end
do
	local W = world({ at = X[1] })
	QUALITY = 1
	check(W.till(W.playing, 11) ~= nil, "qualité 1 : les moments restent")
end

section("8. réapparition, streaming, modèles absents")
do
	local W = playing(1, 3)
	W.me.Character:Destroy()
	W.me.Character = nil
	advance(1)
	check(not W.playing() and W.links() == 0, "personnage parti : le moment finit")
	W.spawn(0)
	W.walk(0)
	advance(2)
	check(W.folders() == "" and #Workspace:GetChildren() == 5, `réapparu au lobby : plus aucune pièce ({#Workspace:GetChildren()} enfants du Workspace)`)
	W.walk(X[1])
	check(W.till(W.playing, 80) ~= nil and W.folders() == "Umbrella", "revenu dans la rue : un moment repart")
end
local BROKEN = {
	["dossier absent"] = function(W) W.fx:Destroy() end,
	["modèle absent"] = function(W) W.fx.FX_Umbrella:Destroy() end,
	["pièce absente"] = function(W) W.fx.FX_Umbrella.Shaft:Destroy() end,
	["pièce sans Offset"] = function(W) W.fx.FX_Umbrella.Red:SetAttribute("Offset", nil) end,
	["zone absente"] = function(W) W.map.Zone_1:Destroy() end,
	["un seul magasin arrivé"] = function(W) W.map.Zone_1.STORE_1:Destroy() end,
}
for name, set in BROKEN do
	local W = world({ at = X[1], before = set })
	advance(40, 0.1)
	check(not W.playing() and W.folders() == "" and W.links() == 0 and W.warnings() == 0 and ENDLESS == 0, `{name} : rien, sans erreur ni message`)
end
do
	local scans, home = 0, nil
	local list = Methods.GetDescendants
	local W = world({ at = X[1], before = function(W)
		home = W.map.Zone_1
		home.STORE_1:Destroy()
	end })
	Methods.GetDescendants = function(self)
		scans += if self == home then 1 else 0
		return list(self)
	end
	advance(30, 0.1)
	Methods.GetDescendants = list
	check(scans <= 7 and not W.playing(), `rue incomplète : cherchée toutes les 5 s, pas à chaque regard ({scans} fois en 30 s)`)
end
for name, set in { ["boîte de pluie absente"] = function(W) W.fx.FX_Rain.Back:Destroy() end, ["réglage de pluie absent"] = function(W) W.fx.FX_Rain.Near:SetAttribute("Alive", nil) end, ["repère absent"] = function(W) W.map.Zone_11:SetAttribute("Z11Origine", nil) end } do
	local W = world({ at = X[11], before = set })
	advance(200, 0.25)
	check(not W.playing() and W.folders() == "" and W.warnings() == 0 and ENDLESS == 0 and W.sameLight(), `{name} : rien, sans erreur ni message`)
end
do
	local store
	local W = world({ at = X[1], before = function(W)
		store = W.map.Zone_1.STORE_1
		store.Parent = nil
	end })
	advance(12)
	check(W.folders() == "", "rue pas encore chargée : rien")
	store.Parent = W.map.Zone_1
	check(W.till(W.playing, 7) ~= nil, "elle arrive : le moment part")
end
do
	local W = playing(11, 10)
	local move = Methods.BulkMoveTo
	Methods.BulkMoveTo = function()
		error("panne simulée")
	end
	advance(3)
	Methods.BulkMoveTo = move
	advance(60, 0.1)
	check(W.warnings() == 1 and not W.playing() and W.folders() == "" and W.links() == 0 and W.sameLight(), `une erreur : une ligne, tout est rangé, plus rien ensuite ({W.warnings()} ligne)`)
end

section("9. interrupteurs")
for name, opts in { ["les deux coupés"] = { switches = OFF }, ["PROD"] = { gameId = PROD }, ["Studio hors ligne"] = { gameId = 0 } } do
	opts.at = X[1]
	local W = world(opts)
	check(#queue == W.idleQueue and #HEARTBEAT.handlers == W.idleBeats and rawget(W.me, "_attrSignals").ZoneMomentTest == nil, `{name} : ni boucle, ni connexion, ni écoute`)
	advance(30, 0.1)
	check(W.folders() == "" and W.links() == 0 and W.command() == nil and W.folders() == "", `{name} : rien de créé, la commande ne fait rien`)
	W.walk(X[11])
	advance(200, 0.25)
	check(W.folders() == "" and W.sameLight(), `{name} : pas de pluie`)
end
do
	local W = world({ at = X[1], switches = { ZoneAmbience = false, ZoneAmbienceDev = false } })
	check(W.till(W.playing, 11) ~= nil, "ZoneCalmMoments seul : les moments")
	W.walk(X[11])
	advance(300, 0.25)
	check(not W.playing() and W.folders() == "", "ZoneCalmMoments seul : pas de pluie")
	W = world({ at = X[1], switches = { ZoneCalmMoments = false, ZoneCalmMomentsDev = false } })
	advance(30, 0.1)
	check(not W.playing() and W.folders() == "", "ZoneAmbience seul : pas de moment")
	W.walk(X[11])
	check(W.till(W.playing, 200) ~= nil, "ZoneAmbience seul : la pluie")
	W = world({ at = X[1], gameId = PROD, switches = { ZoneCalmMoments = true } })
	check(W.till(W.playing, 11) ~= nil, "ZoneCalmMoments = true : allumé en PROD aussi")
end

section("10. la commande « /moment »")
do
	local W = world({ at = X[3] })
	advance(2)
	check(W.command() == "Info: Zone 3 moment: Sleigh." and W.playing() and W.links() == 1, `tout de suite, sans les 8 s ({W.shown[1]})`)
	advance(1)
	check(W.command() == "Warning: Zone 3: no moment now, one is already playing." and W.links() == 1, `déjà en route ({W.shown[1]})`)
	W.till(function() return not W.playing() end, 12)
	check(W.command() == "Info: Zone 3 moment: Sleigh.", "de nouveau, sans attendre 60 s")
	W.says.chased = true
	advance(1)
	check(not W.playing(), "les conditions l'arrêtent comme un autre")
	check(W.command() == "Warning: Zone 3: no moment now, a guard is chasing.", `refus expliqué ({W.shown[1]})`)
	W.says.chased = false
	W.walk(X[11])
	advance(1.5)
	check(W.command() == "Info: Zone 11 moment: Rain." and W.folders() == "Rain", `la pluie avant ses 3 minutes ({W.shown[1]})`)
	W = world({ at = 0 })
	advance(1)
	check(W.command() == "Warning: Zone 0: no moment now, none is planned here.", `au lobby ({W.shown[1]})`)
	W = world({ at = X[2], before = function(W) W.fx.FX_Crab:Destroy() end })
	advance(1)
	check(W.command() == "Warning: Zone 2: no moment now, FX_Crab is not in the place.", `modèle pas encore posé ({W.shown[1]})`)
end
local function server(gameId, studio, switches)
	local W = world({ at = X[1], gameId = gameId, studio = studio, switches = switches })
	local services = ServerScriptService.Server.Services
	W.admins = { [W.me] = true }
	W.notified = {}
	caches.server[make("ModuleScript", { Name = "AdminService" }, services)] = { IsAdmin = function(player) return W.admins[player] == true end }
	caches.server[ReplicatedStorage.Shared.Net.Net] = { Server = { Notify = { Fire = function(_, player, text, kind) table.insert(W.notified, `{player.Name} {kind}: {text}`) end } } }
	W.chat = make("Folder", { Name = "TextChatService" }, nil)
	local get = games.server.GetService
	games.server.GetService = function(self, name)
		return if name == "TextChatService" then W.chat else get(self, name)
	end
	-- Interrupteurs du scénario : le module Features du client les a, le serveur lit les mêmes.
	caches.server[ReplicatedStorage.Shared.Config.Features] = caches.client[ReplicatedStorage.Shared.Config.Features]
	W.service = requireModule(services.ZoneMomentTriggerService, "server")
	W.service.Init()
	return W
end
for _, case in {
	{ "DEV en ligne", DEV, false, nil, true },
	{ "Studio sur la place du DEV", DEV, true, nil, true },
	{ "TEST", TEST, false, nil, false },
	{ "LAB", LAB, false, nil, false },
	{ "PROD", PROD, false, nil, false },
	{ "PROD, interrupteurs à true", PROD, false, { ZoneCalmMoments = true, ZoneAmbience = true }, false },
	{ "Studio ouvert sur la PROD", PROD, true, { ZoneCalmMoments = true }, false },
	{ "DEV, les deux coupés", DEV, false, OFF, false },
} do
	local W = server(case[2], case[3], case[4])
	local command = W.chat:FindFirstChild("ZoneMomentCommand")
	check((command ~= nil) == case[5], `{case[1]} : commande {if case[5] then "créée" else "absente"}`)
	check(W.service.Handle(W.me) == case[5] and (W.me:GetAttribute("ZoneMomentTest") ~= nil) == case[5], `{case[1]} : {if case[5] then "acceptée" else "refusée"}`)
end
do
	local W = server(DEV, false)
	local command = W.chat.ZoneMomentCommand
	check(command.PrimaryAlias == "/moment", "elle se tape /moment")
	advance(1)
	command.Triggered:Fire({ UserId = 5011925897 }, "/moment")
	check(W.playing() and W.shown[1] == "Info: Zone 1 moment: Umbrella." and #W.notified == 0, "tapée par Clément : son parapluie part")
	local other = make("Player", { Name = "Bob", UserId = 12 }, Players)
	W.admins[other] = true
	command.Triggered:Fire({ UserId = 12 }, "/moment")
	check(other:GetAttribute("ZoneMomentTest") == nil and W.notified[1] == "Bob Warning: Not allowed.", "admin par rang seulement, hors de la liste : refusé en ligne")
	W.admins[W.me] = nil
	check(W.service.Handle(W.me) == false, "plus admin : refusé")
end

section("11. un tour de toutes les zones")
do
	local W = world({ at = 0, dragon = true })
	local children, beats = #Workspace:GetChildren(), #HEARTBEAT.handlers
	for _ = 1, 2 do
		for index = 1, 12 do
			W.walk(X[index])
			advance(35, 0.1)
		end
	end
	W.walk(0)
	advance(15, 0.1)
	check(#Workspace:GetChildren() == children and W.links() == 0 and #HEARTBEAT.handlers == beats and W.sameLight() and W.warnings() == 0, "deux tours de la rue : aucun objet, aucune connexion, lumière intacte")
	check(#REMOTE_LOG == 0 and #SERVER_CALLS == 0, "aucun remote")
end
if VERBOSE then dumpLog("") end
summary(LABEL)
