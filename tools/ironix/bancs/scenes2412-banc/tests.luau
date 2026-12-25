---------------------------------------------------------------- scenes2412 : les scénarios (voir run.sh)
-- Attentes en littéraux, lues dans la note et les données de Clément (repère de la parcelle : pivot au milieu, -Z vers la rue ; le
-- repère Shop est 23 studs devant le pivot, Pane 15,3 studs à droite et 2,95 devant Shop), jamais recalculées avec Stage.
local SHIFT = if COURT and SCENARIO ~= "courttrace" then -0.167 else 0.35 -- la scène part 0,35 s après le coup ; film court : l'impact est à 0,167 s

local cutscene, trap, night, guard, skills
local players = {}
local hitter, victim, bob
local WALK = 0 -- marche d'un joueur de ce profil
local function start()
	startServer()
	cutscene = SERVICES:FindFirstChild("CutsceneService") and serverModule("CutsceneService")
	trap, night, guard, skills = serverModule("LockTrapService"), serverModule("NightCycleService"), serverModule("GuardService"), serverModule("SkillTreeService")
	WindowService.GetPlotRegen = function()
		return 0
	end
	for index = 1, 6 do
		local data = newProfile()
		if index == SHOP then
			addItem(data, "v-soda", ITEM.Id, 1)
			addItem(data, "v-chips", ITEM.Id, 2)
		end
		players[index] = join(`J{index}`, data)
		assert(shopOf(players[index]):GetAttribute("PlotIndex") == index, "boutique attribuée")
		screens(players[index])
	end
	hitter, victim = players[SHOP], players[SHOP % 6 + 1]
	bob = players[(SHOP + 1) % 6 + 1]
	advance(0.5)
	local viewer = if VIEW == "Hitter" then hitter elseif VIEW == "Other" then bob else victim
	startClient(viewer)
	advance(1)
	WALK = walkSpeed(bob)
	assert(WALK > 10, "marche")
	return viewer
end

local function serverNow()
	return Workspace:GetServerTimeNow()
end
local function P(player, x, y, z)
	return refsOfShop(shopOf(player)).origin * Vector3.new(x, y, z)
end
local function inOwn(player)
	local p = refsOfShop(shopOf(player)).origin:PointToObjectSpace(rootOf(player).Position)
	return math.abs(p.X) < 32 and math.abs(p.Z) < 40
end
local function close(a, b, eps)
	return (a - b).Magnitude < (eps or 0.05)
end
local function sent(name, player)
	return remotes(name, function(e)
		return player == nil or e.to == player
	end)
end
local function swing(from, to)
	local a, b = rootOf(from).Position, rootOf(to).Position
	moveTo(from, a, Vector3.new(b.X - a.X, 0, b.Z - a.Z))
	local before = #ANIM_LOG
	to:SetAttribute("BatPush", nil)
	local stunned = to:GetAttribute("BatStun")
	fireAs(from, "SwingBat")
	flush()
	return to:GetAttribute("BatPush") ~= nil or (stunned == nil and to:GetAttribute("BatStun") ~= nil)
end
local function holdBat(player)
	local held = batOf(player) or giveBat(player)
	held.Parent = player.Character
end
-- L'objet du frappeur : combien d'exemplaires, chez qui, exposé ou porté.
local function countSoda()
	local owners, exposed, carried = 0, 0, 0
	for _, data in STORE do
		if data.Items["v-soda"] then
			owners += 1
		end
		for _, uid in data.Display do
			if uid == "v-soda" then
				exposed += 1
			end
		end
	end
	for _, player in Players:GetPlayers() do
		if CarryService.IsCarrying(player) then
			carried += 1
		end
	end
	return owners, exposed, carried
end
local function sodaHome(label)
	local owners, exposed, carried = countSoda()
	check(owners == 1 and exposed == 1 and carried == 0 and STORE[hitter.UserId].Display["1"] == "v-soda", `{label} : un seul exemplaire, exposé chez son propriétaire ({owners}, {exposed}, {carried})`)
	if hitter.Parent == Players then
		check(not DisplayService.IsHeld(hitter, "v-soda"), `{label} : sur son présentoir, plus tenu`)
	end
end

-- Le braquage jusqu'au coup : la victime entre, prend l'objet (sauf `empty`), le frappeur verrouille.
local function heist(options)
	options = options or {}
	local plot = shopOf(hitter)
	assert(breakDoor(victim, plot, 400), "porte cassée")
	moveTo(victim, P(hitter, 0, 3.3, 0))
	advance(0.3)
	if not options.empty then
		standBy(victim, plot, 1)
		fireAs(victim, "StealItem", SHOP, 1, "Begin")
		advance(1)
		fireAs(victim, "StealItem", SHOP, 1, "End")
		flush()
		assert(CarryService.IsCarrying(victim), "objet pris")
	end
	moveTo(victim, P(hitter, 0, 3.3, 4))
	moveTo(hitter, P(hitter, 0, 3.3, 0))
	holdBat(hitter)
	if options.third then
		moveTo(bob, P(hitter, 12, 3.3, 20))
	end
	advance(0.3)
	if not options.open then
		assert(skills.LockFor(hitter, 600), "verrou")
	end
	advance(options.wait or 1.8) -- l'écran de duel est passé
end
local T0 = 0
local function strike()
	T0 = serverNow() + SHIFT
	local landed = swing(hitter, victim)
	return landed
end
local function at(t)
	if T0 + t > serverNow() then
		advance(T0 + t - serverNow())
	end
end
-- Ce qui change normalement pendant un coup : objets portés ou reposés, attaches du ragdoll, outils.
local function noisy(thing)
	local node = thing
	while node do
		local name = node.Name
		if isDestroyed(node) or name == "UI_TheftAlert" or name == "CarryVisual" or name == "DisplayItems" or name == "GlassThrow" or name == "CarryDrops" or node.ClassName == "Tool" or name == "ActiveGuards" or string.find(name, "Prompt") or string.find(name, "BB_") then
			return true
		end
		node = node.Parent
	end
	return thing:IsA("Attachment") or thing:IsA("Constraint") or thing:IsA("Highlight") or thing:IsA("LinearVelocity")
end
local function overlay(viewer)
	return viewer.PlayerGui:FindFirstChild("CutsceneOverlay")
end
local function stage()
	return Workspace:FindFirstChild("_Cutscene")
end
local function people()
	local list = {}
	for _, child in stage():GetChildren() do
		if child.Name == "CutscenePerson" then
			table.insert(list, child)
		end
	end
	return list
end
local function actor(animation)
	for _, person in people() do
		local track = trackOf(person)
		if track and track.Name == animation then
			return person, track
		end
	end
	return nil, nil
end
local function playing()
	return clientModule("CutsceneController").GetState()
end
local function lastWarnings()
	local out = {}
	for _, line in LOG do
		if line.kind == "WARN" and (string.find(line.text, "utscene", 1, true) or string.find(line.text, "Scene", 1, true)) then
			table.insert(out, line.text)
		end
	end
	return table.concat(out, " | ")
end
-- Après la fin : plus rien de la scène chez ce joueur ni au serveur.
local function allBack(viewer, before, label)
	check(overlay(viewer) == nil and stage() == nil, `{label} : ni copies ni écran de la scène`)
	local diff = compare(before, photo(), noisy)
	check(diff == "", `{label} : caméra, champ, HUD, invites, porte, personnages rendus à l'identique ({diff})`)
	for _, player in { hitter, victim } do
		if player.Parent == Players and humanoidOf(player) then
			check(player:GetAttribute("CutsceneSafe") == nil and (cutscene == nil or cutscene.InScene(player) == nil), `{label} : {player.Name} n'est plus en scène`)
			check(walkSpeed(player) == WALK, `{label} : {player.Name} marche ({walkSpeed(player)})`)
		end
	end
end

local RUN = {}

---------------------------------------------------------------- le home run, du début à la fin
function RUN.homerun()
	local viewer = start()
	heist()
	local owners, _, carried = countSoda()
	check(owners == 1 and carried == 1 and DisplayService.IsHeld(hitter, "v-soda"), "avant le coup : un seul exemplaire, porté par le voleur")
	local before = photo()
	section(`coup, boutique {SHOP}, vu par {VIEW}`)
	check(strike() == true, "le coup porte")
	sodaHome("à l'instant du coup, avant même le départ de la scène")
	local h, v = sent("Cutscene", hitter), sent("Cutscene", victim)
	check(#h == 1 and #v == 1 and #sent("Cutscene") == 2, "un message à chacun des deux, personne d'autre")
	check(h[1].args[2] == "HomeRunHitter" and v[1].args[2] == "HomeRunVictim" and h[1].args[1] == v[1].args[1], "chacun sa vue, même numéro")
	check(h[1].args[3] == v[1].args[3] and near(h[1].args[3], T0, 1e-6), "même heure de départ pour les deux")
	check(h[1].args[9] == ITEM.Id and v[1].args[9] == ITEM.Id, "l'objet volé est montré")
	check(#sent("GlassThrow") > 0 and victim:GetAttribute("BatStun") == "Stun", "le coup normal a lieu : étourdi, projeté à travers une vitre")
	local street, home = false, false
	for _, stream in STREAMS do
		if stream.player == victim and stream.t >= now() - 0.01 then
			street = street or close(stream.position, Vector3.new(93, 0, -21), 8)
			home = home or close(stream.position, P(victim, 0, 0.3, -23), 0.1)
		end
	end
	check(street and home, "la rue de l'envol et sa boutique demandées avant le départ")

	section("avant la première image, rien n'est pris")
	at(-0.05)
	check(CAMERA.CameraType == "Enum.CameraType.Custom" and viewer.PlayerGui.UI_HUD.Enabled, "caméra et HUD encore au joueur")

	section("pendant")
	INPUT = Vector3.new(1, 0, 0) -- la touche reste enfoncée
	at(0.1)
	local places = { [hitter] = rootOf(hitter).Position }
	check(walkSpeed(hitter) == 0 and walkSpeed(victim) == 0, "tous deux immobiles pour le serveur")
	check(hitter:GetAttribute("CutsceneSafe") == true and victim:GetAttribute("CutsceneSafe") == true and bob:GetAttribute("CutsceneSafe") == nil, "tous deux protégés, pas les autres")
	if VIEW ~= "Other" then
		check(CAMERA.CameraType == "Enum.CameraType.Scriptable" and CAMERA:GetAttribute("UnboxFovBase") == 70, "caméra prise")
		local gui = viewer.PlayerGui
		check(not gui.UI_HUD.Enabled and not gui.UI_Hotbar.Enabled and not gui.UI_Notify.Enabled and gui.UI_Wanted.Enabled, "HUD caché, carte WANTED gardée")
		check(PROMPTS.Enabled == false, "invites cachées")
		viewer.Character.Humanoid.Jump = true
		advance(FRAME)
		check(rawget(viewer.Character.Humanoid, "_move").Magnitude == 0 and viewer.Character.Humanoid.Jump == false, "touches tenues : ni pas, ni demi-tour, ni saut")
		local hidden = true
		for _, player in Players:GetPlayers() do
			local character = player.Character
			hidden = hidden and character.Head.LocalTransparencyModifier == 1 and character.Head.face.Transparency == 1
				and character.UpperTorso.Aura.Transparency.Keypoints[1].Value == 1 and character.Head.BB_Name.Enabled == false
		end
		check(hidden, "vrais personnages cachés, visage, effets et nom compris")
		local pane = shopOf(hitter).Stage_1.Frame.Pane_FL
		check(shopOf(hitter).PlotDoor.Window.Leaf_L.Glass.LocalTransparencyModifier == 1 and shopOf(victim).PlotDoor.Window.Leaf_L.Glass.LocalTransparencyModifier == (if VIEW == "Victim" then 1 else 0), "portes cachées dans les boutiques de sa scène")
		check(pane.Transparency == 1 and stage().Pane_FL.Transparency == 0.65 and NOOB.Body.LocalTransparencyModifier == 1, "vitre remplacée par une copie, noob caché")
		check(shopOf(hitter).Stage_1.Frame.Pane_FR.Transparency == 0.65 and shopOf(bob).PlotDoor.Window.Leaf_L.Glass.LocalTransparencyModifier == 0, "les autres vitres et portes restent")
		at(1)
		local man, track = actor("HomeRunHitter")
		check(man and close(man.HumanoidRootPart.Position, P(hitter, -20.2, 3.3, -26.95)), "le frappeur à sa place dans la boutique")
		check(track and near(track.TimePosition, 1, 0.02) and track.Speed == 0, "son animation est à l'heure de la scène")
		check(man:FindFirstChild("Bat") ~= nil and man:FindFirstChildOfClass("Tool") == nil and man.Bat.Handle:FindFirstChildOfClass("Weld").Part0 == man.RightHand, "batte dans la main droite")
		local thief = actor(if VIEW == "Hitter" then "HomeRunThiefSeen" else "HomeRunVictim")
		check(thief and thief:FindFirstChild("Bat") == nil and thief:FindFirstChild("CarryVisual") == nil and thief.UpperTorso:FindFirstChild("Aura") == nil, "le voleur, sans batte, ni objet, ni effet")
		local whole = true
		for _, d in thief:GetDescendants() do
			whole = whole and not d:IsA("BallSocketConstraint") and (d.ClassName ~= "Motor6D" or d.Enabled == true)
		end
		check(whole and thief.HumanoidRootPart.Anchored and not thief.Head.Anchored, "copié en plein vol : articulations rallumées, racine seule ancrée")
		check(near(thief.Head.FaceScared.Transparency, 0, 0.01) and near(thief.Head.face.Transparency, 1, 0.01), "visage effrayé à 1 s")
		if VIEW == "Hitter" then
			check(close(CAMERA.CFrame.Position, P(hitter, -8.372, 4.759, -29.08), 0.06) and near(CAMERA.FieldOfView, 44.386, 0.02), "caméra de Clément à 1 s")
		end
		local soda = Workspace._Cutscene:FindFirstChild(ITEM.Asset)
		check(soda and near(soda.Can.Size.Y, 2.4, 0.01), "objet volé, 2,4 studs de haut")
		local lines = overlay(viewer).SpeedLines:GetChildren()
		check(#lines == 14 and lines[1].Rotation == -8 and not lines[1].Visible, "14 traits penchés de 8°, éteints")
		at(2.8)
		local shown = 0
		for _, line in lines do
			shown += if line.Visible then 1 else 0
		end
		check(shown > 0, `traits allumés au coup ({shown})`)
		at(3.45)
		check(stage():FindFirstChild("GlassFrost_Pane_FL") == nil, "vitre intacte à 3,45 s")
		at(3.65)
		check(stage():FindFirstChild("GlassFrost_Pane_FL") ~= nil and stage().Pane_FL.LocalTransparencyModifier == 1 and FRAGMENTS == 1, "vitre éclatée une fois, au passage du corps")
	end

	section("ni frappés, ni frappeurs, ni volés")
	at(4)
	check(close(rootOf(hitter).Position, places[hitter]), "touche tenue : le frappeur n'a pas bougé")
	holdBat(bob)
	moveTo(bob, P(hitter, 0, 3.3, -3))
	check(swing(bob, hitter) == false and swing(hitter, bob) == false, "Bob et le frappeur : aucun coup ne compte")
	moveTo(bob, P(bob, 0, 3.3, 0))
	check(PvPService.StealBlocked(bob, shopOf(hitter), 2) ~= nil and PvPService.StealBlocked(bob, shopOf(victim), 1) ~= nil and PvPService.StealBlocked(bob, shopOf(players[1 + (SHOP + 3) % 6]), 1) == nil, "rien ne se prend chez les deux, ailleurs oui")
	local unbox = serverModule("UnboxService")
	check(unbox.IsStealable(hitter, "x") == false and unbox.IsStealable(bob, "x") == true, "ni au sol")
	check(WindowService.CanBeHit(hitter, windowIdOf(shopOf(bob))) == false, "le frappeur ne casse pas de vitre")

	section("retour à la boutique")
	at(5.55)
	check(not inOwn(victim), "à 5,55 s : pas encore chez elle")
	if VIEW == "Hitter" then
		local star = Vector3.new(0, 0, 0)
		at(5.6)
		check(actor("HomeRunThiefSeen") == nil or actor("HomeRunThiefSeen").HumanoidRootPart.Position.Y > 1500, "à 5,6 s : le voleur a disparu dans le ciel")
	elseif VIEW == "Victim" then
		at(5.8)
		local view = overlay(viewer)
		check(view.Space.Visible and view.Stars.Visible and view.Stars.Image == "rbxassetid://11" and view.Space.FX_HomeRunPlanet ~= nil, "vue de l'espace devant les étoiles")
		at(6.5)
		check(close(view.Space.Camera.CFrame.Position, Vector3.new(120.294, 2405.878, -1490.469) / 20, 0.5), "caméra de l'espace au 1/20")
		local small = view.Space.WorldModel.CutscenePerson
		check(near(small.HumanoidRootPart.Size.Y, 0.5, 0.01) and trackOf(small).Name == "HomeRunSpace", "copie au quart")
		local p = view.Space.Camera.CFrame:PointToObjectSpace(small.HumanoidRootPart.Position)
		check(close(p, Vector3.new(-4.417 / 4, -2.351 / 4 + 0.75, -12.114 / 4), 0.05), "placée par rapport à la caméra")
	end
	at(7.8)
	check(inOwn(victim) and close(rootOf(victim).Position, P(victim, 0, 3, -27), 1), "avant 7,93 s : chez elle, à son point d'apparition")

	section("main rendue, puis fin")
	at(8.0)
	check(walkSpeed(hitter) == 0, "frappeur immobile à 8,0 s")
	at(8.15)
	check(walkSpeed(hitter) == WALK and hitter:GetAttribute("CutsceneSafe") == true, "8,07 s : le frappeur a la main, encore protégé")
	at(8.45)
	if VIEW == "Hitter" then
		check(stage() ~= nil and CAMERA.CameraType == "Enum.CameraType.Scriptable", "le film continue jusqu'à 8,52 s")
		INPUT = Vector3.zero
	end
	at(8.65)
	check(cutscene.InScene(hitter) == nil and hitter:GetAttribute("CutsceneSafe") == nil, "8,52 s : fini pour le frappeur")
	check(cutscene.InScene(victim) == "HomeRunVictim" and walkSpeed(victim) == 0, "la personne frappée, elle, continue")
	if VIEW == "Hitter" then
		check(playing().Last == "End" and CAMERA.CameraType == "Enum.CameraType.Custom", "scène finie, caméra rendue")
	end
	at(10.1)
	check(walkSpeed(victim) == 0, "immobile à 10,1 s")
	if VIEW == "Victim" then
		INPUT = Vector3.zero
		at(10.18)
		local crash = actor("HomeRunCrash")
		check(crash and close(crash.HumanoidRootPart.Position, P(victim, 0, 3.3, -23 - 8.3), 0.6) and victim.Character.Head.LocalTransparencyModifier == 1, "à 10,18 s : la copie, le vrai personnage encore caché")
		at(10.3)
		check(victim.Character.Head.LocalTransparencyModifier == 0 and victim.Character.Head.face.Transparency == 0, "main rendue : son vrai personnage se montre")
		check(close(rootOf(victim).Position, P(victim, 0, 3, -23 - 8.63), 0.7), "à la place de la copie")
		local offset = refsOfShop(shopOf(victim)).origin:PointToObjectSpace(CAMERA.CFrame.Position) - refsOfShop(shopOf(victim)).origin:PointToObjectSpace(rootOf(victim).Position)
		check(close(offset, Vector3.new(1.5, 2.2, 11.22), 0.1), `caméra derrière lui comme dans le film ({offset})`)
	end
	at(10.4)
	check(walkSpeed(victim) == WALK and victim:GetAttribute("CutsceneSafe") == true, "10,20 s : elle a la main")
	at(10.7)
	check(cutscene.InScene(victim) == nil, "10,53 s : fini pour elle aussi")
	INPUT = Vector3.zero
	at(13)
	allBack(viewer, before, "après la scène")
	sodaHome("après la scène")
	check(#serverCalls("CutsceneDone") == (if VIEW == "Other" then 0 else 1), "le client a dit la fin une fois")
	check(lastWarnings() == "", `aucun avertissement ({lastWarnings()})`)
	check(cutscene.InScene(bob) == nil and swing(bob, hitter) ~= nil, "Bob n'a rien vécu")
	if VIEW == "Other" then
		check(CAMERA.CameraType == "Enum.CameraType.Custom" and playing().Played == 0, "les autres joueurs voient le coup normal")
	end
end

---------------------------------------------------------------- arrêts et refus du home run
-- Chaque cas : ce qui arrive 2 s après le départ (ou avant le coup), et ce qui doit suivre.
local function during(label, event, expect)
	local viewer = start()
	heist()
	local before = photo()
	assert(strike(), "le coup porte")
	at(2)
	if VIEW ~= "Other" then
		check(stage() ~= nil and CAMERA.CameraType == "Enum.CameraType.Scriptable", `{label} : la scène joue à 2 s`)
	end
	event(viewer)
	advance(0.1)
	expect(viewer, before)
end

function RUN.nuit()
	during("nuit", function()
		assert(night.SkipTo("Night"), "nuit")
	end, function(viewer, before)
		check(#sent("CutsceneStop", hitter) == 1 and #sent("CutsceneStop", victim) == 1, "la nuit arrête les deux scènes")
		check(stage() == nil and CAMERA.CameraType == "Enum.CameraType.Custom" and playing().Last == "Night", "caméra rendue aussitôt")
		advance(1)
		check(inOwn(victim) and cutscene.InScene(victim) == nil and cutscene.InScene(hitter) == nil, "la personne frappée est chez elle, tous deux libres")
		allBack(viewer, before, "nuit")
		sodaHome("nuit")
	end)
end
function RUN.mort()
	during("mort", function()
		kill(victim)
	end, function(viewer, before)
		if VIEW == "Victim" then
			check(stage() == nil and CAMERA.CameraType == "Enum.CameraType.Custom" and playing().Last == "Dead", "arrêt à cette image")
		else
			check(stage() ~= nil, "le frappeur continue la sienne")
		end
		check(cutscene.InScene(victim) == nil and cutscene.InScene(hitter) == "HomeRunHitter", "elle n'est plus en scène, lui oui")
		spawnCharacter(victim, Vector3.new(0, 3, 0))
		advance(0.5)
		check(inOwn(victim) and walkSpeed(victim) == WALK, "réapparue chez elle, libre")
		at(9)
		check(cutscene.InScene(hitter) == nil and walkSpeed(hitter) == WALK and stage() == nil, "le frappeur finit à son heure")
		sodaHome("mort")
	end)
end
function RUN.mortfrappeur()
	during("mort du frappeur", function()
		kill(hitter)
	end, function(viewer)
		check(if VIEW == "Hitter" then stage() == nil and playing().Last == "Dead" else stage() ~= nil, "le mort s'arrête, l'autre continue")
		at(7)
		check(inOwn(victim), "elle rentre chez elle")
		at(11)
		check(cutscene.InScene(victim) == nil and walkSpeed(victim) == WALK and stage() == nil, "elle finit à son heure")
		sodaHome("mort du frappeur")
	end)
end
function RUN.depart()
	local gone = nil
	during("départ", function()
		gone = if VIEW == "Hitter" then victim else hitter
		leave(gone)
	end, function(viewer)
		check(stage() ~= nil and CAMERA.CameraType == "Enum.CameraType.Scriptable", "celui qui reste garde sa scène, avec les copies")
		at(3.7)
		check(stage() ~= nil and #people() == 2, "les deux copies sont là")
		at(if VIEW == "Hitter" then 8.7 else 10.7)
		check(stage() == nil and playing().Last == "End" and walkSpeed(viewer) == WALK and cutscene.InScene(viewer) == nil, "sa scène va au bout, il est libre")
		if VIEW == "Victim" then
			check(inOwn(victim), "elle est chez elle")
		end
		local owners = countSoda()
		check(owners == 1 and STORE[hitter.UserId].Items["v-soda"] ~= nil and STORE[hitter.UserId].Display["1"] == "v-soda", "l'objet est toujours à son propriétaire, une seule fois")
	end)
end
function RUN.camera()
	during("autre scène", function()
		CAMERA.CFrame = CFrame.new(500, 50, 500)
		CAMERA.FieldOfView = 33
	end, function(viewer)
		check(stage() == nil and playing().Last == "Camera" and CAMERA.CameraType == "Enum.CameraType.Scriptable", "une autre scène prend la caméra : la nôtre s'arrête et la lui laisse")
		check(cutscene.InScene(viewer) == nil and walkSpeed(viewer) == WALK, "libre tout de suite")
		check(viewer.PlayerGui.UI_HUD.Enabled and PROMPTS.Enabled and viewer.Character.Head.LocalTransparencyModifier == 0, "HUD, invites et personnages rendus")
		sodaHome("autre scène")
	end)
end
function RUN.caisse()
	during("caisse", function(viewer)
		viewer:SetAttribute("RevealProtected", true)
	end, function(viewer, before)
		check(playing().Last == "Unbox", "une caisse s'ouvre : arrêt")
		check(CAMERA.CameraType == "Enum.CameraType.Custom" and CAMERA.FieldOfView == 70, "caméra rendue avant qu'elle la prenne")
		check(cutscene.InScene(viewer) == nil and walkSpeed(viewer) == WALK, "libre")
	end)
end
function RUN.erreur()
	during("erreur", function()
		clientModule("CutsceneController")
		requireModule(CONTROLLERS.Cutscene.Cast, "client").Pose = function()
			error("cassé par le banc")
		end
	end, function(viewer, before)
		check(playing().Last == "Error" and lastWarnings() ~= "", "erreur : arrêt, dite dans la sortie")
		check(cutscene.InScene(viewer) == nil and walkSpeed(viewer) == WALK, "libre tout de suite")
		at(12)
		allBack(viewer, before, "erreur")
		check(inOwn(victim) == (VIEW ~= "Victim"), "la suite d'aujourd'hui : frappée, elle reste dehors ; si son client joue, elle rentre")
		sodaHome("erreur")
	end)
end
-- Le client ne répond plus (aucune image) : le serveur finit seul.
function RUN.muet()
	during("images arrêtées", function()
		renderStep = nil
		for name in BINDS do
			BINDS[name].fn = function() end
		end
	end, function(viewer)
		at(12)
		check(cutscene.InScene(hitter) == nil and cutscene.InScene(victim) == nil and walkSpeed(hitter) == WALK and walkSpeed(victim) == WALK and inOwn(victim), "le serveur finit seul à la durée prévue")
		check(stage() == nil and CAMERA.CameraType == "Enum.CameraType.Custom" and overlay(viewer) == nil, "le client rend tout quand même")
		sodaHome("images arrêtées")
	end)
end

-- Pas de scène : le coup d'aujourd'hui.
local function noScene(label, options, prepare, after)
	local viewer = start()
	heist(options)
	if prepare then
		prepare(viewer)
	end
	local count = #sent("Cutscene")
	local before = photo()
	local landed = strike()
	advance(1)
	check(#sent("Cutscene") == count and stage() == nil, `{label} : pas de scène`)
	check(cutscene.InScene(hitter) == nil and cutscene.InScene(victim) == nil and hitter:GetAttribute("CutsceneSafe") == nil and walkSpeed(hitter) == WALK, `{label} : personne n'est en scène`)
	at(9)
	check(not inOwn(victim) or options and options.home, `{label} : pas ramenée chez elle`)
	check(CAMERA.CameraType == "Enum.CameraType.Custom" and lastWarnings() == "", `{label} : ni caméra, ni avertissement ({lastWarnings()})`)
	if after then
		after(viewer, landed)
	end
end
function RUN.absents()
	noScene("un modèle absent", nil, function()
		CUTSCENES.FX_HomeRunClouds:Destroy()
	end, function(_, landed)
		check(landed, "le coup porte")
		sodaHome("modèle absent")
	end)
end
function RUN.sansanimation()
	noScene("une animation absente", nil, function()
		PLAYER_ANIMS.HomeRunCrash:Destroy()
	end)
end
function RUN.renfort()
	noScene("un autre intrus encore dedans", { third = true })
	section("puis le dernier")
	moveTo(hitter, P(hitter, 12, 3.3, 16))
	T0 = serverNow() + SHIFT
	victim, bob = bob, victim
	check(swing(hitter, victim) == true and #sent("Cutscene", victim) == 1 and #sent("Cutscene", hitter) == 1, "le dernier intrus : la scène part")
	at(8)
	check(inOwn(victim), "et le ramène chez lui")
end
function RUN.ouvert()
	noScene("boutique pas verrouillée", { open = true })
end
function RUN.deverrouille()
	noScene("verrou fini, lui encore dedans", nil, function()
		shopOf(hitter):SetAttribute("LockedUntil", nil)
		advance(0.1)
		assert(trap.GetState(victim) ~= nil, "encore dedans")
	end)
end
function RUN.autrescene()
	noScene("le frappeur regarde la scène du camion", nil, function()
		hitter:SetAttribute("TruckSceneSafe", true)
	end)
end
function RUN.duel()
	local viewer = start()
	heist({ wait = 0.6 })
	check(trap.InDuel(hitter) and strike() == false and #sent("Cutscene") == 0, "écran de duel ouvert : ni coup, ni scène")
end
function RUN.tuto()
	noScene("tuto de l'un des deux", nil, function()
		TUTO[hitter] = true
	end)
end
function RUN.portee()
	noScene("il porte l'objet d'une autre boutique", { empty = true }, function()
		assert(CarryService.StartCarry(victim, { Kind = "NPCItem", ItemId = ITEM.Id, Rarity = "Common", Zone = 1, StoreId = "S", SlotId = "S/01", Luck = 1 }), "porté")
	end, function()
		check(CarryService.IsCarrying(victim), "il le garde, comme aujourd'hui")
	end)
end
function RUN.nuitavant()
	noScene("la nuit", nil, function()
		assert(night.SkipTo("Night"), "nuit")
		advance(0.2)
	end)
end
function RUN.vide()
	local viewer = start()
	heist({ empty = true })
	check(strike() and #sent("Cutscene") == 2 and sent("Cutscene", victim)[1].args[9] == nil, "intrus les mains vides : la scène part, sans objet")
	at(4)
	check(stage() ~= nil and stage():FindFirstChild(ITEM.Asset) == nil, "aucun objet montré")
	at(12)
	check(stage() == nil and lastWarnings() == "", "jusqu'au bout")
end
function RUN.reduits()
	local viewer = start()
	heist()
	local reduced = if VIEW == "Hitter" then hitter else victim
	if REDUCED == "client" then
		GUI_SERVICE.ReducedMotionEnabled = true
	else
		reduced:SetAttribute("VfxEnabled", false)
	end
	local before = photo()
	assert(strike(), "le coup porte")
	advance(0.2)
	check(#sent("Cutscene", reduced) == (if REDUCED == "client" then 1 else 0) and #sent("Cutscene", if reduced == hitter then victim else hitter) == 1, "effets réduits : pas de scène pour lui, l'autre a la sienne")
	check(stage() == nil and CAMERA.CameraType == "Enum.CameraType.Custom", "sa caméra n'est pas touchée")
	if reduced == hitter then
		check(cutscene.InScene(hitter) == nil and walkSpeed(hitter) == WALK, "il garde la main")
	else
		at(1)
		check(not inOwn(victim) and walkSpeed(victim) == 0, "encore au sol, immobile")
		at(3.2)
		check(inOwn(victim) and cutscene.InScene(victim) == nil and walkSpeed(victim) == WALK, "relevée, chez elle, libre")
	end
	at(12)
	allBack(viewer, before, "effets réduits")
	sodaHome("effets réduits")
end
function RUN.lent()
	TRACK_LENGTH.HomeRunCrash = 0 -- animation jamais arrivée chez ce joueur
	TRACK_LENGTH.HomeRunHitter = 0
	local viewer = start()
	heist()
	assert(strike(), "le coup porte")
	at(0.9)
	check(CAMERA.CameraType == "Enum.CameraType.Custom" and viewer.PlayerGui.UI_HUD.Enabled, "animation pas chargée : rien n'est pris")
	at(1.2)
	check(playing().Last == "Late" and stage() == nil and cutscene.InScene(viewer) == nil and walkSpeed(viewer) == (if VIEW == "Victim" then 0 else WALK), "au bout d'une seconde : le jeu d'aujourd'hui")
	at(3)
	check(walkSpeed(viewer) == WALK, "libre une fois l'étourdissement du coup passé")
end

---------------------------------------------------------------- la police
local SPOTS = { { 80, 34, 180 }, { 230, 34, 180 }, { 425, 35, 180 }, { 578, -28, 0 }, { 875, -35, 0 }, { 1109, 34, 180 }, { 1366, 34, 180 }, { 1639, 34, 180 }, { 1926, 34, 180 }, { 2230, 34, 180 }, { 2548, 34, 180 }, { 2880, 34, 180 } }
-- Le policier de WitnessService (mêmes champs) attrape `victim` en `x`.
local function arrest(x, label)
	moveTo(victim, Vector3.new(x, 3, 5))
	advance(0.2)
	local count, catches = #sent("Cutscene", victim), #sent("CatchScene", victim)
	local model = guard.StartDriverChase({
		Template = POLICE, Name = "NPC_Police_Z1", Target = victim, Spawn = CFrame.new(x - 12, 0, 5), Zone = 1, SpeedMultiplier = 0, MinSpeed = 30,
		Keeps = function() return true end, CaughtMessage = "Busted!", Label = "policier", Tired = true, GiveUpReason = "trop longue",
		SendHome = night.SendHome, Police = true,
	})
	assert(model, "policier parti")
	local waited = 0
	while #sent("Cutscene", victim) == count and #sent("CatchScene", victim) == catches and waited < 12 do
		advance(FRAME)
		waited += FRAME
	end
	assert(waited < 12, label)
	local all = sent("Cutscene", victim)
	T0 = if #all > count then all[#all].args[3] else serverNow()
	return #sent("Cutscene", victim) > count, #sent("CatchScene", victim) > catches
end
local function fallenItems()
	local n = 0
	local drops = Workspace:FindFirstChild("CarryDrops")
	for _, d in if drops then drops:GetChildren() else {} do
		n += 1
	end
	return n
end
local NPC_ITEM = { Kind = "NPCItem", ItemId = ITEM.Id, Rarity = "Common", Zone = 1, StoreId = "S", SlotId = "S/01", Luck = 1 }
function RUN.police()
	local viewer = start()
	local before
	for zone, spot in SPOTS do
		if ZONES and not string.find(ZONES, `,{zone},`, 1, true) then
			continue
		end
		section(`zone {zone}`)
		advance(6) -- le policier d'avant est parti
		local dropped = fallenItems()
		if zone == 2 then
			moveTo(victim, Vector3.new(spot[1], 3, 5))
			assert(CarryService.StartCarry(victim, table.clone(NPC_ITEM)), "porte un objet")
		end
		before = photo()
		local x = ({ 60, 170, 400, 600, 800, 1050, 1300, 1600, 1850, 2150, 2450, 2800 })[zone]
		local scene, today = arrest(x, `attrapé en zone {zone}`)
		check(scene and not today, "la scène remplace l'écran de capture d'aujourd'hui")
		if zone == 2 then
			check(not CarryService.IsCarrying(victim) and fallenItems() == dropped + 1, "l'objet porté est tombé une fois, comme aujourd'hui")
		end
		local args = sent("Cutscene", victim)[#sent("Cutscene", victim)].args
		check(args[2] == "Police" and args[3] - serverNow() > 0.31 and args[3] - serverNow() < 0.351 and args[4] == 0, "une vue, une heure de départ")
		check(close(args[5], Vector3.new(spot[1], 0, spot[2]), 0.01) and math.abs(math.cos(math.rad(args[6])) - math.cos(math.rad(spot[3]))) < 1e-6, "la place de Clément pour cette zone")
		local asked = 0
		for _, stream in STREAMS do
			if stream.t >= now() - 0.05 and (close(stream.position, Vector3.new(spot[1], 0, spot[2]), 0.1) or close(stream.position, P(victim, 0, 0.3, -23), 0.1)) then
				asked += 1
			end
		end
		check(asked == 2, "sa place et sa boutique demandées avant le départ")
		INPUT = Vector3.new(0, 0, 1)
		at(1)
		local held = rootOf(victim).Position
		check(CAMERA.CameraType == "Enum.CameraType.Scriptable" and stage() ~= nil and walkSpeed(victim) == 0, "la scène joue, il est immobile")
		local cop, track = actor("PoliceCatchScene")
		check(cop and cop:FindFirstChild("Animations") == nil and near(track.TimePosition, 1, 0.02), "copie du policier, à l'heure")
		local shown = true
		for _, model in Workspace.ActiveGuards:GetChildren() do
			shown = shown and model.HumanoidRootPart.LocalTransparencyModifier == 1
		end
		check(shown, "les vrais vigiles et policiers sont cachés")
		at(3.5)
		local turn = CFrame.new(spot[1], 0, spot[2]) * CFrame.Angles(0, math.rad(spot[3]), 0)
		local man = actor("PoliceCaught")
		check(man and close(man.HumanoidRootPart.Position, turn * Vector3.new(4.002, 3.6, -0.07), 0.06), "le joueur à sa place dans la rue")
		check(close(stage().FX_CatchCage.Core.Position, turn * Vector3.new(6.4, 0.007, 0.3), 0.05), "la cage est tombée")
		local gate = stage().FX_CatchCage.Core.CFrame:ToObjectSpace(stage().FX_CatchCage.Door.Core.CFrame)
		check(close(gate.Position, Vector3.new(-3, 0, -3.5), 0.01) and near(select(2, gate:ToOrientation()), math.rad(-105), 0.01), "sa porte ouverte de 105° autour de son gond")
		check(close(CAMERA.CFrame.Position, turn * Vector3.new(4.301, 3.003, 13.599), 0.05) and near(CAMERA.FieldOfView, 46.002, 0.02), "caméra de Clément")
		check(close(rootOf(victim).Position, held), "touche tenue : pas bougé")
		check(swing(bob, victim) == false and not inOwn(victim), "pas encore renvoyé")
		at(4.5)
		check(not inOwn(victim), "à 4,5 s : toujours dans la rue")
		at(5.2)
		check(inOwn(victim), "à 4,55 s : ramené dans sa boutique")
		at(6)
		check(close(stage().FX_CatchCage.Core.Position, P(victim, 3.22, 0.302, -23), 0.05), "la cage est dans sa boutique")
		check(actor("PoliceHome") ~= nil and shopOf(victim).PlotDoor.Window.Leaf_L.Glass.LocalTransparencyModifier == 1, "il en sort, porte cachée")
		INPUT = Vector3.zero
		at(6.7)
		check(walkSpeed(victim) == 0 and victim.Character.Head.LocalTransparencyModifier == 1, "immobile à 6,7 s")
		at(6.85)
		check(walkSpeed(victim) == WALK and victim.Character.Head.LocalTransparencyModifier == 0 and close(rootOf(victim).Position, P(victim, 0, 3.3, -23 - 8.95), 0.8), "6,73 s : il a la main, là où était la copie")
		at(7.8)
		check(cutscene.InScene(victim) == nil and stage() == nil and playing().Last == "End" and CAMERA.CameraType == "Enum.CameraType.Custom", "7,65 s : fini")
		at(9)
		allBack(viewer, before, `zone {zone}`)
	end
	check(#sent("CatchScene") == 0 and lastWarnings() == "", `aucun avertissement ({lastWarnings()})`)
end
-- La scène ne peut pas se jouer : l'arrestation d'aujourd'hui (écran de capture, puis sa boutique 0,6 s plus tard).
local function todayArrest(label, prepare, viaClient)
	start()
	if prepare then
		prepare()
	end
	local scene, today = arrest(600, label)
	check(scene == (viaClient == true), if viaClient then `{label} : le serveur l'a proposée` else `{label} : pas de scène`)
	if viaClient then
		at(if viaClient == "late" then 1.2 else 0.1)
	end
	check(#sent("CatchScene", victim) == 1 and sent("CatchScene", victim)[1].args[3] == 0.6, `{label} : l'écran de capture d'aujourd'hui, renvoi dans 0,6 s`)
	check((victim:GetAttribute("CutsceneSafe") == true) == (viaClient == true) and stage() == nil, `{label} : pas de film ; refusé par le client, protégé jusqu'à sa boutique`)
	advance(1.2)
	check(inOwn(victim) and CAMERA.CameraType == "Enum.CameraType.Custom", `{label} : dans sa boutique, comme aujourd'hui`)
	check(cutscene.InScene(victim) == nil and victim:GetAttribute("CutsceneSafe") == nil, `{label} : plus rien de la scène`)
	advance(3)
	check(walkSpeed(victim) == WALK, `{label} : libre`)
end
function RUN.policeabsente()
	todayArrest("cage absente", function()
		CUTSCENES.FX_CatchCage:Destroy()
	end)
end
function RUN.policenuit()
	todayArrest("la nuit", function()
		assert(night.SkipTo("Night"), "nuit")
	end)
end
function RUN.policereduite()
	todayArrest("VISUAL EFFECTS OFF", function()
		victim:SetAttribute("VfxEnabled", false)
	end)
end
function RUN.policemouvement()
	GUI_SERVICE.ReducedMotionEnabled = true
	todayArrest("« Réduire les mouvements »", nil, true)
end
function RUN.policetuto()
	todayArrest("dans le tuto", function()
		TUTO[victim] = true
	end)
end
-- La rue n'est pas là chez lui : devant Mini Mart ; Mini Mart non plus : l'arrestation d'aujourd'hui.
function RUN.policerue()
	start()
	local scene = arrest(1050, "attrapé en zone 6")
	assert(scene, "scène")
	STREET[6].CanQuery = false
	at(3.5)
	check(stage() ~= nil and close(actor("PoliceCaught").HumanoidRootPart.Position, CFrame.new(80, 0, 28) * CFrame.Angles(0, math.pi, 0) * Vector3.new(4.002, 3.6, -0.07), 0.6), "rue pas chargée : devant Mini Mart")
	at(12)
	advance(4)
	Workspace:SetAttribute("TruckZone", 1)
	Workspace:SetAttribute("TruckEndsAt", serverNow() + 60)
	STREET[6].CanQuery = true
	assert(arrest(1050, "attrapé en zone 6"), "scène")
	STREET[6].CanQuery = false
	at(3.5)
	check(stage() ~= nil and close(actor("PoliceCaught").HumanoidRootPart.Position, CFrame.new(80, 0, 34) * CFrame.Angles(0, math.pi, 0) * Vector3.new(4.002, 3.6, -0.07), 0.6), "camion garé en zone 1 : la place de la zone 1")
	at(12)
	advance(4)
	STREET[6].CanQuery = true
	local before = #sent("CatchScene", victim)
	assert(arrest(1050, "attrapé en zone 6"), "scène")
	STREET[6].CanQuery, STREET[1].CanQuery = false, false
	at(0.1)
	check(playing().Last == "Street" and #sent("CatchScene", victim) == before + 1, "ni l'une ni l'autre : l'arrestation d'aujourd'hui")
	advance(1.2)
	check(inOwn(victim), "et sa boutique")
end
local function policeStop(label, event, expect)
	local viewer = start()
	local before = photo()
	assert(arrest(600, label), "scène")
	at(2)
	assert(stage(), "la scène joue")
	event()
	advance(0.1)
	expect(viewer, before)
end
function RUN.policestopnuit()
	policeStop("nuit", function()
		assert(night.SkipTo("Night"), "nuit")
	end, function(viewer, before)
		check(stage() == nil and CAMERA.CameraType == "Enum.CameraType.Custom" and playing().Last == "Night", "la nuit arrête la scène")
		advance(1)
		check(inOwn(victim) and cutscene.InScene(victim) == nil, "dans sa boutique, libre")
		advance(5)
		allBack(viewer, before, "nuit")
	end)
end
function RUN.policemort()
	policeStop("mort", function()
		kill(victim)
	end, function()
		check(stage() == nil and playing().Last == "Dead" and cutscene.InScene(victim) == nil, "mort : arrêt")
		spawnCharacter(victim, Vector3.new(0, 3, 0))
		advance(0.5)
		check(inOwn(victim) and walkSpeed(victim) == WALK, "réapparu chez lui")
		at(6)
		check(inOwn(victim) and #sent("CatchScene") == 0, "rien d'autre ne lui arrive")
	end)
end
function RUN.policeerreur()
	policeStop("erreur", function()
		requireModule(CONTROLLERS.Cutscene.Cast, "client").Place = function()
			error("cassé par le banc")
		end
	end, function()
		at(2.6) -- la cage arrive
		check(playing().Last == "Error" and CAMERA.CameraType == "Enum.CameraType.Custom", "erreur : arrêt")
		advance(1)
		check(inOwn(victim) and cutscene.InScene(victim) == nil and walkSpeed(victim) == WALK, "renvoyé dans sa boutique, comme aujourd'hui")
	end)
end
-- Client modifié (les invites sont cachées, pas les remotes) : rien n'arrive dans ses mains tant que la scène n'est pas finie, retour
-- à la boutique compris (SendHome attend jusqu'à 2 s le chargement, après avoir vidé ses mains).
local function dropNear(player)
	for _, model in CollectionService:GetTagged("BoxDrop") do
		return model
	end
	local folder = Workspace:FindFirstChild("CarryDrops")
	return if folder then folder:GetChildren()[1] else nil
end
local function profileOf(player)
	local count = 0
	for _ in DataService.Get(player).Items do
		count += 1
	end
	return count
end
function RUN.ramasse()
	start()
	moveTo(victim, Vector3.new(600, 3, 5))
	assert(CarryService.StartCarry(victim, table.clone(NPC_ITEM)), "porte un objet")
	assert(arrest(600, "attrapé"), "scène")
	local drop = dropNear(victim)
	local id = if drop then drop:GetAttribute("DropId") else nil
	assert(id and CarryService.GetDrop(id), "objet au sol")
	local items = profileOf(victim)
	STREAM_WAIT = 1.5
	at(4.3)
	fireAs(victim, "GrabDropped", id, "Begin")
	at(4.9) -- pendant l'attente de SendHome, mains déjà vidées
	check(not inOwn(victim), "SendHome attend encore")
	fireAs(victim, "GrabDropped", id, "End")
	flush()
	check(not CarryService.IsCarrying(victim) and CarryService.GetDrop(id) ~= nil, "objet au sol, prise finie pendant l'attente : refusée, il reste au sol")
	check(CarryService.StartCarry(victim, table.clone(NPC_ITEM)) == false, "aucune autre prise ne passe (rayon, camion, présentoir : la même porte)")
	at(6.6)
	check(inOwn(victim) and not CarryService.IsCarrying(victim), "il arrive chez lui les mains vides")
	at(9)
	check(profileOf(victim) == items and CarryService.GetDrop(id) ~= nil, "inventaire inchangé, l'objet attend toujours dans la rue")
	STREAM_WAIT = 0.2
	check(cutscene.InScene(victim) == nil and CarryService.StartCarry(victim, table.clone(NPC_ITEM)) == true, "la scène finie, il porte de nouveau")
end
-- Le même, quand le client refuse la scène au dernier moment : l'arrestation d'aujourd'hui, sans trou non plus.
function RUN.ramassetard()
	start()
	moveTo(victim, Vector3.new(600, 3, 5))
	assert(CarryService.StartCarry(victim, table.clone(NPC_ITEM)), "porte un objet")
	assert(arrest(600, "attrapé"), "scène")
	local id = dropNear(victim):GetAttribute("DropId")
	STREAM_WAIT = 1.9
	at(0.95)
	fireAs(victim, "CutsceneDone", sent("Cutscene", victim)[1].args[1], "Late")
	at(1.8)
	fireAs(victim, "GrabDropped", id, "Begin")
	at(2.4)
	fireAs(victim, "GrabDropped", id, "End")
	flush()
	check(not CarryService.IsCarrying(victim), "retour en cours : refusée")
	at(5)
	check(inOwn(victim) and not CarryService.IsCarrying(victim) and #sent("CatchScene", victim) == 1, "chez lui les mains vides, après l'écran de capture d'aujourd'hui")
	advance(1)
	check(cutscene.InScene(victim) == nil and walkSpeed(victim) == WALK, "libre")
end
-- La fenêtre de l'anti-triche ne s'ouvre que pour qui a été ramené et voit sa scène jusqu'au bout.
local function allowed(player)
	local count = 0
	for _, entry in serverModule("AntiCheatService").allows do
		if entry.player == player and string.find(entry.reason, "CutsceneService", 1, true) then
			count += 1
		end
	end
	return count
end
function RUN.fenetre()
	start()
	heist()
	assert(strike(), "le coup porte")
	at(12)
	check(allowed(hitter) == 0, "le frappeur, jamais déplacé : aucune fenêtre")
	check(allowed(victim) == 1, "la personne ramenée chez elle : une fenêtre, à la main rendue")
end
function RUN.fenetreerreur()
	start()
	heist()
	assert(strike(), "le coup porte")
	at(1)
	for _, player in { hitter, victim } do
		fireAs(player, "CutsceneDone", sent("Cutscene", player)[1].args[1], "Error")
	end
	at(12)
	check(allowed(hitter) == 0 and allowed(victim) == 0, "CutsceneDone(« Error ») : aucune fenêtre")
end
function RUN.fenetrecoupee()
	start()
	assert(arrest(600, "attrapé"), "scène")
	STREAM_WAIT = 2.5 -- chargement lent : le retour finit après l'heure de la main rendue
	at(4.7)
	fireAs(victim, "CutsceneDone", sent("Cutscene", victim)[1].args[1], "Error")
	at(6.9)
	check(cutscene.InScene(victim) == "Police" and not inOwn(victim), "coupée pendant le retour : protégé jusqu'au bout")
	at(8)
	check(allowed(victim) == 0 and inOwn(victim) and cutscene.InScene(victim) == nil, "ramené, libre, aucune fenêtre")
end
-- Une erreur chez un joueur n'empêche pas l'arrêt des autres.
function RUN.arretabime()
	start()
	heist()
	assert(strike(), "le coup porte")
	at(2)
	local stats = serverModule("StatsService")
	local set, failed = stats.SetSpeedModifier, false
	stats.SetSpeedModifier = function(player, ...)
		if player == hitter and not failed then
			failed = true
			error("cassé par le banc")
		end
		return set(player, ...)
	end
	assert(night.SkipTo("Night"), "nuit")
	advance(1.5)
	stats.SetSpeedModifier = set
	check(failed and cutscene.InScene(victim) == nil and inOwn(victim) and #sent("CutsceneStop", victim) == 1, "l'autre est arrêtée et ramenée chez elle")
	check(cutscene.InScene(hitter) == nil and #sent("CutsceneStop", hitter) == 1, "le frappeur aussi est arrêté")
end
-- Un second policier lancé pendant la scène : il attend, il n'attrape pas.
function RUN.policedouble()
	start()
	assert(arrest(600, "attrapé"), "scène")
	at(2)
	local catches = #ANIM_LOG
	local model = guard.StartDriverChase({
		Template = POLICE, Name = "NPC_Police_Z1", Target = victim, Spawn = CFrame.new(rootOf(victim).Position + Vector3.new(14, -3, 0)), Zone = 1, SpeedMultiplier = 0, MinSpeed = 60,
		Keeps = function() return true end, CaughtMessage = "Busted!", Label = "policier", Tired = true, GiveUpReason = "trop longue",
		SendHome = night.SendHome, Police = true,
	})
	assert(model, "second policier parti")
	at(4.4)
	local caught = 0
	for index = catches + 1, #ANIM_LOG do
		caught += if ANIM_LOG[index].name == "Catch" then 1 else 0
	end
	check(caught == 0 and #sent("Cutscene", victim) == 1 and #sent("CatchScene", victim) == 0, "pas attrapé une seconde fois pendant sa scène")
	at(8)
	check(inOwn(victim) and cutscene.InScene(victim) == nil, "chez lui à la fin")
end
function RUN.policedepart()
	policeStop("départ", function()
		leave(victim)
	end, function()
		at(9)
		check(cutscene.InScene(victim) == nil and FAILS == 0, "il part : rien ne reste, aucune erreur")
	end)
end

---------------------------------------------------------------- L-1050 point 3 : au vrai endroit, dernier voleur seulement
-- Attentes en littéraux. Dans le film de Clément, la personne frappée est en (−20,5 ; −31,22) de la parcelle : ici, la même image
-- décalée jusqu'à l'endroit du coup. À 1 s, la caméra du frappeur est 12,13 studs à droite d'elle et 2,14 derrière, à 4,76 de haut.
-- Le voleur a pris l'objet (sauf `empty`), boutique ouverte, sans verrou ; lui en (x, z) de la boutique, le frappeur 4 studs derrière.
local function robbed(x, z, options)
	options = options or {}
	heist({ open = true, empty = options.empty, wait = 0.1 })
	moveTo(victim, P(hitter, x, 3.3, z))
	moveTo(hitter, P(hitter, x, 3.3, z + 4))
	advance(0.3)
end
local function freed(viewer, label)
	check(stage() == nil and overlay(viewer) == nil and CAMERA.CameraType == "Enum.CameraType.Custom" and CAMERA.FieldOfView == 70 and viewer.PlayerGui.UI_HUD.Enabled and PROMPTS.Enabled, `{label} : caméra, HUD et invites rendus`)
	for _, player in { hitter, victim } do
		check(player:GetAttribute("CutsceneSafe") == nil and cutscene.InScene(player) == nil and walkSpeed(player) == WALK, `{label} : {player.Name} libre`)
	end
	check(lastWarnings() == "", `{label} : aucun avertissement ({lastWarnings()})`)
end
local function told(player, text)
	for _, e in sent("Notify", player) do
		if string.find(tostring(e.args[1]), text, 1, true) then
			return true
		end
	end
	return false
end
local THIEF = { Hitter = "HomeRunThiefSeen", Victim = "HomeRunVictim" }
function RUN.reeldedans()
	local viewer = start()
	robbed(20, -10)
	local place = rootOf(victim).Position
	check(strike() == true, "le coup porte")
	sodaHome("à l'instant du coup")
	check(#sent("Cutscene", hitter) == 1 and #sent("Cutscene", victim) == 1 and #sent("Cutscene") == 2, "boutique pas verrouillée, dernier voleur : la scène part")
	check(#sent("GlassThrow") == 0, "il ne traverse aucune vitre avant la scène")
	at(0.3)
	check(close(rootOf(victim).Position, place), "il est resté où il a été frappé")
	check(CarryService.StartCarry(victim, table.clone(NPC_ITEM)) == false, "rien n'arrive dans ses mains pendant la scène")
	check(PvPService.StealBlocked(bob, shopOf(hitter), 2) ~= nil, "rien ne se prend chez le frappeur, porte cassée")
	at(1)
	if VIEW == "Hitter" then
		check(close(CAMERA.CFrame.Position, P(hitter, 32.128, 4.759, -7.86), 0.08) and near(CAMERA.FieldOfView, 44.386, 0.02), "caméra de Clément, autour du vrai endroit")
	end
	at(2)
	check(close(actor(THIEF[VIEW]).HumanoidRootPart.Position, P(hitter, 20, 3.3, -10), 0.1), "sa copie est frappée là où il l'a été")
	check(close(actor("HomeRunHitter").HumanoidRootPart.Position, P(hitter, 20.3, 3.3, -5.73), 0.1), "le frappeur juste derrière")
	local function broken(name)
		return stage():FindFirstChild(`GlassFrost_{name}`) ~= nil
	end
	at(3.62)
	check(not broken("Pane_FR") and not broken("Pane_FL") and shopOf(hitter).Stage_1.Frame.Pane_FL.Transparency == 0.65, "la vitre n'éclate pas avant que le corps y soit")
	at(if VIEW == "Hitter" then 4.1 else 3.65)
	check(not broken("Pane_FR"), "toujours pas")
	at(if VIEW == "Hitter" then 4.5 else 3.78)
	check(broken("Pane_FR") and FRAGMENTS == 1, "elle éclate au passage du corps, et c'est celle devant lui")
	at(5)
	check(close(rootOf(victim).Position, place), "à 5 s, toujours là pour le serveur : ni sorti devant la porte, ni projeté")
	check(WindowService.IsBroken(windowIdOf(shopOf(hitter))), "la porte attend qu'il soit parti")
	at(7.8)
	check(inOwn(victim) and close(rootOf(victim).Position, P(victim, 0, 3, -27), 1), "avant 7,93 s : chez lui")
	check(not WindowService.IsBroken(windowIdOf(shopOf(hitter))), "boutique vide : la porte est réparée")
	at(13)
	freed(viewer, "après la scène")
	check(PvPService.GetRobCooldown(victim, shopOf(hitter)) > 0, "interdit de vol, comme après tout coup du propriétaire")
	check(told(victim, "Kicked out!") and told(hitter, "was kicked out of your shop!"), "les messages de la boutique, aux deux")
	sodaHome("après la scène")
end
-- Devant la porte cassée : le corps passe par l'ouverture, aucune vitre n'éclate.
function RUN.reelporte()
	local viewer = start()
	shopOf(hitter).NameSign:Destroy()
	robbed(4, -20, { empty = true })
	check(strike() and #sent("Cutscene") == 2, "les mains vides, dedans : la scène part")
	at(2)
	check(close(actor(THIEF[VIEW]).HumanoidRootPart.Position, P(hitter, 4, 3.3, -20), 0.1), "là où il a été frappé")
	at(5)
	check(FRAGMENTS == 0 and stage():FindFirstChild("Pane_FL") == nil and stage():FindFirstChild("Pane_FR") == nil, "aucune vitre sur son trajet : rien n'éclate")
	at(13)
	freed(viewer, "par la porte")
end
-- Un meuble cache le vrai endroit à la caméra : au plus près, en allant vers la place de Clément.
function RUN.reelmeuble()
	local viewer = start()
	local model = shopOf(hitter)
	make("Part", { Name = "Etagere", Anchored = true, CFrame = refsOfShop(model).origin * CFrame.new(28, 6, -8.5), Size = Vector3.new(1, 12, 6) }, model)
	robbed(20, -10)
	check(strike() and #sent("Cutscene") == 2, "la scène part")
	at(2)
	local p = refsOfShop(model).origin:PointToObjectSpace(actor(THIEF[VIEW]).HumanoidRootPart.Position)
	-- Cinq pas de 8,1 studs en largeur et 4,24 en profondeur jusqu'à (−20,5 ; −31,22).
	check(math.abs(p.X - 11.9) < 0.1 and math.abs(p.Z + 14.24) < 0.1, `un pas à côté ({p.X}, {p.Z})`)
	at(13)
	freed(viewer, "meuble")
end
-- Tout est encombré : la place du film, comme avant.
function RUN.reelplein()
	local viewer = start()
	local model = shopOf(hitter)
	for x = -26, 30, 4 do
		make("Part", { Name = "Etagere", Anchored = true, CFrame = refsOfShop(model).origin * CFrame.new(x, 6, -14), Size = Vector3.new(1, 12, 26) }, model)
	end
	robbed(20, 6)
	moveTo(victim, P(hitter, 20, 3.3, 6))
	check(strike() and #sent("Cutscene") == 2, "la scène part")
	at(2)
	check(close(actor(THIEF[VIEW]).HumanoidRootPart.Position, P(hitter, -20.5, 3.3, -31.22), 0.1), "à la place de Clément")
	at(3.65)
	check(stage():FindFirstChild("GlassFrost_Pane_FL") ~= nil, "devant sa vitre, qui éclate à la même heure que dans son film")
	at(13)
	freed(viewer, "boutique encombrée")
end
-- Dehors, en fuite avec l'objet, sur la place du lobby : (−60, 0), frappé vers +X.
local function chased(x, z, options)
	robbed(20, -10, options)
	moveTo(victim, Vector3.new(x, 3.3, z))
	moveTo(hitter, Vector3.new(x - 4, 3.3, z))
	advance(0.3)
end
function RUN.reeldehors()
	local viewer = start()
	chased(-60, 0)
	check(strike() == true and #sent("Cutscene", hitter) == 1 and #sent("Cutscene", victim) == 1, "le dernier voleur, rattrapé dehors avec l'objet : la scène part")
	check(not told(victim, "Kicked out!") and not told(hitter, "kicked out of your shop"), "dans la rue, personne n'est « mis dehors »")
	check(told(victim, "You can rob this shop again in 60s."), "il apprend combien de temps il est interdit, comme pour tout coup dehors")
	sodaHome("à l'instant du coup")
	at(2)
	check(close(actor(THIEF[VIEW]).HumanoidRootPart.Position, Vector3.new(-60, 3, 0), 0.15), "là où il a été rattrapé")
	check(close(actor("HomeRunHitter").HumanoidRootPart.Position, Vector3.new(-64.27, 3, 0.3), 0.15), "dans le sens du coup")
	at(3.78)
	check(actor(THIEF[VIEW]).HumanoidRootPart.Position.X > -50, "il s'envole dans ce sens")
	at(5)
	check(FRAGMENTS == 0 and shopOf(hitter).Stage_1.Frame.Pane_FL.Transparency == 0.65, "aucune vitre n'éclate")
	at(7.8)
	check(inOwn(victim), "ramené chez lui")
	at(13)
	freed(viewer, "dehors")
	sodaHome("après la scène")
end
-- Un bâtiment devant : la scène tourne jusqu'à une orientation dégagée.
function RUN.reelmur()
	local viewer = start()
	make("Part", { Name = "Batiment", Anchored = true, CFrame = CFrame.new(-35, 20, 0), Size = Vector3.new(4, 60, 30) }, HUB)
	chased(-60, 0)
	check(strike() and #sent("Cutscene") == 2, "la scène part")
	at(2)
	check(close(actor(THIEF[VIEW]).HumanoidRootPart.Position, Vector3.new(-60, 3, 0), 0.15), "toujours là où il a été rattrapé")
	at(4.4)
	local p = actor(THIEF[VIEW]).HumanoidRootPart.Position
	local angle = math.abs(math.deg(math.atan2(p.Z, p.X + 60)))
	check(angle > 20 and angle < 100, `il part à côté du bâtiment ({angle}°)`)
	at(13)
	freed(viewer, "bâtiment devant")
end
-- Pas de scène : le coup d'aujourd'hui en entier. `thrown` : il était dedans, il part par la vitre.
local function today(label, thrown)
	advance(0.6)
	check(#sent("Cutscene") == 0 and cutscene.InScene(victim) == nil and hitter:GetAttribute("CutsceneSafe") == nil, `{label} : pas de scène`)
	check((#sent("GlassThrow") > 0) == thrown, if thrown then `{label} : projeté à travers la vitre, comme aujourd'hui` else `{label} : aucune vitre`)
	at(9)
	check(not inOwn(victim) and CAMERA.CameraType == "Enum.CameraType.Custom" and lastWarnings() == "", `{label} : ni retour chez lui, ni avertissement ({lastWarnings()})`)
end
function RUN.reelcoince()
	start()
	for index = 0, 7 do
		local turn = CFrame.Angles(0, math.rad(45 * index), 0)
		make("Part", { Name = "Batiment", Anchored = true, CFrame = CFrame.new(-60, 20, 0) * turn * CFrame.new(0, 0, -8), Size = Vector3.new(7, 60, 1) }, HUB)
	end
	chased(-60, 0)
	check(strike() == true, "le coup porte")
	today("aucune place dégagée", false)
	sodaHome("aucune place dégagée")
end
-- Bob s'enfuit avec un autre objet : le voleur frappé dedans n'est pas le dernier.
function RUN.reelfuyard()
	start()
	robbed(20, -10)
	standBy(bob, shopOf(hitter), 2)
	fireAs(bob, "StealItem", SHOP, 2, "Begin")
	advance(1)
	fireAs(bob, "StealItem", SHOP, 2, "End")
	flush()
	assert(CarryService.IsCarrying(bob), "Bob a l'autre objet")
	moveTo(bob, Vector3.new(-60, 3.3, 0))
	advance(0.5)
	check(strike() == true, "le coup porte")
	today("un autre voleur en fuite", true)
	section("puis lui, rattrapé dehors")
	moveTo(hitter, Vector3.new(-64, 3.3, 0))
	T0 = serverNow() + SHIFT
	check(swing(hitter, bob) == true and #sent("Cutscene", bob) == 1 and #sent("Cutscene", hitter) == 1, "le dernier : la scène part")
	at(7.8)
	check(inOwn(bob), "et le ramène chez lui")
end
function RUN.reelrenfort()
	start()
	robbed(20, -10)
	moveTo(bob, P(hitter, -10, 3.3, 0))
	advance(0.5)
	check(strike() == true, "le coup porte")
	today("un autre voleur dedans", true)
end
-- L-1051 : Bob, maintien fini, attend derrière le voleur frappé. Il est dedans : pas le dernier voleur, donc pas de scène ; l'objet lui
-- revient. Frappé à son tour, il est le dernier : la scène part et l'objet rentre.
function RUN.reelattente()
	start()
	robbed(0, 0, { empty = true })
	local plot = shopOf(hitter)
	standBy(victim, plot, 1)
	standBy(bob, plot, 1)
	advance(0.3)
	fireAs(victim, "StealItem", SHOP, 1, "Begin")
	advance(0.1)
	fireAs(bob, "StealItem", SHOP, 1, "Begin")
	advance(1.05)
	fireAs(bob, "StealItem", SHOP, 1, "End")
	flush()
	check(not CarryService.IsCarrying(bob), "Bob attend son tour")
	moveTo(hitter, rootOf(victim).Position + Vector3.new(0, 0, 4))
	check(strike() == true, "le coup porte sur le premier")
	advance(0.2)
	check(#sent("Cutscene") == 0 and cutscene.InScene(victim) == nil, "Bob dedans, en attente : pas de scène")
	check(CarryService.IsCarrying(bob) and not CarryService.IsCarrying(victim) and PvPService.IsThiefOf(bob, hitter), "l'objet va à Bob")
	local owners, exposed, carried = countSoda()
	check(owners == 1 and carried == 1, `un seul exemplaire ({owners}, {exposed}, {carried})`)
	advance(3)
	standBy(bob, plot, 1)
	moveTo(hitter, rootOf(bob).Position + Vector3.new(0, 0, 4))
	advance(0.3)
	check(swing(hitter, bob) == true, "le coup porte sur Bob")
	advance(0.3)
	check(#sent("Cutscene", bob) == 1 and #sent("Cutscene", hitter) == 1 and #sent("Cutscene", victim) == 0, "Bob, dernier voleur : la scène part")
	sodaHome("home run sur celui qui attendait")
end
-- Deux coups de suite, dedans : le premier voleur est en train de partir, il ne compte plus.
function RUN.reeldeuxcoups()
	start()
	robbed(20, -10)
	moveTo(bob, P(hitter, 20, 3.3, -11))
	advance(0.3)
	moveTo(victim, P(hitter, 14, 3.3, -6))
	check(swing(hitter, bob) == true and #sent("Cutscene") == 0, "le premier : le coup d'aujourd'hui")
	advance(0.05)
	moveTo(bob, P(hitter, 20, 3.3, -11)) -- encore dedans
	local sweep = 0
	while #sent("Cutscene") == 0 and sweep < 1.4 do
		moveTo(hitter, P(hitter, 14, 3.3, -2))
		T0 = serverNow() + SHIFT
		swing(hitter, victim)
		advance(0.1)
		sweep += 0.1
	end
	check(#sent("Cutscene", victim) == 1 and #sent("Cutscene", hitter) == 1 and #sent("Cutscene", bob) == 0, "le second, le dernier : la scène part")
	check(PvPService.IsInside(bob, shopOf(hitter)), "l'autre est encore dedans, frappé : il ne compte plus")
end
-- Il a cassé la porte, n'a rien pris et n'est plus dedans : pas un voleur.
function RUN.reelpassant()
	start()
	chased(-60, 0, { empty = true })
	local run = cutscene.HomeRun(hitter, victim, "Intruder", nil)
	check(run == nil, "frappé dehors sans rien : le coup d'aujourd'hui")
	moveTo(victim, P(hitter, 20, 3.3, -10))
	moveTo(hitter, P(hitter, 20, 3.3, -6))
	advance(0.2)
	check(cutscene.HomeRun(hitter, victim, "Intruder", nil) ~= nil, "le même, dedans : la scène")
	check(cutscene.HomeRun(hitter, victim, "Thief", nil) == nil and cutscene.HomeRun(hitter, victim, "Free", nil) == nil, "un autre coup que celui du propriétaire : jamais")
end
function RUN.reelpoursuivi()
	start()
	robbed(20, -10)
	guard.IsChased = function(player)
		return player == hitter
	end
	check(strike() == true, "le coup porte")
	today("frappeur poursuivi par un vigile", true)
end
function RUN.reelnuit()
	start()
	robbed(20, -10)
	assert(night.SkipTo("Night"), "nuit")
	advance(0.2)
	moveTo(victim, P(hitter, 20, 3.3, -10))
	moveTo(hitter, P(hitter, 20, 3.3, -6))
	strike()
	advance(0.6)
	check(#sent("Cutscene") == 0, "la nuit : pas de scène")
end
-- Son client refuse la scène, boutique pas verrouillée : libre, et sorti de la boutique par le coup.
function RUN.reelrefuse()
	start()
	robbed(20, -10)
	assert(strike(), "le coup porte")
	at(1)
	victim:SetAttribute("RevealProtected", true)
	advance(0.5)
	check(playing().Last == "Unbox" and cutscene.InScene(victim) == nil, "une caisse s'ouvre : arrêt")
	check(#sent("GlassThrow") > 0, "la projection retenue se fait alors")
	advance(1.7) -- relevé
	check(not PvPService.IsInside(victim, shopOf(hitter)), "sorti de la boutique")
	check(WindowService.IsBroken(windowIdOf(shopOf(hitter))) == false, "la porte se répare")
	sodaHome("scène refusée")
end
-- Boutique verrouillée, le dernier enfermé frappé, puis sa scène s'arrête avant la fin (`stop`) : le verrou ne le garde pas dedans, le
-- coup le fait sortir comme aujourd'hui. `thrown` faux : plus de frappeur pour le projeter, il est posé devant la porte.
local function lockedIn(label, stop, thrown)
	local viewer = start()
	heist()
	moveTo(victim, P(hitter, 20, 3.3, -10))
	moveTo(hitter, P(hitter, 20, 3.3, -6))
	advance(0.1)
	local shop = shopOf(hitter)
	local ends = trap.GetState(victim).EndsAt
	assert(strike(), "le coup porte")
	check(#sent("Cutscene", victim) == 1 and #sent("GlassThrow") == 0 and trap.Holds(victim, shop), `{label} : la scène part, projection retenue, encore enfermé`)
	stop(viewer)
	advance(2.2)
	check(serverNow() < ends, `{label} : le décompte du verrou court encore`)
	check(cutscene.InScene(victim) == nil and victim:GetAttribute("CutsceneSafe") == nil, `{label} : libre`)
	check(not PvPService.IsInside(victim, shop) and not trap.Holds(victim, shop), `{label} : le coup l'a fait sortir de la boutique verrouillée`)
	check((#sent("GlassThrow") > 0) == (thrown ~= false), `{label} : {if thrown == false then "posé devant la porte" else "projeté par la vitre, comme aujourd'hui"}`)
	check(PvPService.GetRobCooldown(victim, shop) > 45, `{label} : interdit de vol une seule fois`)
end
local function clientStops(label, reason, cause)
	lockedIn(label, function(viewer)
		at(if reason == "Late" then 0.9 else 2)
		if cause then
			cause(viewer)
		end
		advance(0.3)
		check(playing().Last == reason, `{label} : son client arrête la scène ({playing().Last})`)
	end)
end
function RUN.reelverroutard()
	TRACK_LENGTH.HomeRunCrash = 0 -- téléphone lent : animation jamais arrivée
	clientStops("trop tard", "Late")
end
function RUN.reelverroucamera()
	clientStops("caméra prise", "Camera", function()
		CAMERA.CFrame = CFrame.new(500, 50, 500)
	end)
end
function RUN.reelverroucaisse()
	clientStops("une caisse s'ouvre", "Unbox", function(viewer)
		viewer:SetAttribute("RevealProtected", true)
	end)
end
function RUN.reelverrouerreur()
	clientStops("erreur", "Error", function()
		requireModule(CONTROLLERS.Cutscene.Cast, "client").Pose = function()
			error("cassé par le banc")
		end
	end)
end
-- Les autres raisons, dites par un client menteur dès le départ de la scène.
for name, reason in { playing = "Playing", missing = "Missing", loading = "Loading", dead = "Dead", invente = "n'importe quoi" } do
	RUN[`reelmenteur{name}`] = function()
		lockedIn(`client qui dit « {reason} »`, function()
			at(0.05)
			fireAs(victim, "CutsceneDone", sent("Cutscene", victim)[1].args[1], reason)
			flush()
		end)
	end
end
-- « End » n'arrête rien : le serveur finit à son heure, chez lui.
function RUN.reelmenteurfin()
	start()
	heist()
	assert(strike(), "le coup porte")
	at(0.05)
	fireAs(victim, "CutsceneDone", sent("Cutscene", victim)[1].args[1], "End")
	at(5)
	check(cutscene.InScene(victim) == "HomeRunVictim", "« End » trop tôt : toujours en scène")
	at(7.8)
	check(inOwn(victim) and #sent("GlassThrow") == 0, "puis chez lui")
end
function RUN.reelverroufrappeur() -- le frappeur meurt, puis le client du voleur refuse : plus personne pour le projeter
	lockedIn("frappeur mort", function()
		at(1)
		kill(hitter)
		advance(0.1)
		fireAs(victim, "CutsceneDone", sent("Cutscene", victim)[1].args[1], "Error")
		flush()
	end, false)
end
function RUN.reelverroudepart()
	start()
	heist()
	local shop = shopOf(hitter)
	assert(strike(), "le coup porte")
	at(1)
	leave(hitter)
	advance(0.1)
	fireAs(victim, "CutsceneDone", sent("Cutscene", victim)[1].args[1], "Error")
	flush()
	advance(0.1)
	check(cutscene.InScene(victim) == nil and not PvPService.IsInside(victim, shop), "le frappeur parti : sorti de sa boutique tout de suite")
end
function RUN.reelverroumort()
	start()
	heist()
	assert(strike(), "le coup porte")
	at(2)
	kill(victim)
	advance(0.2)
	check(cutscene.InScene(victim) == nil and #sent("GlassThrow") == 0, "mort pendant la scène : fini, son corps n'est pas projeté")
	spawnCharacter(victim, Vector3.new(0, 3, 0))
	advance(0.5)
	check(inOwn(victim) and walkSpeed(victim) == WALK, "réapparu chez lui, libre")
end
-- Le retour chez lui échoue : à la fin prévue, il sort quand même de la boutique verrouillée.
function RUN.reelverrouretour()
	lockedIn("retour impossible", function()
		night.SendHome = function()
			return false
		end
		at(10.6)
	end)
end
-- Effets réduits dits par son client : chez lui tout de suite, verrou ou pas.
function RUN.reelverroureduit()
	start()
	heist()
	GUI_SERVICE.ReducedMotionEnabled = true
	assert(strike(), "le coup porte")
	at(1)
	check(inOwn(victim) and cutscene.InScene(victim) == nil, "ramené chez lui")
end
-- Effets réduits chez le voleur : pour lui, le coup d'aujourd'hui en entier ; le frappeur a sa scène.
function RUN.reelreduit()
	start()
	robbed(20, -10)
	victim:SetAttribute("VfxEnabled", false)
	assert(strike(), "le coup porte")
	check(#sent("Cutscene", victim) == 0 and #sent("Cutscene", hitter) == 1 and #sent("GlassThrow") > 0, "projeté par la vitre, sans scène ; l'autre a la sienne")
	at(3.2)
	check(inOwn(victim) and cutscene.InScene(victim) == nil, "relevé, chez lui, libre")
end

---------------------------------------------------------------- coupé : une trace de tout ce que le serveur fait, à comparer (run.sh)
function RUN.trace()
	start()
	heist()
	local lines = {}
	local from = #REMOTE_LOG
	local function note()
		for _, player in Players:GetPlayers() do
			local root = rootOf(player)
			local p = if root then root.Position else Vector3.zero
			table.insert(lines, string.format("%.2f %s %.3f %.3f %.3f %s %s %s", now(), player.Name, p.X, p.Y, p.Z, tostring(walkSpeed(player)), tostring(player:GetAttribute("BatStun")), tostring(player:GetAttribute("CutsceneSafe"))))
		end
	end
	strike()
	for _ = 1, 120 do
		note()
		advance(0.1)
	end
	moveTo(victim, Vector3.new(600, 3, 5))
	guard.StartDriverChase({
		Template = POLICE, Name = "NPC_Police_Z1", Target = victim, Spawn = CFrame.new(588, 0, 5), Zone = 1, SpeedMultiplier = 0, MinSpeed = 30,
		Keeps = function() return true end, CaughtMessage = "Busted!", Label = "policier", Tired = true, GiveUpReason = "trop longue",
		SendHome = night.SendHome, Police = true,
	})
	for _ = 1, 120 do
		note()
		advance(0.1)
	end
	for index = from + 1, #REMOTE_LOG do
		local e = REMOTE_LOG[index]
		local args = {}
		for i = 1, e.args.n do
			table.insert(args, tostring(e.args[i]))
		end
		table.insert(lines, string.format("%.2f %s > %s (%s)", e.t, e.name, if e.to then e.to.Name else "tous", table.concat(args, ", ")))
	end
	for _, line in lines do
		print("TRACE " .. line)
	end
	check(#lines > 1000 and #sent("CatchScene", victim) == 1 and #sent("Cutscene") == 0, `trace complète ({#lines} lignes)`)
end

