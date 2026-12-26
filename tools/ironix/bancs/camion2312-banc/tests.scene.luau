--!nocheck
-- Déroulé, refus, arrêts, protection, repère. Instants et textes : scene_camion.md, impact 2,205 s (map courte du DEV).
local function last() return Controller.GetState().Last end
local function done() return #serverCalls("TruckSceneDone") end
local function safe() return ALICE:GetAttribute("TruckSceneSafe") == true end

section("A. Annonce et attributs")
advance(1)
call(2)
check(currentTruck() == nil and Workspace:GetAttribute("TruckZone") == 2 and Workspace:GetAttribute("TruckPosition") == Vector3.new(235.2, 0, 0), "zone et place du repère annoncées, camion pas encore posé")
check(Workspace:GetAttribute("TruckEndsAt") == nil, "pas encore d'heure de départ")
check(#STREAMS == 1 and STREAMS[1].position == Vector3.new(235.2, 0, 0) and STREAMS[1].timeout == 1, "la rue du camion est demandée, 1 s au plus")
advance(0.9)
check(currentTruck() == nil, "0,9 s : pas encore posé")
advance(0.3)
local truck = currentTruck()
check(truck ~= nil and near(Workspace:GetAttribute("TruckEndsAt"), truck:GetAttribute("SpawnedAt") + 180, 1e-6), "posé une seconde après ; départ dans 180 s")
check(Workspace:GetAttribute("TruckHP") == Workspace:GetAttribute("TruckMaxHP") and Workspace:GetAttribute("TruckMaxHP") == truck:GetAttribute("MaxHP"), "PV et PV max")
check(close(truck:GetPivot().Position, Vector3.new(235.2, 0, 0)), "camion sur le repère")
check(#notifies("A truck appeared in Zone 2! Break it together!") >= 1, "le message d'aujourd'hui part toujours")

section("B. Déroulé")
check(Scene.IsPlaying() and CAMERA.CameraType == "Enum.CameraType.Scriptable" and HUD.Enabled == false and SCREEN.Enabled == true, "la scène a la caméra, le HUD est caché")
check(CAMERA:GetAttribute("UnboxFovBase") == 70, "vrai champ gardé pour une poursuite qui commencerait")
MOVES = 0
advance(0.1)
check(MOVES >= 5, "le joueur ne marche pas")
check(ui("Scene.Banner").Visible and ui("Scene.Banner.EventTitle").Text == "TRUCK INCOMING !" and ui("Scene.Banner.EventText").Text == "Zone 2" and ui("Scene.Banner.FaceIncoming").Visible, "TRUCK INCOMING! / ZONE 2")
advance(1.25 - age())
local spread = {}
-- L'image rendue est celle de l'instant : le plan de 1,25 s, œil 189,2 ; 8,5 ; 10 (tableau, zone 2)
check(close(CAMERA.CFrame.Position, Vector3.new(189.2, 8.5, 10), 0.6), "1,25 s : " .. tostring(CAMERA.CFrame.Position))
advance(2.1 - age())
check(not ui("Scene.Banner.FaceCrash").Visible and not ui("Scene.Prompt").Visible and find("TruckSmoke") == nil, "avant l'impact : ni crash, ni fumée")
advance(2.13 - age())
check(find("TruckSmoke") ~= nil, "fumée 0,1 s avant l'impact")
advance(2.24 - age())
check(ui("Scene.Banner.EventTitle").Text == "TRUCK CRASH !" and ui("Scene.Banner.EventText").Text == "Go to zone 2 !" and ui("Scene.Banner.FaceCrash").Visible and not ui("Scene.Banner.FaceIncoming").Visible, "impact : TRUCK CRASH! / GO TO ZONE 2!")
local crash = 0
for _, s in SOUNDS do if s.name == "SFX_TruckHit" then crash += 1 end end
check(crash == 1, "un choc, une fois")
advance(2.6 - age())
check(ui("Scene.Prompt").Visible and ui("Scene.Prompt.CratesText").Visible and ui("Scene.Prompt.CratesText").Text == "Crates inside !" and not ui("Scene.Prompt.HitText").Visible, "+ 0,33 : CRATES INSIDE!")
advance(2.8 - age())
local ghost = find("TruckArrival")
check(ghost ~= nil and #CAMERA:GetChildren() >= 4, "la copie du camion est gardée, 4 caisses au seuil")
local boxes, top = 0, 0
for _, child in CAMERA:GetChildren() do
	if string.sub(child.Name, 1, 4) == "BOX_" then
		boxes += 1
		local size = child:GetExtentsSize()
		top = math.max(top, size.X, size.Y, size.Z)
		check((child:GetPivot().Position - Vector3.new(235.2, 0, 0)).Magnitude < 24 and child:GetPivot().Position.Y > 2, `{child.Name} au camion, au-dessus du sol`)
		check(not hasTag(child, "Colis") and child.Body.Anchored and not child.Body.CanCollide, `{child.Name} inerte, sans tag`)
	end
end
check(boxes == 4 and near(top, 4, 1e-6), "4 caisses, 4 studs au plus")
local real = truck:FindFirstChild("RearDoor_L", true).CFrame
local open = ghost:FindFirstChild("RearDoor_L", true).CFrame
check(near(math.deg(math.acos(math.clamp(open.LookVector:Dot(real.LookVector), -1, 1))), 100, 0.5), "portes ouvertes à 100° sur la copie, le vrai camion intact")
advance(3.35 - age())
check(ui("Scene.Prompt.HitText").Visible and not ui("Scene.Prompt.CratesText").Visible and ui("Scene.Bat").Visible, "+ 1,08 : HIT THE TRUCK! et la batte")
local shut = ghost:FindFirstChild("RearDoor_L", true).CFrame
check(cfClose(shut, real, 1e-3), "+ 1,10 : portes claquées, à leur place")
check(CAMERA:FindFirstChild("BOX_Rare") == nil, "caisses rentrées")
local best = {}
for _, hit in { 1.34, 1.66 } do
	advance(2.205 + hit - age())
	table.insert(best, ui("Scene.Bat.Swing").Rotation)
	advance(0.16)
	table.insert(best, ui("Scene.Bat.Swing").Rotation)
end
check(best[1] > 10 and best[3] > 10 and best[2] < -30 and best[4] < -30, `deux coups de batte à + 1,34 et + 1,66 ({table.concat(best, ", ")})`)
advance(4.1 - age())
check(not ui("Scene.Prompt").Visible and ui("Scene.Banner").Visible, "retour : il ne reste que le bandeau")
local alarm = 0
for _, s in SOUNDS do if s.name == "TruckAlarm" then alarm += 1 end end
check(alarm == 1, "alarme pendant le retour")
advance(4.5 - age())
check(Scene.IsPlaying() and leftovers() ~= "", "4,5 s : encore en scène")
advance(4.6 - age())
check(leftovers() == "" and last() == "End" and done() == 1, "4,6 s : tout est rendu, le serveur le sait : " .. leftovers())
check(find("TruckArrival") == nil and truck:FindFirstChild("RearDoor_L", true).LocalTransparencyModifier == 0, "le vrai camion est revenu")
advance(0.2)
check(not safe(), "protection finie")

section("C. À chaque camion")
reset()
playTo(4, 1)
check(Scene.IsPlaying(), "le camion suivant la rejoue (zone 4, plus loin que 400 studs)")
advance(4.6 - age())
check(leftovers() == "", "rendue : " .. leftovers())

section("D. Refus : la scène ne démarre pas")
local function alice(name, value) return function() ALICE:SetAttribute(name, value) end end
local REFUSALS = {
	{ "objet porté", alice("Carrying", "Item"), "Heist" },
	{ "dans un magasin qu'il braque", alice("StealthStore", "Z1"), "Heist" },
	{ "poursuivi", function() BUSY.Chased = true end, "Chased" },
	{ "ouvre une caisse", alice("RevealProtected", true), "Unbox" },
	{ "tuto", alice("TutorialStep", 2), "Tutorial" },
	{ "assommé par une batte", alice("BatStun", "Stun"), "Down" },
	{ "attrapé", alice("GuardStunned", true), "Down" },
	{ "à terre", function() ALICE.Character:FindFirstChildOfClass("Humanoid").State = "Enum.HumanoidStateType.Physics" end, "Down" },
	{ "mort", function() ALICE.Character:FindFirstChildOfClass("Humanoid").Health = 0 end, "Dead", true },
	{ "sans personnage", function() ALICE.Character:Destroy() ALICE.Character = nil end, "Dead", true },
	{ "fenêtre ouverte", function() WINDOW.Enabled = true end, "Window" },
	{ "menu Roblox", function() MENU.MenuIsOpen = true end, "Window" },
	{ "écrit dans le chat", function() INPUT.Focused = {} end, "Window" },
	{ "on vole sa boutique", function() BUSY.Alert = true end, "Robbed" },
	{ "autre scène à la caméra", function() CAMERA.CameraType = "Enum.CameraType.Scriptable" end, "Camera", true },
	{ "autre masque du HUD", function() HudMask.Push("Autre", { KeepScreens = {} }) end, "Screen", true },
}
-- L'écran de chargement a son cas dans tests.premier.luau (LoadingGate n'attend que les 60 premières secondes).
for _, when in { "avant l'annonce", "entre l'annonce et la pose" } do
	for _, case in REFUSALS do
		reset()
		local before = Controller.GetState().Played
		if when == "avant l'annonce" then case[2]() call(2) else call(2) advance(0.5) case[2]() end
		local camera = CAMERA.CFrame
		advance(1.5)
		check(currentTruck() ~= nil and not Scene.IsPlaying() and Controller.GetState().Played == before and cfClose(CAMERA.CFrame, camera), `{case[1]}, {when} : pas de scène, caméra pas touchée`)
		check(last() == case[3], `… raison dite : {last()}`)
		check(done() == 1, "… le serveur le sait")
		check(HudMask.IsActive("Truck") == false and next(BINDS) == nil and (case[4] or leftovers() == ""), "… rien n'est resté pris")
		check(find("TruckSmoke") ~= nil or age() < 2.1, "… le repère reste")
	end
end

section("E. Rue pas chargée, camion en retard")
local function refused(why, label)
	advance(1.5)
	check(not Scene.IsPlaying() and last() == why and leftovers() == "", `{label} : pas de scène ({last()}) {leftovers()}`)
	advance(2)
	check(find("TruckSmoke") ~= nil and ui("Marker").Visible, "… fumée et icône seules")
end
reset()
STREAM_TIME = 5
call(2)
refused("Street", "rue pas arrivée en 1 s")
reset()
STREAM_ERROR = true
call(2)
refused("Street", "chargement refusé par Roblox")
reset()
SPAWNS[2].Parent = nil
call(3) -- le serveur a besoin d'un repère : on retire celui de la zone 3 chez le client juste après l'annonce
SPAWNS[3].Parent = nil
refused("Street", "repère de la rue absent chez le joueur")
SPAWNS[2].Parent, SPAWNS[3].Parent = MAP, MAP
reset()
ROAD.CanQuery = false
call(4)
refused("Street", "aucun sol sous la caméra")
ROAD.CanQuery = true
reset()
call(2)
advance(0.9)
local early = FRAME
advance(0.6, 0.6) -- une image de 0,6 s : la nouvelle est vue trop tard
check(not Scene.IsPlaying() or age() < 0.65, "image longue sans blocage")
FRAME = early
advance(6)
check(leftovers() == "", "… et tout est rendu : " .. leftovers())

section("F. Arrêts en cours : tout est rendu à l'image même")
local STOPS = {
	{ "objet porté", alice("Carrying", "Item"), "Heist" },
	{ "poursuite", function() BUSY.Chased = true end, "Chased" },
	{ "caisse qui s'ouvre", alice("RevealProtected", true), "Unbox" },
	{ "tuto", alice("TutorialStep", 1), "Tutorial" },
	{ "coup de batte", alice("BatStun", "Stun"), "Down" },
	{ "attrapé", alice("GuardStunned", true), "Down" },
	{ "vol de sa boutique", function() BUSY.Alert = true end, "Robbed" },
	{ "fenêtre ouverte sous le masque", function() WINDOW.Enabled = true end, "Window" },
	{ "menu Roblox", function() MENU.MenuIsOpen = true end, "Window" },
	{ "mort", function() local h = ALICE.Character:FindFirstChildOfClass("Humanoid") h.Health = 0 h.Died:Fire() end, "Dead" },
	{ "camion parti", function() Workspace:SetAttribute("TruckSpawnNow", "Leave") flush() end, "Gone" },
	{ "camion explosé", function() Workspace:SetAttribute("TruckSpawnNow", "Explode") flush() end, "Gone" },
	{ "autre camion", function() Workspace:SetAttribute("TruckSpawnNow", 3) flush() end, "Gone" },
	{ "caméra déplacée par un autre", function() CAMERA.CFrame = CFrame.new(5, 50, 5) end, "Camera" },
	{ "type de caméra changé", function() CAMERA.CameraType = "Enum.CameraType.Custom" end, "Camera" },
}
for _, moment in { 0.6, 2.8, 4.2 } do
	for _, case in STOPS do
		reset()
		playTo(2, moment)
		check(Scene.IsPlaying(), `{case[1]} à {moment} s : la scène tournait`)
		case[2]()
		advance(if case[3] == "Window" and WINDOW.Enabled then 0.25 else FRAME) -- fenêtre : le masque la relit toutes les 0,2 s ici (le faux Roblox n'a pas ses signaux)
		local left = leftovers()
		check(left == "", `{case[1]} à {moment} s : tout est rendu ({left})`)
		check(last() == case[3] and done() == 1, `… raison {case[3]}, dite une fois au serveur ({last()}, {done()})`)
	end
end
for _, moment in { 0.6, 2.8 } do
	reset()
	playTo(2, moment)
	ALICE.CharacterRemoving:Fire(ALICE.Character)
	check(not Scene.IsPlaying() and CAMERA.CameraType == "Enum.CameraType.Custom" and HUD.Enabled and next(BINDS) == nil, "départ du personnage : rendu tout de suite")
	reset()
	playTo(2, moment)
	placePlayer(Vector3.new(0, 3, 0), Vector3.new(1, 0, 0)) -- réapparition
	advance(FRAME)
	check(leftovers() == "", "réapparition : rendu, caméra sur le nouveau personnage : " .. leftovers())
	reset()
	playTo(2, moment)
	BUSY.CatchScene = true
	ALICE:SetAttribute("GuardStunned", true)
	advance(FRAME)
	check(not Scene.IsPlaying() and CAMERA.CameraType == "Enum.CameraType.Scriptable" and CAMERA.FieldOfView == 70 and HUD.Enabled, "la mise en scène d'une capture garde la caméra qu'elle vient de prendre")
end

section("G. Passer (règle de Clément, 26/12)")
local K, U = Enum.KeyCode, Enum.UserInputType
local function press(kind, key, position) INPUT.InputBegan:Fire({ UserInputType = kind, KeyCode = key or K.Unknown, Position = position or Vector3.new(700, 100, 0) }) end
local WAYS = {
	["un toucher"] = function() press(U.Touch) end,
	["un clic"] = function() press(U.MouseButton1) end,
	["Espace"] = function() press(U.Keyboard, K.Space) end,
	["A de la manette"] = function() press(U.Gamepad1, K.ButtonA) end,
}
for label, way in WAYS do
	reset()
	playTo(2, 0.7) -- « Tap to skip » à 0,28 s : rien avant 0,78 s
	way()
	check(Scene.IsPlaying() and safe(), `{label} à 0,70 s : elle continue`)
	advance(1.4 - age())
	check(ui("Scene.SkipLabel").Visible and safe(), label .. " : protégé jusque-là")
	way()
	check(leftovers() == "" and last() == "Skip" and done() == 1, `{label} à 1,40 s : passée, tout est rendu dans l'instant ({leftovers()})`)
	flush()
	check(not safe(), "… la protection tombe avec elle")
	advance(1)
	check(not Scene.IsPlaying() and ui("Marker").Visible, "… elle ne reprend pas, l'icône prend le relais")
	advance(3 - age())
	check(find("TruckArrival") == nil and currentTruck():FindFirstChild("RearDoor_L", true).LocalTransparencyModifier == 0, "… l'arrivée finit à son heure, le vrai camion est là")
	reset()
	playTo(2, 0.83)
	way()
	check(last() == "Skip" and done() == 1 and not Scene.IsPlaying(), `{label} neuf à 0,83 s : passée`)
end
-- Ce que fait un joueur sans penser à la scène, image par image depuis sa première : { période, geste } ; il la voit en entier.
local STICK = make("ScreenGui", { Name = "TouchGui", Enabled = true }, ALICE:FindFirstChildOfClass("PlayerGui"))
make("Frame", { Name = "DynamicThumbstickFrame", Visible = true, AbsolutePosition = Vector2.new(0, 130), AbsoluteSize = Vector2.new(338, 260) }, make("Frame", { Name = "TouchControlFrame", Visible = true }, STICK))
local function tap(kind, key, position) return function() press(kind, key, position) end end
for _, case in {
	{ "marche, touches relâchées et reprises", 0.3, 9, { tap(U.Keyboard, K.W), tap(U.Keyboard, K.A), tap(U.Keyboard, K.S), tap(U.Keyboard, K.D), tap(U.Keyboard, K.Up), tap(U.Keyboard, K.Left) } },
	{ "autres touches du jeu", 0.7, 9, { tap(U.Keyboard, K.E), tap(U.Keyboard, K.One), tap(U.Keyboard, K.LeftShift), tap(U.MouseButton2) } },
	{ "saute au début", 0.3, 0.75, { tap(U.Keyboard, K.Space) } },
	{ "saute sans arrêt", 0.4, 9, { tap(U.Keyboard, K.Space) } },
	{ "frappe sans arrêt, 5 coups par seconde", 0.2, 9, { tap(U.MouseButton1) } },
	{ "frappe sans arrêt, au doigt", 0.45, 9, { tap(U.Touch) } },
	{ "garde Espace tenu", 9, 9, { tap(U.Keyboard, K.Space) } },
	{ "garde le clic tenu", 9, 9, { tap(U.MouseButton1) } },
	{ "reprend le stick du téléphone", 0.8, 9, { tap(U.Touch, nil, Vector3.new(120, 300, 0)) } },
	{ "marche et frappe à la manette", 0.6, 9, { tap(U.Gamepad1, K.Thumbstick1), tap(U.Gamepad1, K.ButtonR2), tap(U.Gamepad1, K.DPadUp), tap(U.Gamepad1, K.ButtonX) } },
	{ "bouge la souris", 0.1, 9, { tap(U.MouseMovement) } },
} do
	reset()
	local at, count = 0.05, 0
	ON_FRAME = function()
		if Scene.IsPlaying() and age() >= at and age() < case[3] then
			at += case[2]
			count += 1
			case[4][(count - 1) % #case[4] + 1]()
		end
	end
	playTo(2, 4.5)
	check(Scene.IsPlaying() and count >= 1, `{case[1]} : à 4,5 s, la scène joue toujours ({count} gestes)`)
	advance(0.1)
	ON_FRAME = nil
	check(last() == "End" and done() == 1 and leftovers() == "", `… vue en entier ({last()}) {leftovers()}`)
end
STICK:Destroy()

section("H. Pannes")
reset()
playTo(2, 2)
RENDER = false -- plus aucune image rendue
advance(4)
check(leftovers() == "" and last() == "Timeout", "images arrêtées : tout est rendu quand même : " .. leftovers())
RENDER = true
reset()
playTo(2, 1)
local at = Shots.At
Shots.At = function() error("panne") end
advance(FRAME)
Shots.At = at
check(leftovers() == "" and last() == "Error", "erreur pendant la scène : tout est rendu : " .. leftovers())
reset()
call(2)
advance(0.9)
local drop
drop = CollectionService:GetInstanceAddedSignal("EventTruck"):Connect(function(model) CollectionService:RemoveTag(model, "EventTruck") end)
advance(1)
check(Scene.IsPlaying(), "camion pas encore reçu : la caméra part quand même")
advance(1)
check(leftovers() == "" and last() == "NoTruck", "toujours pas là quand elle arrive : elle est rendue : " .. leftovers())
drop:Disconnect()
Workspace:SetAttribute("TruckSpawnNow", "Leave")
flush()

section("I. Protection du serveur")
local function granted(setup, label, want)
	reset()
	setup()
	call(2)
	advance(1.15)
	check(currentTruck() ~= nil and safe() == want, label)
end
granted(function() end, "joueur libre : protégé", true)
for _, case in { { "porteur", alice("Carrying", "Item") }, { "dans un magasin", alice("StealthStore", "Z1") }, { "en tuto", alice("TutorialStep", 3) }, { "qui ouvre une caisse", alice("RevealProtected", true) }, { "assommé", alice("BatStun", "Stun") },
	{ "poursuivi", function() BUSY.GuardChased = ALICE end }, { "poursuivi la nuit", function() BUSY.NightChased = ALICE end }, { "attrapé", function() BUSY.Caught = ALICE end },
	{ "voleur entré chez Bob", function() BUSY.IntruderOf = { BOB, ALICE } end }, { "mort", function() ALICE.Character:FindFirstChildOfClass("Humanoid").Health = 0 end } } do
	granted(case[2], `{case[1]} : jamais protégé`, false)
end
reset()
fireAs(ALICE, "TruckSceneDone")
check(not safe(), "le remote ne donne rien")
playTo(2, 1)
check(safe() and BOB:GetAttribute("TruckSceneSafe") == true, "deux spectateurs protégés")
fireAs(BOB, "TruckSceneDone")
flush()
check(safe() and BOB:GetAttribute("TruckSceneSafe") == nil, "Bob ne lève que la sienne")
for _ = 1, 20 do fireAs(BOB, "TruckSceneDone") advance(0.05) end
check(BOB:GetAttribute("TruckSceneSafe") == nil, "la redemander ne la rend pas")
-- Un client qui ne dit jamais rien : 4,555 s au plus, une fois par camion.
reset()
playTo(2, 0.2)
local from = now() - age()
local ended
while now() - from < 8 do
	advance(1 / 60)
	if ended == nil and BOB:GetAttribute("TruckSceneSafe") == nil then ended = now() - from end
end
check(ended ~= nil and ended <= 4.72 and ended >= 4.5, `client muet : protégé {ended} s, la durée de la scène`)
check(BOB:GetAttribute("TruckSceneSafe") == nil, "… et plus rien jusqu'au camion suivant")
for _, case in {
	{ "marche", function() moveTo(BOB, Vector3.new(-20, 3, 10)) end },
	{ "casse une vitre", function() Safe.Drop(BOB) end },
	{ "prend un objet", function() BOB:SetAttribute("Carrying", "Item") end },
	{ "entre chez un joueur", function() BUSY.IntruderOf = { ALICE, BOB } end },
	{ "frappe quelqu'un", function() for _, fn in serverModule("BatService").listeners do fn(BOB, ALICE) end end },
} do
	reset()
	BOB:SetAttribute("Carrying", nil)
	moveTo(BOB, Vector3.new(-30, 3, 10))
	playTo(2, 1.5)
	check(BOB:GetAttribute("TruckSceneSafe") == true, `{case[1]} : protégé avant`)
	case[2]()
	advance(0.2)
	check(BOB:GetAttribute("TruckSceneSafe") == nil, `… il {case[1]} : la protection tombe`)
end
BOB:SetAttribute("Carrying", nil)
check(#serverModule("BatService").listeners == 1, "une seule écoute de la batte")
reset()
playTo(2, 0.1)
moveTo(BOB, Vector3.new(-15, 3, 10)) -- il courait encore
advance(1)
check(BOB:GetAttribute("TruckSceneSafe") == true, "finir sa course au départ ne la lève pas")
Workspace:SetAttribute("TruckSpawnNow", "Explode")
flush()
check(BOB:GetAttribute("TruckSceneSafe") == nil and Workspace:GetAttribute("TruckEndsAt") == nil and Workspace:GetAttribute("TruckZone") == nil and Workspace:GetAttribute("TruckHP") == nil and Workspace:GetAttribute("TruckMaxHP") == nil and Workspace:GetAttribute("TruckPosition") == nil, "camion cassé : protection et attributs retirés")

section("J. PV republiés sans bavarder, arrêts du serveur")
reset()
playTo(2, 5)
local sent = 0
Workspace:GetAttributeChangedSignal("TruckHP"):Connect(function() if Workspace:GetAttribute("TruckHP") then sent += 1 end end)
truck = currentTruck()
local hp = truck:GetAttribute("MaxHP")
for i = 1, 40 do
	truck:SetAttribute("HP", hp - i)
	advance(0.05)
end
check(sent >= 3 and sent <= 5, `40 coups en 2 s : {sent} envois`)
advance(1)
check(Workspace:GetAttribute("TruckHP") == hp - 40, "le dernier PV arrive")
local service = serverModule("TruckEventService")
check(service.Stop() == true and currentTruck() == nil and Workspace:GetAttribute("TruckZone") == nil, "STOP de l'admin : tout est retiré")
call(3)
check(Workspace:GetAttribute("TruckZone") == 3 and service.Stop() == true, "STOP pendant l'annonce")
advance(2)
check(currentTruck() == nil and Workspace:GetAttribute("TruckZone") == nil and service.Stop() == false, "… il ne vient pas")

section("K. Repère")
reset()
playTo(2, 5)
check(ui("Marker").Visible and SCREEN.Enabled and ui("Marker.ZoneLabel").Text == "Zone 2" and ui("Marker.DistanceLabel").Text == "235 m", "zone et distance " .. ui("Marker.DistanceLabel").Text)
check(ui("Marker.ArrowDown").Visible and not ui("Marker.ArrowSide").Visible and near(ui("Marker").Position.X.Scale, 0.5, 0.02), "au-dessus du camion, au milieu de l'écran")
CAMERA.CFrame = CFrame.lookAt(Vector3.new(29, 13, 0), Vector3.new(-50, 18, 0)) -- dos au camion
advance(0.05)
check(ui("Marker.ArrowSide").Visible and not ui("Marker.ArrowDown").Visible, "dos au camion : flèche de côté")
CAMERA.CFrame = CFrame.lookAt(Vector3.new(0, 13, 0), Vector3.new(0, 13, -50)) -- camion à droite
advance(0.05)
check(ui("Marker").Position.X.Scale == 0.78 and ui("Marker.ArrowSide").Rotation == 0 and ui("Marker.ArrowSide").Position.X.Offset == 48, "camion à droite : bord droit, flèche vers la droite")
CAMERA.CFrame = CFrame.lookAt(Vector3.new(0, 13, 0), Vector3.new(0, 13, 50))
advance(0.05)
check(ui("Marker").Position.X.Scale == 0.22 and ui("Marker.ArrowSide").Rotation == 180 and ui("Marker.ArrowSide").Position.X.Offset == -48, "camion à gauche : bord gauche, flèche vers la gauche")
moveTo(ALICE, Vector3.new(235.2 - 49, 3, 0))
advance(0.3)
check(not ui("Marker").Visible and not SCREEN.Enabled and find("TruckSmoke") ~= nil, "à 49 studs : caché, la fumée reste")
moveTo(ALICE, Vector3.new(235.2 - 52, 3, 0))
advance(0.3)
check(ui("Marker").Visible, "à 52 studs : montré")
Workspace:SetAttribute("TruckSpawnNow", "Leave")
flush()
check(not ui("Marker").Visible and not SCREEN.Enabled and Smoke ~= nil and find("TruckSmoke"):FindFirstChildOfClass("ParticleEmitter").Enabled == false, "camion parti : icône retirée, la fumée s'arrête")
advance(9)
check(find("TruckSmoke") == nil, "… et s'efface")
local emitted = 0
for _, d in Workspace:GetDescendants() do if d.Name == "TruckSmoke" then emitted += 1 end end
check(emitted == 0, "aucune pièce oubliée")

section("L. Échelles de l'écran")
for _, case in { { 390, 1 }, { 710, 1.2 }, { 1080, 1.6 } } do
	reset()
	CAMERA.ViewportSize = Vector2.new(case[1] * 16 / 9, case[1])
	playTo(2, 1)
	check(ui("Scene.Banner.DeviceScale").Scale == case[2], `{case[1]} px de haut : × {case[2]}`)
end
CAMERA.ViewportSize = Vector2.new(844, 390)
reset()
check(logCount("", "WARN", "client") == 0, "aucun avertissement du client")
