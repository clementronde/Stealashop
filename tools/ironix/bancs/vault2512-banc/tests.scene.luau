--!nocheck
-- Interrupteur allumé. Instants, hauteurs, plans : note du 25/12 et module de Clément, en littéraux ; coffre en (640 ; 0 ; 0), rue vers +X.
advance(1)
local STREET_NEAR, STREET_FAR = Vector3.new(560, 3, 0), Vector3.new(0, 3, 0)

section("A. Annonce, une seconde avant")
local ok, message = spawnVault()
check(ok and message == "Fortune vault 1 is coming", "commande admin acceptée : " .. tostring(message))
local position, zone, spawned = attrs()
check(position == VAULT_AT or (position - VAULT_AT).Magnitude < 1e-6, "VaultPosition : la place du repère")
check(zone == 5, `VaultZone : l'attribut Zone du repère (lu : {zone}), pas le 6 de la Config`)
check(spawned == nil and coffre() == nil, "pas encore arrivé")
check(#STREAMS == 1 and STREAMS[1].timeout == 1 and (STREAMS[1].position - VAULT_AT).Magnitude < 1e-6, "la rue du coffre est demandée, 1 s au plus")
advance(0.9)
check(coffre() == nil and Workspace:GetAttribute("VaultZone") == 5, "0,9 s : toujours pas là, zone toujours dite")
local seen
ON_FRAME = function() if seen == nil and coffre() then seen = coffre():GetPivot().Position.Y end end
advance(0.25)
ON_FRAME = nil
local vault = coffre()
check(vault ~= nil and vaultAge() < 0.16, "une seconde après : il arrive")
check(seen ~= nil and seen > 100, `dès sa première image, dans le ciel ({seen} studs), jamais posé au sol`)
check(near(vault:GetAttribute("ArriveEndsAt"), vault:GetAttribute("SpawnedAt") + 2.95, 1e-9) and Workspace:GetAttribute("VaultSpawnedAt") == vault:GetAttribute("SpawnedAt"), "heures d'arrivée et de fin")
check(near(vault:GetAttribute("EndsAt"), vault:GetAttribute("SpawnedAt") + 180, 1e-9) and vault:GetAttribute("MaxHP") == 2700000000 and vault:GetAttribute("HP") == 2700000000, "durée 180 s et 2,7 milliards de PV, comme avant")
check(vault:GetAttribute("Zone") == 5, "le coffre porte la zone de son repère")
check(#notifies("A giant vault appeared at the Fortune Tower! Break it together!") >= 1, "la ligne de texte d'aujourd'hui part toujours")

section("B. Déroulé, joueur loin (640 studs)")
check(Scene.IsPlaying() and CAMERA.CameraType == "Enum.CameraType.Scriptable" and HUD.Enabled == false and SCREEN.Enabled == false, "la caméra part, HUD caché, écran du camion pas allumé")
check(CAMERA:GetAttribute("UnboxFovBase") == 70, "vrai champ gardé pour une poursuite")
MOVES = 0
advance(0.6 - vaultAge())
check(MOVES >= 5, "le joueur ne marche pas")
check(near(vault:GetPivot().Position.Y, 90, 1.5) and near(vault:GetPivot().Position.X, 640, 1e-3) and near(vault:GetPivot().Position.Z, 0, 1e-3), `0,60 s : à 90 studs, à l'aplomb du repère ({vault:GetPivot().Position.Y})`)
check(safeOf(ALICE) and safeOf(BOB), "les deux spectateurs sont protégés")
check(bar() == nil or bar().Enabled == false, "pas de barre de PV pendant la chute")
advance(0.9 - vaultAge())
check(close(CAMERA.CFrame.Position, Vector3.new(580, 6.5, -15), 0.6) and near(CAMERA.FieldOfView, 66, 0.2), "0,90 s : premier plan, " .. tostring(CAMERA.CFrame.Position))
advance(0.925 - vaultAge())
check(near(vault:GetPivot().Position.Y, 57.4, 3), `0,925 s : à 57,4 studs ({vault:GetPivot().Position.Y})`)
check(Scene.IsPlaying(), "il est encore en l'air : la scène ne le croit pas absent")
local walls = dossiers()[1] and dossiers()[1]:FindFirstChild("Place")
check(walls and walls.CanCollide and close(walls.Position, Vector3.new(640, 10, 0)), "sa place est pleine : personne dessous")
check(heard("SFX_TruckHit") == 0 and #EMITS == 0, "avant le choc : ni son, ni poussière")
advance(1.27 - vaultAge())
check(heard("SFX_TruckHit") == 1 and #EMITS == 1 and EMITS[1].count == 28 and EMITS[1].name == "Choc", "1,25 s : un choc, une bouffée de poussière")
check(vault:GetPivot().Position.Y < 1.2 and walls.CanCollide == false, "au sol, à un rebond près ; sa place est rendue")
check((CAMERA.CFrame.Position - Vector3.new(585, 5.5, -16)).Magnitude > 0.05, "la caméra tremble au choc")
advance(1.9 - vaultAge())
local function angle() return math.deg(math.acos(math.clamp(vault.Window.CFrame.LookVector:Dot(VAULT_FRAME.LookVector), -1, 1))) end
check(near(angle(), 112, 0.5), `1,90 s : porte ouverte à 112° ({angle()})`)
check(near((vault.Wheel or vault.Window.Wheel).CFrame.LookVector:Dot(vault.Window.CFrame.LookVector), 1, 1e-6), "sa roue tourne avec elle")
check(near((vault.Floor.Position - VAULT_AT).Magnitude, 0.225, 1e-3), "le coffre lui-même est posé")
local all, out = gold()
check(all == 50 and out == 50, `l'or a débordé : {out} pièces sorties sur {all}`)
advance(2.2 - vaultAge())
check(angle() < 0.1 and offPlace(vault) < 1e-3, `2,20 s : la porte a claqué, tout est à sa place ({offPlace(vault)})`)
advance(2.5 - vaultAge())
check(close(CAMERA.CFrame.Position, Vector3.new(596, 5.5, -12), 0.4) and near(CAMERA.FieldOfView, 52, 0.2), "2,50 s : dernier plan, " .. tostring(CAMERA.CFrame.Position))
check(find("TruckSmoke") == nil and find("BOX_Rare") == TRUCK_ASSET.Nope and heard("TruckAlarm") == 0, "rien du camion : ni fumée, ni alarme")
advance(2.9 - vaultAge())
check(Scene.IsPlaying() and leftovers() ~= "", "2,90 s : encore en scène")
advance(3 - vaultAge())
check(leftovers() == "" and last() == "End" and done() == 1, "2,95 s : caméra, HUD et marche rendus, le serveur le sait : " .. leftovers())
check(offPlace(vault) < 1e-9, `le coffre est à sa place exacte ({offPlace(vault)})`)
check(bar() ~= nil and bar().Enabled == true, "la barre de PV revient")
all, out = gold()
check(all == 50 and out == 50 and dossiers()[1]:FindFirstChild("Place") == nil, "l'or reste au sol")
local gold1 = nil
for _, part in dossiers()[1]:GetChildren() do if part.Name == "Or" then gold1 = part break end end
check(gold1.Anchored and not gold1.CanCollide and not gold1.CanQuery and not gold1.CanTouch, "l'or ne gêne ni les pas, ni les coups")
advance(0.2)
check(not safeOf(ALICE), "protection finie")
check(Controller.GetState().Vault == 1 and Controller.GetState().Played == 0, "une scène de coffre, aucune de camion")
BULK = 0
advance(1)
check(BULK == 0, "plus aucun travail par image")

section("C. Joueur proche, dos au coffre, plus loin que lui, ou à côté")
for _, case in {
	{ "proche, face à lui", STREET_NEAR, EX }, { "loin, dos à la rue", STREET_FAR, -EX }, { "plus loin que lui", Vector3.new(715, 3, 0), EX },
	{ "plus loin, tourné vers lui", Vector3.new(715, 3, 0), -EX }, { "sur le côté", Vector3.new(600, 3, 20), Vector3.new(0, 0, -1) },
} do
	clean()
	placePlayer(case[2], case[3])
	local start = CAMERA.CFrame
	vaultTo(0.9)
	check(Scene.IsPlaying() and close(CAMERA.CFrame.Position, Vector3.new(580, 6.5, -15), 0.6), `{case[1]} : le même premier plan`)
	advance(2.5 - vaultAge())
	check(close(CAMERA.CFrame.Position, Vector3.new(596, 5.5, -12), 0.4), "… le même dernier plan")
	local best = 0
	ON_FRAME = function() if Scene.IsPlaying() then best = CAMERA.CFrame.LookVector:Dot(start.LookVector) end end
	advance(3 - vaultAge())
	ON_FRAME = nil
	check(leftovers() == "" and best > 0.99, `… et la caméra revient dans son regard ({best}) {leftovers()}`)
	check(offPlace(coffre()) < 1e-9, "… coffre à sa place")
end

section("D. Joueur occupé : pas de caméra, le coffre tombe quand même")
local function alice(name, value) return function() ALICE:SetAttribute(name, value) end end
local REFUSALS = {
	{ "objet porté", alice("Carrying", "Item"), "Heist" },
	{ "dans un magasin qu'il braque", alice("StealthStore", "Z1"), "Heist" },
	{ "poursuivi", function() BUSY.Chased = true end, "Chased" },
	{ "ouvre une caisse", alice("RevealProtected", true), "Unbox" },
	{ "tuto", alice("TutorialStep", 2), "Tutorial" },
	{ "assommé", alice("BatStun", "Stun"), "Down" },
	{ "mort", function() ALICE.Character:FindFirstChildOfClass("Humanoid").Health = 0 end, "Dead", true },
	{ "fenêtre ouverte", function() WINDOW.Enabled = true end, "Window" },
	{ "on vole sa boutique", function() BUSY.Alert = true end, "Robbed" },
	{ "autre scène à la caméra", function() CAMERA.CameraType = "Enum.CameraType.Scriptable" end, "Camera", true },
	{ "autre masque du HUD", function() HudMask.Push("Autre", { KeepScreens = {} }) end, "Screen", true },
}
for _, when in { "avant l'annonce", "entre l'annonce et l'arrivée" } do
	for _, case in REFUSALS do
		clean()
		if when == "avant l'annonce" then case[2]() spawnVault() else spawnVault() advance(0.5) case[2]() end
		local camera, before = CAMERA.CFrame, Controller.GetState().Vault
		advance(1.2)
		advance(0.6 - vaultAge())
		check(not Scene.IsPlaying() and Controller.GetState().Vault == before and cfClose(CAMERA.CFrame, camera) and next(BINDS) == nil, `{case[1]}, {when} : caméra pas touchée`)
		check(near(coffre():GetPivot().Position.Y, 90, 1.5), "… le coffre tombe quand même")
		check(last() == case[3] and done() == 1 and not safeOf(ALICE), `… raison {last()}, le serveur le sait, pas protégé`)
		advance(3 - vaultAge())
		check(offPlace(coffre()) < 1e-9 and heard("SFX_TruckHit") == 1, "… posé à sa place, son choc entendu")
		check(case[4] or leftovers() == "", "… rien n'est resté pris : " .. leftovers())
	end
end

section("E. Rue pas chargée, coffre pas reçu, joueur arrivé en cours")
for _, case in { { "rue pas arrivée en 1 s", function() STREAM_TIME = 5 end }, { "chargement refusé", function() STREAM_ERROR = true end }, { "aucun sol sous la caméra", function() ROAD.CanQuery = false MAP.ZoneGate_6.Arch.CanQuery = false end } } do
	clean()
	case[2]()
	spawnVault()
	advance(1.7)
	check(not Scene.IsPlaying() and last() == "Street" and leftovers() == "" and not safeOf(ALICE), `{case[1]} : pas de caméra ({last()}) {leftovers()}`)
	check(coffre():GetPivot().Position.Y > 50, "… le coffre tombe quand même")
	ROAD.CanQuery = true
	MAP.ZoneGate_6.Arch.CanQuery = true
end
clean()
spawnVault()
local hide
hide = CollectionService:GetInstanceAddedSignal("FortuneVault"):Connect(function(model) CollectionService:RemoveTag(model, "FortuneVault") end)
advance(1.5)
check(Scene.IsPlaying(), "coffre pas encore reçu : la caméra part quand même")
advance(0.95 - vaultAge())
check(leftovers() == "" and last() == "NoTruck", "toujours pas là à 0,90 s : elle est rendue : " .. leftovers())
hide:Disconnect()
local model = Workspace:FindFirstChild("FortuneVault")
-- Il arrive par le chargement du monde : le serveur l'a à sa place, le joueur le voit là où il en est.
model:PivotTo(VAULT_FRAME)
addTag(model, "FortuneVault")
check(near(model:GetPivot().Position.Y, 57, 12) or model:GetPivot().Position.Y > 40, `reçu pendant la chute : pris en l'air ({model:GetPivot().Position.Y})`)
advance(3 - vaultAge())
check(offPlace(model) < 1e-9 and heard("SFX_TruckHit") == 1, "… et posé à sa place")
advance(20)
table.clear(SOUNDS)
table.clear(EMITS)
CollectionService:RemoveTag(model, "FortuneVault") -- il s'éloigne…
check(offPlace(model) < 1e-9 and gold() == 0, "parti du monde du joueur : l'or part avec lui")
advance(9)
check(#dossiers() == 0, "… le dossier aussi")
BULK = 0
addTag(model, "FortuneVault") -- … et revient, ou un joueur vient d'arriver
local count, shown = gold()
check(count == 50 and shown == 50 and offPlace(model) < 1e-9, "arrivé 20 s après : or déjà au sol, coffre posé, porte fermée")
advance(1)
check(heard("SFX_TruckHit") == 0 and #EMITS == 0 and BULK <= 6 and #dossiers() == 1 and not Scene.IsPlaying(), `… ni son, ni choc, ni travail par image ({BULK}), ni caméra`)
check(bar() ~= nil and bar().Enabled, "… barre de PV montrée")

section("F. Arrêts en pleine scène")
local function fermee(name) return function() check(select(1, FT.Force(name)), name .. " accepté") flush() end end
local STOPS = {
	{ "objet porté", alice("Carrying", "Item"), "Heist", true },
	{ "poursuite", function() BUSY.Chased = true end, "Chased", true },
	{ "caisse qui s'ouvre", alice("RevealProtected", true), "Unbox", true },
	{ "coup de batte", alice("BatStun", "Stun"), "Down", true },
	{ "vol de sa boutique", function() BUSY.Alert = true end, "Robbed", true },
	{ "mort", function() local h = ALICE.Character:FindFirstChildOfClass("Humanoid") h.Health = 0 h.Died:Fire() end, "Dead", true },
	{ "un toucher", function() INPUT.InputBegan:Fire({ UserInputType = Enum.UserInputType.Touch, Position = Vector3.new(700, 100, 0) }) end, "Skip", true, 1 }, -- 26/12 : rien avant 0,78 s
	{ "caméra prise par un autre", function() CAMERA.CFrame = CFrame.new(5, 50, 5) end, "Camera", true },
	{ "coffre refermé", fermee("Seal"), "Gone", false },
	{ "STOP de l'admin", function() check(FT.Stop() == true, "STOP accepté") flush() end, "Gone", false },
	{ "coffre cassé", fermee("Open"), "Gone", "Open" },
	{ "autre coffre", fermee("Spawn"), "Gone", false },
}
for _, moment in { 0.5, 1, 1.8, 2.7 } do
	for _, case in STOPS do
		if moment < (case[5] or 0) then continue end
		clean()
		table.clear(SHELVES)
		vaultTo(moment)
		local model = coffre()
		check(Scene.IsPlaying() and safeOf(ALICE), `{case[1]} à {moment} s : la scène tournait, joueur protégé`)
		case[2]()
		advance(FRAME)
		check(leftovers() == "" and last() == case[3] and done() == 1, `… tout est rendu à l'image même ({last()}, {done()}) {leftovers()}`)
		advance(0.15)
		check(not safeOf(ALICE), "… la protection tombe")
		if case[4] == true then
			advance(3 - vaultAge())
			check(coffre() == model and offPlace(model) < 1e-9 and select(1, gold()) == 50, "… le coffre finit sa chute, à sa place, avec son or")
			advance(0.1)
			check(Workspace:GetAttribute("VaultZone") == 5 and not noAttrs() and not safeOf(BOB), "… attributs gardés tant qu'il est là, protection de Bob finie")
		elseif case[4] == "Open" then
			check(offPlace(model) < 1e-9 and model.Window.Transparency == 1 and model.Window.CanCollide == false, "… coffre à sa place exacte, porte partie")
			check(gold() == 0 and noAttrs() and model:GetAttribute("ArriveEndsAt") == nil and not safeOf(BOB), "… or effacé, attributs et protection retirés")
			check(#SHELVES == 1 and SHELVES[1].Zone == 6 and #SHELVES[1].Spots == 6 and SHELVES[1].Lifetime == 60, "… son butin comme avant : 6 caisses, zone 6, 60 s")
		elseif case[1] ~= "autre coffre" then
			check(coffre() == nil and gold() == 0 and noAttrs() and not safeOf(BOB), "… plus de coffre, plus d'or, attributs et protection retirés")
			advance(8.2)
			check(#dossiers() == 0, "… plus rien dans le monde")
		else
			check(coffre() == nil and (attrs()) ~= nil, "… l'ancien part, le suivant est annoncé")
			advance(1.2)
			check(coffre() ~= nil and coffre() ~= model and Scene.IsPlaying(), "… il arrive avec sa scène")
		end
	end
end
-- Passer (Clément, 26/12) : la règle du camion ; ici le joueur marche, saute puis frappe, et voit le coffre en entier.
clean()
spawnVault()
local nextAt, presses = 0.05, 0
ON_FRAME = function()
	local t = vaultAge()
	if t and Scene.IsPlaying() and t >= nextAt then
		nextAt += 0.2
		presses += 1
		INPUT.InputBegan:Fire({ UserInputType = Enum.UserInputType.Keyboard, KeyCode = if t < 0.7 then Enum.KeyCode.Space else Enum.KeyCode.W, Position = Vector3.new(0, 0, 0) })
		INPUT.InputBegan:Fire({ UserInputType = Enum.UserInputType.MouseButton1, KeyCode = Enum.KeyCode.Unknown, Position = Vector3.new(700, 100, 0) })
	end
end
advance(1.2)
advance(3 - vaultAge())
ON_FRAME = nil
check(last() == "End" and done() == 1 and presses >= 14 and leftovers() == "", `marche, saute et frappe : coffre vu en entier ({last()}, {presses}) {leftovers()}`)
clean()
vaultTo(0.6)
INPUT.InputBegan:Fire({ UserInputType = Enum.UserInputType.Touch, Position = Vector3.new(700, 100, 0) })
check(Scene.IsPlaying(), "un toucher à 0,60 s ne la passe pas")
clean()
vaultTo(1.6)
local At = Shots.At
Shots.At = function() error("panne") end
advance(FRAME)
Shots.At = At
check(leftovers() == "" and last() == "Error", "erreur pendant la scène : tout est rendu : " .. leftovers())
clean()
vaultTo(1)
RENDER = false -- plus aucune image rendue
advance(3)
check(leftovers() == "" and last() == "Timeout", "images arrêtées : tout est rendu quand même : " .. leftovers())
RENDER = true

section("G. Protection et coups")
local function hits(player) -- un coup, au contact de la porte ; renvoie les PV perdus
	local model = coffre()
	local hp = model:GetAttribute("HP")
	fireAs(player, "HitWindow", model:GetAttribute("WindowId"))
	advance(0.25)
	return hp - model:GetAttribute("HP")
end
clean()
giveTool(BOB, "Bat")
moveTo(BOB, Vector3.new(625, 3, 0), EX)
vaultTo(2.3)
check(offPlace(coffre()) < 1e-3, "2,30 s : porte fermée, à portée de Bob")
check(hits(BOB) == 0, "un coup avant la fin : aucun dégât")
advance(2.9 - vaultAge())
check(hits(BOB) == 0 or vaultAge() > 3.1, "2,90 s : toujours aucun")
advance(3.2 - vaultAge())
check(hits(BOB) == 10, "après 2,95 s : le coup compte")
check(coffre():GetAttribute("MaxHP") == 2700000000, "PV max inchangés")
clean()
vaultTo(0.2)
check(safeOf(BOB), "client muet : protégé")
local from, ended = now() - vaultAge(), nil
while now() - from < 5 do
	advance(1 / 60)
	if ended == nil and not safeOf(BOB) then ended = now() - from end
end
check(ended ~= nil and ended >= 2.9 and ended <= 3.12, `… {ended} s, la durée de la scène, puis plus rien`)
for _, case in { { "porteur", alice("Carrying", "Item") }, { "en tuto", alice("TutorialStep", 3) }, { "voleur entré chez Bob", function() BUSY.IntruderOf = { BOB, ALICE } end }, { "poursuivi", function() BUSY.GuardChased = ALICE end } } do
	clean()
	case[2]()
	vaultTo(0.05)
	check(not safeOf(ALICE) and safeOf(BOB), `{case[1]} : jamais protégé`)
end
clean()
vaultTo(1)
moveTo(BOB, Vector3.new(-20, 3, 10))
advance(0.2)
check(not safeOf(BOB) and safeOf(ALICE), "Bob marche : la sienne tombe, pas celle d'Alice")
check(#serverModule("BatService").listeners == 1, "une seule écoute de la batte, camion et coffre ensemble")

section("H. Téléphone, ULTRA PERFORMANCE")
for _, case in { { "au toucher", function() INPUT.PreferredInput = Enum.PreferredInput.Touch end }, { "ULTRA PERFORMANCE", alice("UltraPerfMode", true) } } do
	clean()
	case[2]()
	vaultTo(2.6)
	local total = gold()
	check(total == 30 and EMITS[1].count == 16, `{case[1]} : 30 pièces d'or et 16 bouffées ({total})`)
	advance(3 - vaultAge())
	check(leftovers() == "" and offPlace(coffre()) < 1e-9, "… et tout finit pareil")
end

section("I. Camion et coffre")
clean()
call(3) -- camion lancé, puis coffre lancé par-dessus
advance(1.3)
check(Scene.IsPlaying() and currentTruck() ~= nil, "scène du camion en cours")
vaultTo(0.5)
check(Scene.IsPlaying() and last() == "Gone", "le coffre arrive (seul un admin le peut) : sa scène remplace celle du camion")
advance(3 - vaultAge())
check(leftovers() == "" and offPlace(coffre()) < 1e-9, "… tout est rendu : " .. leftovers())
Workspace:SetAttribute("TruckSpawnNow", "Leave")
flush()
clean()
call(2)
advance(1.2)
advance(3 - age())
check(Scene.IsPlaying() and ui("Scene.Banner").Visible, "après un coffre, la scène du camion garde ses textes")
advance(4.7 - age())
check(leftovers() == "", "… et rend tout : " .. leftovers())

section("J. Admin")
clean()
spawnVault()
check(FT.Stop() == true and noAttrs(), "STOP pendant l'annonce : attributs retirés")
advance(2)
check(coffre() == nil and FT.Stop() == false, "… il ne vient pas")
spawnVault()
check(select(1, FT.Force("Open")) == false and select(1, FT.Force("Seal")) == false, "pas encore arrivé : ni ouvert, ni refermé")
advance(1.2)
Workspace:FindFirstChild("FortuneVault"):Destroy() -- retiré par un autre code
advance(0.2)
check(noAttrs() and leftovers() == "", "coffre retiré par un autre : attributs et caméra rendus")

section("K. Repère sans zone, ou absent")
clean()
MARK:SetAttribute("Zone", nil)
vaultTo(0.5)
check(Workspace:GetAttribute("VaultZone") == 6 and coffre():GetAttribute("Zone") == 6, "repère sans attribut : la zone de la Config, 6")
clean()
MARK.Parent = nil
vaultTo(0.95)
local place = Workspace:GetAttribute("VaultPosition")
check(near(place.X, 690, 1e-3) and near(place.Z, 0, 1e-3) and Workspace:GetAttribute("VaultZone") == 6, `sans repère : la place calculée d'avant ({tostring(place)})`)
check(Scene.IsPlaying() and close(CAMERA.CFrame.Position, Vector3.new(630, place.Y + 6.5, -15), 1.5), "… et la scène y va")
MARK.Parent = MAP
clean()
check(WARNED == 1, `un seul avertissement du client, celui de la panne voulue ({WARNED})`)
