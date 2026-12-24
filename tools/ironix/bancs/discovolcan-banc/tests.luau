-- Banc discovolcan : voir run.sh. Attentes en littéraux, calculées à part d'après les scripts de Clément (evt_disco_lab et
-- evt_volcan_lab du 24/12) : 6,4 degrés par seconde, ouverture 44 degrés en 1 s, arc traj, roche de 4,5 à 1, soir à 0,45.
for zone, x in { [2] = 200, [3] = 330, [6] = 600 } do
	buildStore(`STORE_Z{zone}_Nord`, zone, x, 1)
	buildStore(`STORE_Z{zone}_Sud`, zone, x, -1)
end
for _, store in STORES do
	local bounds = store:FindFirstChild("Bounds")
	bounds.Size = Vector3.new(67.5, bounds.Size.Y, bounds.Size.Z)
end
local trap = make("Part", { Name = "SafeZoneZ2", Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1, Size = Vector3.new(40, 30, 60), CFrame = CFrame.new(221, 10, 0) }, MAP)
addTag(trap, "SafeZone")
-- Faux modèles de Clément, aux noms et attributs de sa note.
local PLACE = CFrame.new(-1000, 0, 0) * CFrame.Angles(0, math.rad(-90), 0)
if MODE ~= "absent" then
	local assets = ReplicatedStorage:FindFirstChild("Assets") or folder(ReplicatedStorage, "Assets")
	local fx = assets:FindFirstChild("FX") or folder(assets, "FX")
	local ev = folder(fx, "Evenements")
	local ball = make("Model", { Name = "ENV_Event_DiscoBall" }, ev)
	for name, at in { Coque_D = Vector3.new(-18.723, 37.5, 0), Coque_G = Vector3.new(18.723, 37.5, 0), Calotte = Vector3.new(0, 86.309, 0), Ballons = Vector3.new(0, 128.628, 0), Herse = Vector3.new(0, 101.731, 0) } do
		make("Part", { Name = name, Anchored = true, Size = Vector3.new(4, 4, 4), CFrame = CFrame.new(at) }, ball)
	end
	make("Part", { Name = "Ceinture", Anchored = true, Size = Vector3.new(1, 4, 4), CFrame = CFrame.new(-0.45, 37.5, 0) }, ball)
	make("Part", { Name = "Ceinture", Anchored = true, Size = Vector3.new(1, 4, 4), CFrame = CFrame.new(0.45, 37.5, 0) }, ball)
	make("Sky", { Name = "SKY_Event_Disco" }, ev)
	make("Sky", { Name = "SKY_Event_Volcano" }, ev)
	local pieces, looks = folder(ev, "Pieces"), folder(ev, "Matieres")
	for i = 0, 2 do
		make("Part", { Name = "goutte" .. i, Anchored = true, Size = Vector3.new(1, 1, 1) }, pieces)
	end
	make("SurfaceAppearance", { Name = "magma_vif" }, looks)
	make("SurfaceAppearance", { Name = "magma_moyen" }, looks)
	for _, name in { "nappe_pres", "nappe_loin", "eclat", "rayon", "coulee", "jet_corps", "jet_langues", "traine" } do
		ev:SetAttribute("Tex_" .. name, "rbxassetid://1")
	end
	ball:SetAttribute("Charniere_D", Vector3.new(-9, 73.4, 0))
	ball:SetAttribute("Charniere_G", Vector3.new(9, 73.4, 0))
	ball:SetAttribute("Ouverture", 44)
	local volcano = make("Model", { Name = "ENV_Event_Volcano" }, ev)
	volcano.PrimaryPart = make("Part", { Name = "Volcan_Roche", Anchored = true, CanCollide = true, Size = Vector3.new(20, 20, 20), CFrame = CFrame.new(0, 10, 0) }, volcano)
	make("SurfaceAppearance", { Name = "SurfaceAppearance" }, volcano.PrimaryPart)
	local chimney = make("Part", { Name = "Fumee_Panache", Anchored = true, Transparency = 1, Size = Vector3.new(4, 4, 4), CFrame = CFrame.new(0, 30, 0) }, volcano)
	make("ParticleEmitter", { Name = "FX_FumeeVolcan_Panache", Rate = 4.6, Enabled = false }, chimney)
	volcano:SetAttribute("Place", PLACE)
	local meteor = make("Model", { Name = "ENV_Event_Meteor" }, ev)
	meteor.PrimaryPart = make("Part", { Name = "Coeur", Anchored = true, Size = Vector3.new(4, 3, 3), CFrame = CFrame.new(0, 3, 0) }, meteor)
	local shard = make("Part", { Name = "Eclat_01", Anchored = true, Size = Vector3.new(4, 4, 3), CFrame = CFrame.new(-1.2, 3.7, 2.6) }, meteor)
	shard:SetAttribute("fendu", CFrame.new(1, 2, 3))
	shard:SetAttribute("pret", CFrame.new(2, 3, 4))
	shard:SetAttribute("eclats", CFrame.new(10, 1, 4))
end
moduleScript(SERVICES, "AdminAbuseService", "stub/AdminAbuseService")
moduleScript(SERVICES, "TelemetryService", "stub/TelemetryService")
moduleScript(SERVICES, "ItemRainService", "server/Services/ItemRainService.luau")
moduleScript(SERVICES, "EventActionsService", "server/Services/EventActionsService.luau")
startAll(true)
local Actions = serverModule("EventActionsService")
local Decor = sharedModule("EventDecor")
local Carry = serverModule("CarryService")
Workspace:SetAttribute("NightFallsAt", Workspace:GetServerTimeNow() + 1e6)

local function join(name, zone, x, z)
	local p = player(name, Vector3.new(x, 3, z or 0))
	PROFILES[p].BestHeistZone = zone
	return p
end
-- Zone des droits : Ana 1, Bob 3, Cid 6, Dan 1. Rue où ils se tiennent : Ana 2, Bob 3, Cid 6, Dan 6.
local A, B, C, D = join("Ana", 0, 190), join("Bob", 3, 330), join("Cid", 6, 600), join("Dan", 1, 610, 6)
flush()
local function launch(theme)
	local at = Workspace:GetServerTimeNow()
	THEME = { Theme = theme, StartsAt = at }
	Workspace:SetAttribute("AdminAbuseTheme", theme)
	Workspace:SetAttribute("AdminAbuseThemeEndsAt", at + 360)
	return at
end
local function stop()
	THEME = nil
	Workspace:SetAttribute("AdminAbuseTheme", nil)
	Workspace:SetAttribute("AdminAbuseThemeEndsAt", nil)
	advance(1)
end
local function till(t)
	local left = t - Workspace:GetServerTimeNow()
	if left > 0 then
		advance(left)
	end
end
local function shelves()
	local list = {}
	for _, m in CollectionService:GetTagged("EventShelf") do
		if m.Parent ~= nil and not isDestroyed(m) and string.find(m:GetAttribute("StoreId"), "Truck_EventAction_", 1, true) == 1 then
			table.insert(list, m)
		end
	end
	return list
end
local function crateZone(shelf)
	local box = boxAt(shelf, 1)
	return if box then box:GetAttribute("BoxZone") or 1 else nil
end
local function named(name)
	local list = {}
	for _, m in Workspace:GetChildren() do
		if m.Name == name then
			table.insert(list, m)
		end
	end
	return list
end
local function scene()
	return ReplicatedStorage:FindFirstChild("EventScene")
end
local function rocks()
	local list = {}
	for _, c in (if scene() then scene():GetChildren() else {}) do
		if c.Name == "Rock" then
			table.insert(list, c)
		end
	end
	return list
end
local function near(a, b, eps)
	return math.abs(a - b) <= (eps or 1e-3)
end
local function near3(v, x, y, z, eps)
	return near(v.X, x, eps) and near(v.Y, y, eps) and near(v.Z, z, eps)
end

if MODE ~= "on" then
	section(if MODE == "off" then "Coupé, modèles là : comme avant" else "Modèles absents, interrupteurs allumés : comme aujourd'hui")
	local at = launch("Disco")
	till(at + 14)
	check(scene() == nil, "aucune scène publiée")
	check(#named("EventDiscoBall") == 1, `la boule d'avant est dans le Workspace ({#named("EventDiscoBall")})`)
	check(#named("EventDiscoBall") == 1 and named("EventDiscoBall")[1]:FindFirstChild("Coque_D") == nil and named("EventDiscoBall")[1]:FindFirstChild("Root") ~= nil, "c'est la boule provisoire du code : le modèle rangé dans Assets/FX/Evenements n'est pas pris par l'ancien code")
	check(Actions.GetState().Decor == nil, "GetState : pas de décor")
	local zone = Actions.GetState().Zone
	check(#notifies(`crates in Zone {zone}`) > 0, "message d'avant, avec la zone tirée")
	till(at + 17)
	local list, off = shelves(), 0
	local middle = Decor.StreetMiddles()[zone]
	for _, shelf in list do
		off += if math.abs(shelf:GetPivot().Position.X - middle.X) > 40 then 1 else 0
	end
	check(#list == 4 and off == 0, `4 caisses, toutes dans la rue tirée ({#list}, {off} ailleurs)`)
	stop()
	at = launch("MeteorShower")
	till(at + 10.7)
	check(scene() == nil and #named("EventVolcano") == 0, "METEOR SHOWER : ni scène, ni volcan")
	check(#named("EventMeteor") == 2, `les météores tombent tout de suite, comme avant ({#named("EventMeteor")})`)
	check(named("EventMeteor")[1]:FindFirstChild("Eclat_01") == nil, "le météore provisoire du code, pas le modèle du décor")
	stop()
	section("Client : démarrage et événements entiers sans décor")
	local cl = decorClient(A)
	local base = cl.look()
	at = launch("Disco")
	for _ = 1, 150 do
		cl.beat(0.1)
	end
	local state = cl.Decor.GetState()
	check(state.Errors == 0 and state.Kind == nil and not state.Loop and cl.live() == cl.idle, `démarrage sans erreur, aucune boucle ({state.Errors} erreur)`)
	check(#named("EventDecorDisco") + #named("EventDecorVolcano") == 0 and cl.sameLook(base) and cl.RealSky.Parent == cl.Lighting and #cl.Lighting:GetChildren() == 1, "rien de créé, lumière et ciel du jeu")
	stop()
	summary("banc discovolcan " .. SCENARIO)
	return
end

section("1. Mouvement : les valeurs de ses scripts, sur plusieurs instants")
check(near(Decor.Disco.Theta(6), 0.6702064) and near(Decor.Disco.Theta(100), 11.1701072, 1e-5), "1a la fête tourne de 6,4 degrés par seconde (6 s et 100 s)")
do
	local turned = Decor.Disco.Turn(CFrame.new(-18.723, 99.5, 0), Decor.Disco.Theta(6), Vector3.new(330, 0, 0))
	check(near3(turned.Position, 330 - 14.6730926, 99.5, -11.6297499), `1b une coque après 6 s, autour de l'axe de la boule ({turned.Position})`)
	local open = {}
	for _, s in { 0.25, 0.5, 1, 2.9, 3.25, 3.5, 4, 5 } do
		table.insert(open, math.deg(Decor.Disco.Opening(s, 2)))
	end
	local want = { 6.875, 22, 44, 44, 37.125, 22, 0, 0 }
	local bad = 0
	for i, v in want do
		bad += if near(open[i], v, 1e-3) then 0 else 1
	end
	check(bad == 0 and Decor.Disco.Opening(-1, 2) == 0, `1c la boule s'ouvre de 44 degrés en 1 s, tient 2 s, se referme en 1 s ({bad} écarts)`)
	local d = Decor.Disco.Hinged(CFrame.new(-18.723, 37.5, 0), Vector3.new(-9, 73.4, 0), true, math.rad(44))
	local g = Decor.Disco.Hinged(CFrame.new(18.723, 37.5, 0), Vector3.new(9, 73.4, 0), false, math.rad(44))
	check(near3(d.Position, -40.9323764, 54.3298645, 0) and near3(g.Position, 40.9323764, 54.3298645, 0), `1d coques ouvertes autour de leurs charnières ({d.Position})`)
	local list, phone = Decor.Disco.Shards(false, 99.5), Decor.Disco.Shards(true, 99.5)
	local linked, white = 0, 0
	for _, s in list do
		linked += if s.linked then 1 else 0
		white += if s.white then 1 else 0
	end
	check(#list == 100 and #phone == 60 and linked == 50 and white == 14, `1e 100 éclats (téléphone 60), un sur deux relié, 14 blancs ({#list}, {#phone}, {linked}, {white})`)
	check(near(list[1].r, 92) and near(list[2].r, 58 + 245 * 0.7549 ^ 0.8, 1e-6) and list[1].color == 1 and list[4].color == 5, "1f rayon et couleur des premiers éclats")
	local again = Decor.Disco.Shards(false, 99.5)
	check(again[37].az == list[37].az and again[99].trav == list[99].trav, "1g deux clients : les mêmes éclats")
end
do
	local from = Decor.Volcano.Crater(PLACE)
	check(near3(from, -1000, 570, 0), `1h cratère à 570 studs au-dessus du pied ({from})`)
	local cases = { { Vector3.new(110, 0, 18), 0.34, -110, -622.6, 558.575, -92.616 }, { Vector3.new(640, 0, 22), 0.44, -260, -278.4, 651.842, -246.576 }, { Vector3.new(500, 0, -4), 0.965, 30, 447.5, 60.653, 0.193 }, { Vector3.new(1100, 0, 12), 0.6, -190, 260, 668.068, -175.2 } }
	local bad = 0
	for _, c in cases do
		bad += if near3(Decor.Volcano.Traj(from, c[1], c[2], c[3]), c[4], c[5], c[6], 2e-3) then 0 else 1
	end
	check(bad == 0, `1i arc d'une roche, quatre roches de son film ({bad} écarts)`)
	check(near(Decor.Volcano.RockScale(0.34), 3.31) and near(Decor.Volcano.RockScale(0.965), 1.1225) and Decor.Volcano.RockScale(1) == 1, "1j grosse près du volcan, à sa taille à l'arrivée")
	check(near(Decor.Volcano.Glow(1), 0.5499259) and Decor.Volcano.Glow(0.2) == 0 and Decor.Volcano.Glow(1.7) == 1, "1k le cratère rougit de 0,2 à 1,7 s")
	check(Decor.Volcano.Front(1.4) == 390 and near(Decor.Volcano.Front(3.5), 195) and Decor.Volcano.Front(5.6) == 0, "1l les coulées descendent de 1,4 à 5,6 s")
	local sheet = { an = 1, r0 = 20, vl = 30, la = 60, h = 1, part = 0.8 }
	local v0, T = Decor.Volcano.SheetAt(sheet, 3, 6)
	local p, v = Decor.Volcano.SheetPoint(sheet, v0, 0.5 * T)
	check(near(v0, 320.672498, 1e-4) and near(T, 4.5810357, 1e-5), `1m colonne : vitesse et durée d'une nappe à 6 s ({v0}, {T})`)
	check(near3(p, 47.9332083, 940.7036471, 74.6515488, 1e-3) and near(v.Y, 64.1344996, 1e-3), `1n parabole du magma ({p})`)
	local _, early = Decor.Volcano.SheetAt(sheet, 3, 1.2)
	check(early < 0, "1o rien avant 1,4 s : la colonne ne monte pas encore")
	local a, b = Decor.Volcano.Drop(40, 5), Decor.Volcano.Drop(40, 5)
	check(a ~= nil and b ~= nil and a.pose == b.pose and Decor.Volcano.Drop(40, 1) == nil, "1p deux clients : la même goutte, au même instant")
	check(#Decor.Volcano.Sheets(43) == 43 and #Decor.Volcano.Sheets(20) == 20 and Decor.Volcano.Sheets(43)[7].an == Decor.Volcano.Sheets(43)[7].an, "1q 43 nappes, 20 sur téléphone")
	check(Decor.Volcano.RockState(60, 60, false, 0.66, 0.33) == nil and Decor.Volcano.RockState(39, 60, false, 0.66, 0.33) == "fendu" and Decor.Volcano.RockState(19, 60, false, 0.66, 0.33) == "pret" and Decor.Volcano.RockState(0, 60, true, 0.66, 0.33) == "eclats", "1r le météore se fend à 2/3, est prêt à 1/3, s'ouvre cassé")
end

section("2. Lumière : un seul maître, jamais deux fois la nuit, tout remis")
do
	local clock = 0
	local Lighting = { ClockTime = 14, Brightness = 3, Ambient = Color3.fromRGB(100, 100, 100), OutdoorAmbient = Color3.fromRGB(100, 100, 100), ExposureCompensation = 0.1, EnvironmentDiffuseScale = 1 }
	local beats = {}
	SOURCES["stub/Game"] = "return game"
	local GAME_CLIENT = requireModule(moduleScript(SHARED, "BancGame", "stub/Game") or SHARED:FindFirstChild("BancGame"), "client")
	local fake = {}
	function fake:GetService(name)
		if name == "Lighting" then
			return Lighting
		elseif name == "RunService" then
			return { Heartbeat = { Connect = function(_, fn) table.insert(beats, fn) end } }
		end
		return GAME_CLIENT:GetService(name)
	end
	local function load(key)
		local fn = assert(loadstring(SOURCES[key], key))
		local env = setmetatable({ game = fake, script = { Parent = { FindFirstChild = function() return nil end } }, os = { clock = function() return clock end }, require = function(m) return requireModule(m, "client") end }, { __index = getfenv(1) })
		setfenv(fn, env)
		return fn()
	end
	local function beat(seconds)
		for _ = 1, seconds * 10 do
			clock += 0.1
			for _, fn in beats do
				fn(0.1)
			end
		end
	end
	local function rgb(c)
		return math.round(c.R * 2550) / 10, math.round(c.G * 2550) / 10, math.round(c.B * 2550) / 10
	end
	local function isBase()
		return Lighting.Brightness == 3 and Lighting.Ambient == Color3.fromRGB(100, 100, 100) and Lighting.OutdoorAmbient == Color3.fromRGB(100, 100, 100) and Lighting.ExposureCompensation == 0.1 and Lighting.EnvironmentDiffuseScale == 1
	end
	-- cycle de nuit pas démarré (Start jamais appelé) : la soirée s'écrit tout de suite
	local Sky = load("client/Controllers/SkyController.luau")
	Sky.SetEvening(1)
	local r, g, b = rgb(Lighting.Ambient)
	check(near(Lighting.Brightness, 1.35) and near(r, 80.5, 0.11) and near(g, 68.5, 0.11) and near(b, 121, 0.11), `2a de jour, le soir : Brightness × 0,45, ambiance aux trois quarts vers le violet ({Lighting.Brightness} ; {r}, {g}, {b})`)
	check(near(Lighting.ExposureCompensation, -0.15) and near(Lighting.EnvironmentDiffuseScale, 0.6) and Lighting.OutdoorAmbient == Lighting.Ambient, "2b exposition -0,25, lumière diffuse × 0,6")
	Sky.SetEvening(0.5)
	check(near(Lighting.Brightness, 2.175) and near(Lighting.ExposureCompensation, -0.025) and near(Lighting.EnvironmentDiffuseScale, 0.8), "2c fondu : à mi-force, à mi-chemin")
	Sky.SetEvening(0)
	check(isBase(), "2d fin ou STOP : tout remis à l'identique, cycle de nuit coupé")
	-- cycle de nuit en marche
	local Sky2 = load("client/Controllers/SkyController.luau")
	Workspace:SetAttribute("NightPhase", "Day")
	Sky2.Start()
	check(#beats > 0, "2e le cycle de nuit tourne")
	Sky2.SetEvening(1)
	beat(1)
	check(near(Lighting.Brightness, 1.35) and near(Lighting.ExposureCompensation, -0.15), "2f de jour, cycle en marche : la soirée est écrite par SkyController")
	Workspace:SetAttribute("NightPhase", "Night")
	beat(60)
	local nightB, nightA = Lighting.Brightness, Lighting.Ambient
	local Night = sharedModule("Config/Night")
	check(nightB == Night.Sky.NightBrightness and nightA == Night.Sky.NightAmbient and Lighting.ExposureCompensation == 0.1 and Lighting.EnvironmentDiffuseScale == 1, `2g la nuit, soirée demandée : la nuit seule, jamais assombrie deux fois (Brightness {nightB})`)
	Sky2.SetEvening(0)
	beat(1)
	check(Lighting.Brightness == nightB and Lighting.ExposureCompensation == 0.1, "2h STOP la nuit : rien ne bouge")
	Sky2.SetEvening(1)
	Workspace:SetAttribute("NightPhase", "Day")
	beat(60)
	check(near(Lighting.Brightness, 1.35) and near(Lighting.ExposureCompensation, -0.15), "2i à l'aube, la soirée revient")
	Sky2.SetEvening(0)
	beat(1)
	check(isBase(), "2j fin de jour : tout remis à l'identique")
	-- la teinte qui défile est coupée, la lumière du thème est celle de son script
	local Theme = load("client/Controllers/EventThemeController.luau")
	local fx = make("Model", { Name = "FX_Event_Disco" }, nil)
	for name, value in { Color1 = Color3.new(1, 0.69, 0.86), Color2 = Color3.new(1, 0.7, 0.94), Color3 = Color3.new(0.92, 0.73, 1), CycleTime = 15, CcSaturationDelta = -0.45, Strength = 0.8, MusicName = "MUS_Event_Disco", AtmGlare = 0 } do
		fx:SetAttribute(name, value)
	end
	local before, after = Theme.ThemeAttrs("Disco", fx, false), Theme.ThemeAttrs("Disco", fx, true)
	check(before.Color1 == nil and before.Color2 == nil and before.Color3 == nil, "2k sans décor aussi, la teinte qui défile (Color1 à Color3) est coupée")
	check(before.CcSaturationDelta == -0.45 and before.Strength == 0.8 and before.CycleTime == 15 and before.AtmGlare == 0, "2k' sans décor : le reste des attributs du modèle FX, comme avant")
	check(after.Color1 == nil and after.Color2 == nil and after.Color3 == nil, "2l avec le décor : la teinte qui défile (Color1 à Color3) est coupée")
	check(after.AtmColor == Color3.fromRGB(134, 84, 176) and after.CcSaturationDelta == 0.06 and after.CcContrastDelta == 0.08 and after.AtmDensity == 0.24 and after.Strength == 1 and after.MusicName == "MUS_Event_Disco", "2m lumière du soir de son script, musique gardée")
	local volcano = Theme.ThemeAttrs("MeteorShower", fx, true)
	check(volcano.AtmColor == Color3.fromRGB(236, 150, 122) and volcano.AtmHaze == 0.8 and volcano.CcContrastDelta == 0.02, "2n lumière du volcan de son script")
end

section("3. DISCO : la boule de chaque rue, la caisse de chacun dans sa rue")
local at = launch("Disco")
till(at + 10.7)
local folder = scene()
check(folder ~= nil and folder:GetAttribute("Kind") == "Disco" and folder:GetAttribute("At") == at and type(folder:GetAttribute("Seed")) == "number", "3a scène publiée : DISCO, heure de début, graine")
check(folder ~= nil and near(folder:GetAttribute("Ball_2").X, 200, 0.5) and near(folder:GetAttribute("Ball_3").X, 330, 0.5) and near(folder:GetAttribute("Ball_6").X, 600, 0.5) and folder:GetAttribute("Ball_4") == nil, "3b milieu de la rue des zones 2, 3 et 6")
check(#named("EventDiscoBall") == 0, "3c plus de boule du serveur : chaque client dessine la sienne")
local openAt = folder and folder:GetAttribute("OpenAt")
check(type(openAt) == "number" and openAt - at >= 12 and openAt - at <= 12.6, `3d la boule s'ouvre 2 s après le début de la vague, 1 s avant les caisses ({openAt and openAt - at})`)
check(#shelves() == 0, "3e pas encore de caisse")
check(Actions.GetState().Decor == "Disco" and #notifies("above your street") > 0, "3f message du décor")
till(at + 17)
do
	local list = shelves()
	local by = { [1] = {}, [3] = {}, [6] = {} }
	for _, shelf in list do
		table.insert(by[crateZone(shelf)] or {}, shelf:GetPivot().Position.X)
	end
	table.sort(by[1])
	check(#list == 4 and #by[1] == 2 and #by[3] == 1 and #by[6] == 1, `3g une caisse par joueur, de sa zone ({#list})`)
	check(#by[3] == 1 and math.abs(by[3][1] - 330) <= 34, `3h la caisse de Bob (zone 3) dans la rue 3 où il est ({by[3][1]})`)
	check(#by[6] == 1 and math.abs(by[6][1] - 600) <= 34, `3i la caisse de Cid (zone 6) dans la rue 6 ({by[6][1]})`)
	check(#by[1] == 2 and math.abs(by[1][1] - 200) <= 34 and by[1][1] < 201 and math.abs(by[1][2] - 600) <= 34, `3j caisses de zone 1 : celle d'Ana dans la rue 2 (hors zone safe), celle de Dan dans la rue 6 ({by[1][1]}, {by[1][2]})`)
	local bob
	for _, shelf in list do
		if crateZone(shelf) == 3 then
			bob = shelf
		end
	end
	standAt(A, bob, 1)
	check(not isOpening(openBox(A, bob, 1)), "3k droits inchangés : Ana (zone 1) n'ouvre pas la caisse de zone 3")
	standAt(B, bob, 1)
	check(isOpening(openBox(B, bob, 1)), "3l Bob ouvre la sienne")
end
stop()
check(scene() == nil and #shelves() <= 1, `3m STOP : scène retirée, caisses fermées retirées (reste au plus celle que Bob ouvre : {#shelves()})`)
if Carry.IsCarrying(B) then
	Carry.Consume(B)
end
advance(20)

section("4. METEOR SHOWER : le volcan, les roches du cratère aux rues occupées")
moveTo(A, Vector3.new(190, 3, 0))
moveTo(B, Vector3.new(330, 3, 0))
flush()
at = launch("MeteorShower")
till(at + 10.7)
folder = scene()
local volcano = named("EventVolcano")[1]
check(folder ~= nil and folder:GetAttribute("Kind") == "Volcano" and volcano ~= nil, "4a scène publiée et volcan posé")
check(volcano ~= nil and near3(volcano:GetPivot().Position, -1000, 0, 0, 0.01) and tostring(volcano.ModelStreamingMode) == "Enum.ModelStreamingMode.Persistent", "4b derrière le lobby, à sa Place, Persistent")
do
	local solid = 0
	for _, d in (if volcano then volcano:GetDescendants() else {}) do
		if d:IsA("BasePart") and (d.CanCollide or d.CanQuery or d.CanTouch or not d.Anchored) then
			solid += 1
		end
	end
	check(solid == 0, "4c sans collision ni toucher")
end
local list = rocks()
check(#list == 2 and #named("EventMeteor") == 0, `4d deux roches en vol pour 4 joueurs, pas encore posées ({#list}, {#named("EventMeteor")})`)
do
	local bad, streets = {}, {}
	for _, rock in list do
		local to, flight, side = rock:GetAttribute("To"), rock:GetAttribute("Flight"), rock:GetAttribute("Side")
		local street = if math.abs(to.X - 200) < 40 then 2 elseif math.abs(to.X - 330) < 40 then 3 elseif math.abs(to.X - 600) < 40 then 6 else 0
		streets[street] = true
		if street == 0 or math.abs(to.Z) > 17 then table.insert(bad, `hors rue {to}`) end
		if to.X >= 201 and to.X <= 241 then table.insert(bad, `zone safe {to}`) end
		for _, p in { A, B, C, D } do
			local at2 = rootOf(p).Position
			if Vector3.new(at2.X - to.X, 0, at2.Z - to.Z).Magnitude < 12 then table.insert(bad, `sur un joueur {to}`) end
		end
		local want = if street == 2 then 3.32 elseif street == 3 then 3.64 else 4.31
		if math.abs(flight - want) > 0.12 then table.insert(bad, `vol {flight} en rue {street}`) end
		if math.abs(side) < 60 or math.abs(side) > 160 or (to.Z > 0) ~= (side < 0) then table.insert(bad, `écart {side} pour z {to.Z}`) end
	end
	check(#bad == 0, `4e chutes dans la rue, hors zone safe, loin des joueurs, 3 à 5 s de vol, écart du côté opposé ({#bad} : {bad[1]})`)
	check(streets[2] and streets[3] and not streets[0], "4f dans les rues occupées (2 et 3 d'abord)")
end
till(at + 16)
local landed = named("EventMeteor")
check(#landed == 2 and hasTag(landed[1], "HitTarget") and hasTag(landed[2], "HitTarget"), `4g posés après leur vol, et seulement là frappables ({#landed})`)
check(#list == 2 and list[1]:GetAttribute("Landed") == true, "4h la roche en vol est dite posée")
do
	local M = landed[1]
	local pos = M:GetPivot().Position
	for _, p in { A, B } do
		moveTo(p, Vector3.new(pos.X, 3, pos.Z + 7), Vector3.new(0, 0, -1))
		equipCasse(p)
	end
	for _ = 1, 4 do
		fireAs(B, "HitWindow", M:GetAttribute("WindowId"))
		advance(0.25)
	end
	for _ = 1, 56 do
		fireAs(A, "HitWindow", M:GetAttribute("WindowId"))
		advance(0.25)
	end
	check(M:GetAttribute("MeteorHits") == 0 and M:GetAttribute("MeteorOpen") == true and M.Parent == Workspace and not hasTag(M, "HitTarget"), `4i cassé (60 coups) : il reste ouvert, sans cible ({M:GetAttribute("MeteorHits")})`)
	check(#shelves() == 1, `4j droits inchangés : une caisse pour Ana (56 coups), rien pour Bob (4 coups) ({#shelves()})`)
	advance(41)
	check(isDestroyed(M) or M.Parent == nil, "4k la roche ouverte part avec ses caisses")
end
stop()
check(scene() == nil and #named("EventVolcano") == 0 and #named("EventMeteor") == 0, "4l STOP : scène, volcan et météores retirés")

section("5. Jamais sur un joueur")
do
	-- tout le monde dans la rue 6, serrés : aucun point de cette rue n'est à 12 studs de tous
	local n = 0
	for x = 570, 632, 10 do
		for _, z in { -12, 0, 12 } do
			n += 1
			join("Foule" .. n, 1, x, z)
		end
	end
	for _, p in { A, B, C, D } do
		moveTo(p, Vector3.new(600, 3, 4))
	end
	flush()
	at = launch("MeteorShower")
	till(at + 10.7)
	local bad = 0
	for _, rock in rocks() do
		local to = rock:GetAttribute("To")
		for _, p in Players:GetPlayers() do
			local here = rootOf(p).Position
			if Vector3.new(here.X - to.X, 0, here.Z - to.Z).Magnitude < 12 then
				bad += 1
			end
		end
	end
	check(bad == 0, `5a rue pleine de joueurs : aucune roche à moins de 12 studs de l'un d'eux ({#rocks()} roches, {bad} trop près)`)
	stop()
end
section("6. Client : les vrais modules, du démarrage à la fin (PC, téléphone, VISUAL EFFECTS OFF, jour, nuit, arrêt, réapparition)")
do
	for _, p in Players:GetPlayers() do
		if string.sub(p.Name, 1, 5) == "Foule" then
			leave(p)
		end
	end
	moveTo(A, Vector3.new(190, 3, 0))
	moveTo(B, Vector3.new(330, 3, 0))
	flush()
	local Settings = sharedModule("Config/Settings")
	local Night = sharedModule("Config/Night")
	local cl = decorClient(A)
	local L = cl.Lighting
	local base = cl.look()
	local function st()
		return cl.Decor.GetState()
	end
	local function decors()
		return #named("EventDecorDisco") + #named("EventDecorVolcano")
	end
	local function count(root, class, name)
		local n = 0
		for _, d in (if root then root:GetDescendants() else {}) do
			if d.ClassName == class and (name == nil or d.Name == name) and (class ~= "Beam" or name ~= "on" ) then
				n += 1
			end
		end
		return n
	end
	local function shown(root, name)
		local n = 0
		for _, d in (if root then root:GetDescendants() else {}) do
			if d.ClassName == "Beam" and d.Name == name and d.Enabled ~= false then
				n += 1
			end
		end
		return n
	end
	local function beatTill(t)
		while Workspace:GetServerTimeNow() < t do
			cl.beat(0.1)
		end
	end
	local function clean(label)
		check(decors() == 0 and not st().Loop and cl.live() == cl.idle and st().Kind == nil, `{label} : aucun objet, aucune boucle ni connexion qui reste ({decors()} dossiers, {cl.live() - cl.idle} connexions)`)
		check(cl.RealSky.Parent == L and #L:GetChildren() == 1 and cl.sameLook(base), `{label} : ciel de Clément remis, lumière rendue à l'identique (Brightness {L.Brightness}, exposition {L.ExposureCompensation})`)
	end
	cl.beat(2)
	check(decors() == 0 and not st().Loop and st().Errors == 0 and cl.sameLook(base), "6a au repos : rien de créé, aucune boucle")

	-- DISCO sur PC, de jour
	local at = launch("Disco")
	cl.beat(3)
	local F = named("EventDecorDisco")[1]
	local g = scene():GetAttribute("Ball_2")
	check(st().Kind == "Disco" and st().Zone == 2 and st().Effects and st().Loop and st().Sky and st().Errors == 0 and F ~= nil, `6b DISCO : la boule de la rue 2, où est le joueur ({st().Zone}, {st().Errors} erreur)`)
	check(L:FindFirstChild("SKY_Event_Disco") ~= nil and cl.RealSky.Parent == nil, "6c ciel du soir à la place de celui du jeu")
	check(near(L.Brightness, 1.35, 1e-6) and near(L.ExposureCompensation, -0.15, 1e-6) and near(L.EnvironmentDiffuseScale, 0.6, 1e-6), `6d soirée écrite par SkyController après son fondu (Brightness {L.Brightness})`)
	check(shown(F, "Eclat") == 100 and shown(F, "Rayon") == 50 and shown(F, "Nappe") == 2 and count(F, "SpotLight") == 4, `6e PC : 100 éclats, 50 rayons, 2 nappes, 4 lampes ({shown(F, "Eclat")}, {shown(F, "Rayon")}, {shown(F, "Nappe")}, {count(F, "SpotLight")})`)
	local openAt = scene():GetAttribute("OpenAt")
	check(openAt == nil, "6f pas encore de vague : la boule est fermée")
	beatTill(at + 11.5)
	openAt = scene():GetAttribute("OpenAt")
	beatTill(openAt + 1.5)
	do -- positions comparées aux formules de son script (PLACE tournée de 90 degrés, tout tourne de 6,4 degrés par seconde)
		local theta = math.rad(6.4) * (Workspace:GetServerTimeNow() - at)
		local ball = F:FindFirstChild("ENV_Event_DiscoBall")
		local top = ball:FindFirstChild("Calotte").Position
		check(near3(top, g.X, g.Y + 62 + 86.309, g.Z, 0.01), `6g la boule au milieu de la rue, 62 studs au-dessus du sol ({top})`)
		local shell = ball:FindFirstChild("Coque_D").Position
		check(near3(shell, g.X - 40.9323764 * math.sin(theta), g.Y + 62 + 54.3298645, g.Z + 40.9323764 * math.cos(theta), 0.01), `6h coque ouverte de 44 degrés et tournée avec la fête ({shell})`)
		local spot
		for _, d in F:GetDescendants() do
			if d.ClassName == "Beam" and d.Name == "Nappe" and spot == nil then
				spot = d.Attachment0.WorldCFrame.Position
			end
		end
		check(spot ~= nil and near3(spot, g.X - 118 * math.cos(theta), g.Y + 0.18, g.Z - 118 * math.sin(theta), 0.01), `6i une tache au sol, à 0,18 stud, tourne autour de l'axe de la boule ({spot})`)
	end
	beatTill(openAt + 4.2)
	check(near(F:FindFirstChild("ENV_Event_DiscoBall"):FindFirstChild("Coque_D").Position.Y, g.Y + 62 + 37.5, 0.01), "6j refermée 4 s après")
	-- réapparition
	spawnCharacter(A, Vector3.new(190, 3, 0))
	cl.beat(1.5)
	check(st().Kind == "Disco" and st().Errors == 0 and decors() == 1 and near(L.Brightness, 1.35, 1e-6), "6k réapparition du joueur : la soirée continue, sans erreur")
	-- téléphone
	cl.input.PreferredInput = Enum.PreferredInput.Touch
	cl.beat(1.5)
	F = named("EventDecorDisco")[1]
	check(decors() == 1 and shown(F, "Eclat") == 60 and count(F, "SpotLight") == 1 and st().Errors == 0, `6l téléphone : 60 éclats, une seule lampe ({shown(F, "Eclat")}, {count(F, "SpotLight")})`)
	cl.input.PreferredInput = Enum.PreferredInput.KeyboardAndMouse
	-- VISUAL EFFECTS OFF
	A:SetAttribute(Settings.VfxAttribute, false)
	cl.beat(1.5)
	F = named("EventDecorDisco")[1]
	check(decors() == 1 and count(F, "Beam") == 0 and count(F, "SpotLight") == 0 and F:FindFirstChild("ENV_Event_DiscoBall") ~= nil and not st().Effects and st().Sky and st().Errors == 0, `6m VISUAL EFFECTS OFF : la boule et le ciel restent, ni tache ni lampe ({count(F, "Beam")} Beams)`)
	local before = F:FindFirstChild("ENV_Event_DiscoBall"):FindFirstChild("Coque_D").Position
	cl.beat(1)
	check((F:FindFirstChild("ENV_Event_DiscoBall"):FindFirstChild("Coque_D").Position - before).Magnitude > 0.5, "6n elle tourne toujours")
	A:SetAttribute(Settings.VfxAttribute, nil)
	-- de nuit
	Workspace:SetAttribute("NightPhase", "Night")
	cl.beat(Night.Sky.TransitionTime + 2)
	check(L.Brightness == Night.Sky.NightBrightness and L.ExposureCompensation == 0.1 and L.EnvironmentDiffuseScale == 1 and st().Kind == "Disco", `6o de nuit : la nuit seule, la soirée ne s'y ajoute pas (Brightness {L.Brightness})`)
	Workspace:SetAttribute("NightPhase", "Day")
	cl.beat(Night.Sky.TransitionTime + 2)
	check(near(L.Brightness, 1.35, 1e-6), "6p au matin la soirée revient")
	-- arrêt en plein milieu
	stop()
	cl.beat(4)
	check(st().Errors == 0, `6q arrêt en plein milieu sans erreur ({st().Errors})`)
	clean("6r DISCO arrêté")

	-- METEOR SHOWER sur PC
	at = launch("MeteorShower")
	beatTill(at + 3.05)
	local V = named("EventDecorVolcano")[1]
	local server = named("EventVolcano")[1]
	check(st().Kind == "Volcano" and V ~= nil and st().Errors == 0 and L:FindFirstChild("SKY_Event_Volcano") ~= nil, `6s METEOR SHOWER : éruption dessinée, ciel du volcan ({st().Errors} erreur)`)
	check(cl.sameLook(base), "6t pas de soirée pour le volcan : lumière du jeu")
	check(shown(V, "Coulee") == 4 and count(V, "Beam", "Coulee") == 12, `6u coulées révélées du haut vers le bas : 4 sur 12 à 3 s ({shown(V, "Coulee")})`)
	check(count(V, "Beam", "Jet") == 86 and shown(V, "Jet") > 0, `6v colonne : 43 nappes de deux Beams ({count(V, "Beam", "Jet")})`)
	local smoke = server:FindFirstChild("FX_FumeeVolcan_Panache", true)
	check(smoke.Enabled == true and smoke.Rate == 4.6, "6w fumées allumées dès le début, à leur débit")
	beatTill(at + 7)
	check(shown(V, "Coulee") == 12 and count(V, "Part", "Goutte") > 0 and count(V, "Part", "Goutte") <= 40, `6x à 7 s : toute la coulée, des gouttes, 40 au plus ({count(V, "Part", "Goutte")})`)
	beatTill(at + 12)
	do -- une roche en vol : sa traînée part du point de l'arc (fonction traj de son script)
		local list2 = rocks()
		local now = Workspace:GetServerTimeNow()
		local found, wanted = 0, 0
		for _, rock in list2 do
			local to, k, side = rock:GetAttribute("To"), (now - rock:GetAttribute("At")) / rock:GetAttribute("Flight"), rock:GetAttribute("Side")
			local from = Vector3.new(-1000, 570, 0)
			local arc = 4 * math.max(140, 0.275 * (to - from).Magnitude - 140) * k * (1 - k)
			local want = Vector3.new(from.X + (to.X - from.X) * k, from.Y + (to.Y - from.Y) * k + arc, from.Z + (to.Z - from.Z) * k + 4 * side * k * (1 - k))
			wanted += 1
			for _, d in V:GetDescendants() do
				if d.ClassName == "Beam" and d.Name == "TraineFeu" and (d.Attachment0.WorldCFrame.Position - want).Magnitude < 0.05 then
					found += 1
					break
				end
			end
		end
		check(wanted == 2 and found == 2 and #named("ENV_Event_Meteor") == 0 and count(V, "Model", "ENV_Event_Meteor") == 2, `6y deux roches en vol sur leur arc, grosses, sans leur coffre ({found} sur {wanted})`)
		check(count(V, "Part", "Coeur") == 0 and shown(V, "TraineFumee") > 0, "6z traînée de feu et de fumée")
	end
	beatTill(at + 16.5)
	local M = named("EventMeteor")[1]
	check(M ~= nil and count(V, "Model", "ENV_Event_Meteor") == 0 and count(V, "Part", "Ombre") == 0 and st().Errors == 0, "6A posées : les roches en vol et leurs ombres sont retirées")
	do
		local pos = M:GetPivot().Position
		moveTo(A, Vector3.new(pos.X, 3, pos.Z + 7), Vector3.new(0, 0, -1))
		equipCasse(A)
		for _ = 1, 21 do
			fireAs(A, "HitWindow", M:GetAttribute("WindowId"))
			cl.beat(0.3)
		end
		cl.beat(1)
		local piece = M:FindFirstChild("Eclat_01")
		check(M:GetAttribute("MeteorHits") == 39 and near3(piece.Position, pos.X + 1, pos.Y + 2, pos.Z + 3, 0.01), `6B 21 coups sur 60 : fendu, l'éclat va à sa place « fendu » ({piece.Position - pos})`)
		check(count(V, "Part", "CoeurMagma") == 1, "6C le cœur de magma luit dans la fente")
	end
	stop()
	cl.beat(3)
	check(st().Errors == 0 and #named("EventVolcano") == 0, "6D arrêt en plein milieu sans erreur")
	clean("6E METEOR SHOWER arrêté")
	-- téléphone et VISUAL EFFECTS OFF
	cl.input.PreferredInput = Enum.PreferredInput.Touch
	A:SetAttribute(Settings.VfxAttribute, false)
	at = launch("MeteorShower")
	beatTill(at + 4)
	V, server = named("EventDecorVolcano")[1], named("EventVolcano")[1]
	check(count(V, "Beam", "Jet") == 40 and server:FindFirstChild("FX_FumeeVolcan_Panache", true).Enabled == false and count(V, "SurfaceLight") == 0 and st().Errors == 0, `6F téléphone, VISUAL EFFECTS OFF : 20 nappes, pas de fumée, pas de lueur ({count(V, "Beam", "Jet")})`)
	stop()
	cl.beat(3)
	cl.input.PreferredInput = Enum.PreferredInput.KeyboardAndMouse
	A:SetAttribute(Settings.VfxAttribute, nil)
	clean("6G fini")

	section("7. Un modèle ou un attribut manquant : pas d'erreur, ce qui manque ne s'affiche pas")
	local ev = ReplicatedStorage.Assets.FX.Evenements
	for _, name in { "Pieces", "Matieres", "SKY_Event_Disco", "SKY_Event_Volcano" } do
		ev:FindFirstChild(name):Destroy()
	end
	for name in ev:GetAttributes() do
		ev:SetAttribute(name, nil)
	end
	ev.ENV_Event_DiscoBall:SetAttribute("Charniere_D", nil)
	ev.ENV_Event_Meteor.Eclat_01:SetAttribute("fendu", nil)
	ev.ENV_Event_Volcano:FindFirstChild("FX_FumeeVolcan_Panache", true):Destroy()
	moveTo(A, Vector3.new(190, 3, 0))
	at = launch("Disco")
	beatTill(at + 15)
	check(st().Kind == "Disco" and st().Errors == 0 and #named("EventDecorDisco") == 1 and not st().Sky and cl.RealSky.Parent == L, `7a DISCO sans ciel, sans images ni charnière : joué sans erreur, le ciel du jeu reste ({st().Errors})`)
	stop()
	cl.beat(4)
	clean("7b DISCO incomplet arrêté")
	at = launch("MeteorShower")
	beatTill(at + 16.5)
	V = named("EventDecorVolcano")[1]
	check(st().Kind == "Volcano" and st().Errors == 0 and V ~= nil and count(V, "Part", "Goutte") == 0 and count(V, "Part", "Ombre") == 0, `7c METEOR SHOWER sans Pieces ni Matieres : ni goutte ni ombre, aucune erreur ({st().Errors})`)
	M = named("EventMeteor")[1]
	do
		local pos = M:GetPivot().Position
		local rest = M:FindFirstChild("Eclat_01").Position
		moveTo(A, Vector3.new(pos.X, 3, pos.Z + 7), Vector3.new(0, 0, -1))
		equipCasse(A)
		for _ = 1, 21 do
			fireAs(A, "HitWindow", M:GetAttribute("WindowId"))
			cl.beat(0.3)
		end
		cl.beat(1)
		check(st().Errors == 0 and (M:FindFirstChild("Eclat_01").Position - rest).Magnitude < 0.01, "7d éclat sans attribut « fendu » : il ne bouge pas")
	end
	stop()
	cl.beat(3)
	clean("7e METEOR SHOWER incomplet arrêté")
	ev.ENV_Event_DiscoBall.Coque_G:Destroy()
	ev.ENV_Event_Volcano:SetAttribute("Place", nil)
	at = launch("Disco")
	beatTill(at + 14)
	check(scene() == nil and st().Kind == nil and decors() == 0 and st().Errors == 0 and #named("EventDiscoBall") == 1 and named("EventDiscoBall")[1]:FindFirstChild("Coque_D") == nil, "7f boule sans sa coque : pas de décor, la boule d'avant, aucune erreur")
	stop()
	at = launch("MeteorShower")
	beatTill(at + 12)
	check(scene() == nil and st().Kind == nil and decors() == 0 and #named("EventVolcano") == 0 and st().Errors == 0 and cl.sameLook(base), "7g volcan sans Place : pas de décor, aucune erreur")
	stop()
	cl.beat(2)
end
summary("banc discovolcan " .. SCENARIO)
