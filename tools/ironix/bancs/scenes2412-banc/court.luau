---------------------------------------------------------------- film court du home run (L-1050 point 3, Features.HomeRunShort)
-- Joués par le banc homerun2512. Attentes en littéraux, lues dans la note de Clément (docs/claude/notes/2026-12-25_home_run_v8.md) et dans
-- les tableaux WAY et PUSH de son module. Le module lui-même est pris tel quel (scénario « plan ») : là où le banc le relit, c'est pour
-- vérifier qu'il reçoit les bonnes places et que ses images arrivent à l'écran, pas pour refaire son calcul.
-- Réseau simulé du joueur local : 0,05 s à l'aller, 0,05 s au retour. at(t) : t s après le clic, chez celui qui regarde.
local function PLAN()
	return requireModule(SHARED:FindFirstChild("Cutscene"):FindFirstChild("Plan"), "client")
end
local FINE = 1 / 120 -- images de rendu
local function at2(t)
	if T0 + t > serverNow() then
		advance(T0 + t - serverNow(), FINE)
	end
end
local HIT_AT = 0 -- heure serveur du coup
local function network(up, down)
	NET.Up, NET.Down = up, down
end
-- Le coup, comme en jeu : chez le frappeur, son clic (vrai BatController) ; sinon, le message du frappeur arrive au serveur.
local function hitNow(up, down)
	up, down = up or 0.05, down or 0.05
	local a, b = rootOf(hitter).Position, rootOf(victim).Position
	moveTo(hitter, a, Vector3.new(b.X - a.X, 0, b.Z - a.Z))
	local count = #sent("Cutscene")
	if VIEW == "Hitter" then
		network(up, down)
		T0 = serverNow()
		HIT_AT = T0 + up
		batOf(hitter).Activated:Fire()
		advance(up + 0.001, FINE)
	else
		network(0, down)
		HIT_AT = serverNow()
		T0 = HIT_AT + down - 0.167 -- la personne frappée commence à l'Impact
		fireAs(hitter, "SwingBat")
		flush()
	end
	return #sent("Cutscene") - count
end
local function atServer(t) -- t s après le coup reçu par le serveur
	if HIT_AT + t > serverNow() then
		advance(HIT_AT + t - serverNow(), FINE)
	end
end
local function filming()
	return stage() ~= nil and CAMERA.CameraType == "Enum.CameraType.Scriptable"
end
-- À chaque image : tant que son film tient l'écran, ce joueur est protégé.
local FILMED, EXPOSED, LAST_FILMED = 0, 0, 0
ON_FRAME = function()
	if COURT and CLIENT_PLAYER and filming() then
		FILMED += 1
		LAST_FILMED = serverNow()
		EXPOSED += if CLIENT_PLAYER:GetAttribute("CutsceneSafe") == true then 0 else 1
	end
end
local function chips(kind)
	local list = {}
	local kit = Workspace:FindFirstChild("_CutsceneFx")
	for _, part in if kit then kit:GetChildren() else {} do
		if part.Name == kind and part.Position.Y < 1500 then
			table.insert(list, part)
		end
	end
	return list
end
local function anyChip()
	local n = 0
	for _, kind in { "Speck", "Tile", "Brick", "Edge", "Shard", "Hole", "Star", "Coin" } do
		n += #chips(kind)
	end
	return n
end
local function puffs(kind)
	local n = 0
	for _, e in EMITS do
		if e.emitter.Parent.Name == kind then
			n += e.count
		end
	end
	return n
end
-- Temps du film lu sur l'animation du frappeur (HomeRunHitter est lue à 2,683 + t).
local function filmTime()
	local _, track = actor("HomeRunHitter")
	return if track then track.TimePosition - 2.683 else nil
end
local function thief()
	return actor(THIEF[VIEW])
end
local function seenThief()
	local man = thief()
	return man ~= nil and man.HumanoidRootPart.Position.Y < 1500
end
local function itemAt()
	local model = stage() and stage():FindFirstChild(ITEM.Asset)
	return if model and model.Can.Position.Y < 1500 then model.Can.Position else nil
end
-- Tout est rendu, chez les deux : écran, personnage, protection, effets.
local function courtFreed(viewer, before, label)
	freed(viewer, label)
	-- La porte cassée se répare entre-temps (boutique vide) : pas la scène ; ce que la scène en cache est relu à part.
	local diff = compare(before, photo(), function(thing)
		local door = shopOf(hitter):FindFirstChild("PlotDoor")
		return noisy(thing) or thing:IsDescendantOf(door)
	end)
	check(diff == "" and shopOf(hitter).PlotDoor.Window.Leaf_L.Glass.LocalTransparencyModifier == 0, `{label} : tout est rendu à l'identique ({diff})`)
	check(anyChip() == 0, `{label} : plus aucune pièce ({anyChip()})`)
	check(#EMITS == 0 or CLEARS > 0, `{label} : fumée effacée`)
	sodaHome(label)
end
-- Le film que le module de Clément donne pour ces deux places, à travers la même map.
local function reference(from, to, look)
	local stageModule = requireModule(SHARED:FindFirstChild("Cutscene"):FindFirstChild("Stage"), "client")
	local doors = {}
	for _, player in { hitter, victim } do
		table.insert(doors, shopOf(player):FindFirstChild("PlotDoor"))
	end
	local sight = stageModule.Sight(doors, to)
	return PLAN().New(from, to, look, sight), sight
end

---------------------------------------------------------------- dans la boutique, d'un bout à l'autre
function RUN.courtdedans()
	local viewer = start()
	local low, count = math.huge, 0
	for _, part in Workspace:FindFirstChild("_CutsceneFx"):GetChildren() do
		low, count = math.min(low, part.Position.Y), count + 1
	end
	check(count == 164 and low >= 20000, `effets créés au chargement : 32 supports et 132 pièces, trop haut pour se voir ({count}, {low})`)
	robbed(20, -10)
	moveTo(hitter, P(hitter, 20, 3.3, -4.5)) -- à 5,5 studs : il fait un pas pendant l'élan
	advance(0.1)
	local place, mine = rootOf(victim).Position, rootOf(hitter).Position
	local before = photo()
	local made = reference(P(hitter, 20, 0.3, -4.5), P(hitter, 20, 0.3, -10), P(hitter, 0, 0, -1) - P(hitter, 0, 0, 0))
	check(hitNow() == 2, "le coup porte, un message à chacun des deux")
	sodaHome("à l'instant du coup, avant la scène")
	local h, v = sent("Cutscene", hitter)[1].args, sent("Cutscene", victim)[1].args
	check(h[2] == "HomeRunHitter8" and v[2] == "HomeRunVictim8" and h[1] == v[1], "chacun sa vue du film court")
	check(close(h[5], P(hitter, 20, 0.3, -10)) and close(v[5], P(hitter, 20, 0.3, -10)), "les pieds de la personne frappée, au moment du coup")
	check(close(h[7], P(hitter, 20, 0.3, -4.5)) and close(v[7], P(victim, 0, 0.3, -23)), "les pieds du frappeur ; chez l'éjectée, sa boutique")
	check(#sent("GlassThrow") == 0, "il ne traverse aucune vitre avant la scène")
	local street, home = false, false
	for _, stream in STREAMS do
		if stream.player == victim and stream.t >= now() - 0.06 then
			street = street or close(stream.position, Vector3.new(93, 0, -21), 8)
			home = home or close(stream.position, P(victim, 0, 0.3, -23), 0.1)
		end
	end
	check(street and home, "la rue de l'envol et sa boutique demandées tout de suite")

	section("l'impact, tout de suite")
	if VIEW == "Hitter" then
		at2(0.095)
		check(not filming(), "avant la réponse du serveur : rien n'est pris")
		at2(0.13)
		check(filming(), "0,13 s après le clic, la scène joue (0,1 s de réseau)")
		at2(0.15)
		check(near(filmTime(), 0.15, 0.012), `elle est à l'heure du clic, pas de la réponse ({filmTime()})`)
		check(close(thief().HumanoidRootPart.Position, place, 0.05), "la personne frappée est là où elle était, pas déplacée avant le coup")
		check(close(actor("HomeRunHitter").HumanoidRootPart.Position, mine, 1), "le frappeur part d'où il est")
	else
		at2(0.2) -- le plan se calcule une image après les copies
		check(filming() and near(filmTime(), 0.2, 0.012), `chez elle, le film commence à l'Impact, dès la réception ({filmTime()})`)
	end
	at2(0.267)
	-- Au coup, elle est poussée de 2,21 studs et 0,09 de haut en 0,1 s (tableau PUSH).
	check(close(thief().HumanoidRootPart.Position, P(hitter, 20, 3.39, -12.21), 0.12), "0,1 s après l'impact : poussée de 2,2 studs dans le sens du coup")
	check(near(filmTime(), 0.267, 0.012), "0,167 s après le clic l'impact est passé, au lieu de 3,2 s")
	check(close(actor("HomeRunHitter").HumanoidRootPart.Position, P(hitter, 20, 3.3, -5.4), 0.05), "le frappeur a fait son pas : 4,6 studs entre les deux")
	check(close(CAMERA.CFrame.Position, PLAN().Camera(made, filmTime()).Position, 0.05), "caméra du plan de Clément, autour du vrai endroit")
	check(#chips("Speck") > 0 and puffs("Gust") == 18 and puffs("Ground") == 7, "miettes et bouffée du coup")
	local man = actor("HomeRunHitter")
	check(man:FindFirstChild("Bat") ~= nil and near(thief().Head.FaceScared.Transparency, 0, 0.01), "batte en main, visage effrayé")
	local gui = viewer.PlayerGui
	check(not gui.UI_HUD.Enabled and gui.UI_Wanted.Enabled and PROMPTS.Enabled == false and viewer.Character.Head.LocalTransparencyModifier == 1, "HUD, invites et vrais personnages cachés")
	local top = thief().Head.Position + Vector3.new(0, 0.6, 0)
	check(itemAt() ~= nil and close(itemAt(), top + Vector3.new(0, 1.2, 0), 0.1), "l'objet volé est posé sur sa tête")

	section("protégés, tous les deux")
	check(walkSpeed(hitter) == 0 and walkSpeed(victim) == 0 and hitter:GetAttribute("CutsceneSafe") == true and victim:GetAttribute("CutsceneSafe") == true, "immobiles et protégés")
	check(CarryService.StartCarry(victim, table.clone(NPC_ITEM)) == false, "rien n'arrive dans ses mains")
	check(PvPService.StealBlocked(bob, shopOf(hitter), 2) ~= nil and PvPService.StealBlocked(bob, shopOf(victim), 1) ~= nil, "rien ne se prend chez eux, porte cassée")
	holdBat(bob)
	moveTo(bob, P(hitter, 20, 3.3, -1))
	check(swing(bob, hitter) == false and hitter:GetAttribute("BatStun") == nil, "un coup sur le frappeur ne compte pas")
	moveTo(bob, P(bob, 0, 3.3, 0))
	at2(0.6)
	check(close(thief().HumanoidRootPart.Position, P(hitter, 20, 3.33, -12.16), 0.12), "arrêt net jusqu'à 0,634 s")

	section("le vol")
	at2(0.884)
	check(close(thief().HumanoidRootPart.Position * Vector3.new(1, 0, 1), P(hitter, 20, 0, -29.8) * Vector3.new(1, 0, 1), 1.2), "0,25 s après le départ : 20 studs")
	check(#chips("Tile") > 0 and #chips("Tile") <= 14 and puffs("Mist") == 20 and puffs("Ground") == 31 and puffs("Trail1") > 0, `carreaux, poussière et traînée ({#chips("Tile")}, {puffs("Mist")}, {puffs("Ground")}, {puffs("Trail1")})`)
	local lit = 0
	for _, line in overlay(viewer).SpeedLines:GetChildren() do
		lit += if line.Visible then 1 else 0
	end
	check(lit > 0, "traits de vitesse")
	at2(0.93)
	check(stage():FindFirstChild("GlassFrost_Pane_FR") == nil and shopOf(hitter).Stage_1.Frame.Pane_FR.Transparency == 1 and stage().Pane_FR.Transparency == 0.65, "vitre encore entière (sa copie)")
	at2(1.02) -- la vitre est à 29,4 studs : la note dit 0,98 s pour 30
	check(stage():FindFirstChild("GlassFrost_Pane_FR") ~= nil and FRAGMENTS == 1 and stage():FindFirstChild("GlassFrost_Pane_FL") == nil, "la vitre devant lui éclate quand il la passe, elle seule")
	at2(1.134)
	check(close(thief().HumanoidRootPart.Position * Vector3.new(1, 0, 1), P(hitter, 20, 0, -56) * Vector3.new(1, 0, 1), 1.5), "0,5 s après le départ : 46 studs")
	-- x = 0,5 s : 6 + 30x − 6x² = 19,5 studs au-dessus des pieds du départ (z = −12,16), 0,8 stud vers le frappeur.
	check(itemAt() ~= nil and close(itemAt(), P(hitter, 20, 0.33 + 19.5 + 1.2, -11.36), 0.35), `l'objet s'envole tout droit ({itemAt()})`)
	at2(1.35) -- tant qu'ils cacheraient le corps, le module les garde minuscules
	check(#chips("Shard") > 0 and #chips("Hole") == 0, `éclats de vitre, aucun trou de mur ({#chips("Shard")})`)
	at2(1.8)
	check(close(CAMERA.CFrame.Position, PLAN().Camera(made, filmTime()).Position, 0.05) and close(rootOf(victim).Position, place), "la caméra suit ; pour le serveur, il n'a pas bougé")

	if VIEW == "Hitter" then
		section("l'étincelle, puis le retour")
		at2(2.75)
		check(seenThief() and itemAt() ~= nil, "à 2,75 s, on le voit encore, tout petit")
		atServer(2.75) -- retour à 2,967 s du film, 2,8 s après le coup
		check(not inOwn(victim) and cutscene.InScene(victim) == "HomeRunVictim", "pas encore ramené chez lui")
		at2(2.9)
		check(not seenThief() and itemAt() == nil and #chips("Star") == 16, "étincelle : il a disparu, l'objet aussi")
		at2(3.1)
		check(itemAt() == nil, "rien jusqu'au retour")
		local cleared = CLEARS
		at2(3.2)
		check(CAMERA.FieldOfView == 46 and close(CAMERA.CFrame.Position, actor("HomeRunHitter").HumanoidRootPart.Position, 13) and CLEARS > cleared, "coupe : retour sur le frappeur, fumée effacée")
		check(near(filmTime() + 2.683, 6.817 + 0.05, 0.015), "son animation saute à 6,817")
		atServer(3.2)
		check(inOwn(victim) and close(rootOf(victim).Position, P(victim, 0, 3, -27), 1), "la personne frappée est chez elle")
		at2(3.36)
		local hand = actor("HomeRunHitter").HumanoidRootPart.CFrame:PointToObjectSpace(itemAt() or Vector3.zero)
		check(math.abs(hand.X) < 2.2 and hand.Y > 0 and hand.Y < 5 and math.abs(hand.Z) < 2.6, `l'objet lui tombe dans la main ({hand})`)
		at2(3.5)
		check(#chips("Coin") == 18, "dix-huit pièces")
		section("main rendue, puis fin")
		atServer(4.2)
		check(walkSpeed(hitter) == 0, "encore immobile")
		at2(4.37)
		check(BINDS.CutsceneWalk ~= nil, "touches tenues jusqu'à 4,40 s")
		at2(4.43)
		check(BINDS.CutsceneWalk == nil and walkSpeed(hitter) == WALK, "4,40 s : il a la main")
		at2(4.72)
		check(filming(), "le film continue jusqu'à 4,75 s")
		at2(4.77)
		check(not filming() and playing().Last == "End" and CAMERA.CameraType == "Enum.CameraType.Custom" and CAMERA.FieldOfView == 70, "4,75 s : caméra rendue")
		check(hitter:GetAttribute("CutsceneSafe") == true and cutscene.InScene(hitter) ~= nil, "protégé jusqu'à la fin de son film")
		atServer(4.95)
		check(cutscene.InScene(hitter) ~= nil, "le serveur garde la marge d'un film parti tard")
		atServer(5.05)
		check(cutscene.InScene(hitter) == nil and hitter:GetAttribute("CutsceneSafe") == nil, "puis libre")
		check(cutscene.InScene(victim) == "HomeRunVictim" and walkSpeed(victim) == 0, "la personne frappée, elle, continue")
	else
		section("ses trois plans d'avant, avancés de 2,683 s")
		at2(1.9) -- Data à 4,583 : caméra (−8,755 ; 25,466 ; −310,887) du repère Avenue
		check(close(CAMERA.CFrame.Position, Vector3.new(92.887, 25.466, -15.455), 0.3), `la rue ({CAMERA.CFrame.Position})`)
		check(anyChip() == 0 and CLEARS > 0, "pièces et fumée du départ effacées")
		check(stage().Board.Core.Position.Y < 100, "l'enseigne est là")
		atServer(2.7)
		check(not inOwn(victim), "pas encore ramenée")
		at2(3.2)
		check(overlay(viewer).Space.Visible, "l'espace")
		atServer(3.2)
		check(inOwn(victim) and close(rootOf(victim).Position, P(victim, 0, 3, -27), 1), "ramenée chez elle, derrière l'espace")
		at2(7.4)
		local crash = actor("HomeRunCrash")
		check(crash ~= nil and victim.Character.Head.LocalTransparencyModifier == 1 and walkSpeed(victim) == 0, "chez elle : la copie, le vrai personnage encore caché")
		at2(7.6)
		check(walkSpeed(victim) == WALK and victim.Character.Head.LocalTransparencyModifier == 0, "7,517 s : main rendue, son vrai personnage se montre")
		check(close(rootOf(victim).Position, P(victim, 0, 3, -23 - 8.63), 0.7), "à la place de la copie")
		at2(7.82)
		check(filming() and victim:GetAttribute("CutsceneSafe") == true, "le film va jusqu'à 7,85 s")
		at2(7.88)
		check(not filming() and playing().Last == "End" and victim:GetAttribute("CutsceneSafe") == true, "fini, protégée jusque-là")
		atServer(8.45)
		check(cutscene.InScene(victim) ~= nil, "le serveur garde la marge d'un film parti tard")
	end
	atServer(8.6)
	check(cutscene.InScene(victim) == nil and cutscene.InScene(hitter) == nil, "tous deux libres")
	advance(2)
	check(PvPService.GetRobCooldown(victim, shopOf(hitter)) > 0 and #sent("GlassThrow") == 0, "interdit de vol, comme après tout coup du propriétaire ; jamais projeté")
	check(#EMITS > 0 and #serverCalls("CutsceneDone") == 1, "le client a dit la fin une fois")
	check(FILMED > 300 and EXPOSED == 0, `protégé à chaque image de son film ({EXPOSED} sur {FILMED})`)
	courtFreed(viewer, before, "après la scène")
end

---------------------------------------------------------------- dehors, un mur, une vitrine
function RUN.courtdehors()
	local viewer = start()
	chased(-60, 0)
	local before = photo()
	check(hitNow() == 2, "le dernier voleur, rattrapé dehors avec l'objet : la scène part")
	at2(0.267)
	check(close(thief().HumanoidRootPart.Position, Vector3.new(-57.79, 3.09, 0), 0.12), "là où il a été rattrapé, poussé dans le sens du coup")
	at2(1.134)
	check(close(thief().HumanoidRootPart.Position * Vector3.new(1, 0, 1), Vector3.new(-14, 0, 0), 1.5) and FRAGMENTS == 0, "46 studs plus loin tout droit, aucune vitre")
	check(#chips("Hole") == 0 and #chips("Shard") == 0 and #chips("Brick") == 0, "ni trou, ni éclats, ni briques")
	atServer(3.2)
	check(inOwn(victim), "ramené chez lui")
	check(told(victim, "You can rob this shop again in 60s.") and not told(victim, "Kicked out!"), "les messages d'un coup dehors")
	atServer(10)
	courtFreed(viewer, before, "dehors")
end
-- Encerclé par des murs : plus de refus, il passe à travers, et rien n'est percé.
function RUN.courtmur()
	local viewer = start()
	local walls = {}
	for index = 0, 7 do
		local turn = CFrame.Angles(0, math.rad(45 * index), 0)
		table.insert(walls, make("Part", { Name = "Batiment", Anchored = true, Color = Color3.fromRGB(200, 90, 40), CFrame = CFrame.new(-60, 20, 0) * turn * CFrame.new(0, 0, -12), Size = Vector3.new(14, 60, 1) }, HUB))
	end
	chased(-60, 0)
	local before = photo()
	check(hitNow() == 2, "aucune place dégagée : la scène part quand même")
	at2(0.7)
	check(#chips("Hole") == 0, "mur entier avant son passage")
	at2(0.85) -- le mur est à 11,5 studs : entre 0,74 s (8 studs) et 0,82 s (15 studs)
	check(#chips("Hole") == 6 and #chips("Edge") == 16, "un trou à sa forme, seize morceaux autour")
	check(near(chips("Edge")[1].Color.R, 200 / 255, 0.01), "à la couleur du mur")
	check(near(chips("Hole")[1].Position.X, -48.5, 0.2), `posé sur le mur ({chips("Hole")[1].Position})`)
	check(puffs("Plaster") == 20 and FRAGMENTS == 0, "du plâtre des deux côtés, aucune vitre")
	at2(1.2)
	check(#chips("Brick") > 0 and near(chips("Brick")[1].Color.R, 200 / 255, 0.01), "des briques qui volent, de la même couleur")
	at2(1.5)
	check(CAMERA.CFrame.Position.X > -48, "la caméra passe de l'autre côté avec lui")
	atServer(10)
	local same = true
	for _, wall in walls do
		same = same and wall.Parent == HUB and wall.Transparency == 0 and wall.CanQuery and wall.CanCollide
	end
	check(same, "les vrais murs n'ont pas bougé")
	courtFreed(viewer, before, "mur")
end
-- La vitrine d'un magasin : elle éclate chez lui, sans toucher à la transparence que le jeu change lui-même.
function RUN.courtvitrine()
	local viewer = start()
	local store = make("Model", { Name = "STORE_Z1_Banc" }, HUB)
	addTag(store, "NPCStore")
	local window = make("Part", { Name = "Window", Anchored = true, Transparency = 0.35, CFrame = CFrame.new(-40, 8, 0) * CFrame.Angles(0, math.pi / 2, 0), Size = Vector3.new(20, 14, 0.4) }, store)
	local glints = make("Decal", { Name = "FX_WindowGlints" }, window)
	chased(-60, 0)
	local before = photo()
	check(hitNow() == 2, "la scène part")
	at2(0.8)
	check(window.Transparency == 0.35 and window.LocalTransparencyModifier == 1 and glints.Transparency == 1 and stage():FindFirstChild("Window") ~= nil, "vitrine et reflets remplacés par une copie, chez lui seulement")
	at2(1)
	check(FRAGMENTS == 1 and stage():FindFirstChild("GlassFrost_Window") ~= nil, "elle éclate à son passage (19,8 studs)")
	window.Transparency = 1 -- un autre joueur la casse pour de vrai pendant la scène
	atServer(10)
	check(window.Transparency == 1 and window.LocalTransparencyModifier == 0, "cassée pour de vrai pendant la scène : elle le reste")
	window.Transparency = 0.35
	courtFreed(viewer, before, "vitrine")
end
-- Une grande pièce qu'on voit à travers, mais pas une vitre : il la traverse, elle ne bouge pas.
function RUN.courttranslucide()
	local viewer = start()
	local veil = make("Part", { Name = "Voile", Anchored = true, Transparency = 0.5, CFrame = CFrame.new(-40, 30, 0), Size = Vector3.new(1, 60, 200) }, HUB)
	chased(-60, 0)
	local before = photo()
	check(hitNow() == 2, "la scène part")
	at2(1.4)
	check(veil.Transparency == 0.5 and veil.LocalTransparencyModifier == 0 and FRAGMENTS == 0 and #chips("Shard") == 0 and #chips("Hole") == 0, "ni cachée, ni éclatée, ni trouée")
	atServer(10)
	courtFreed(viewer, before, "pièce translucide")
end
-- Par l'ouverture de la porte cassée.
function RUN.courtporte()
	local viewer = start()
	shopOf(hitter).NameSign:Destroy()
	robbed(4, -20)
	local before = photo()
	check(hitNow() == 2, "la scène part")
	at2(1.6)
	check(FRAGMENTS == 0 and #chips("Hole") == 0 and seenThief(), "par la porte : rien n'éclate")
	atServer(10)
	courtFreed(viewer, before, "par la porte")
end

---------------------------------------------------------------- horloge
function RUN.courttard()
	local viewer = start()
	robbed(20, -10)
	local before = photo()
	check(hitNow(0.4, 0.4) == 2, "le coup porte, réseau très lent")
	at2(0.79)
	check(not filming(), "la réponse n'est pas là")
	at2(0.815)
	check(filming() and filmTime() >= 0.599 and filmTime() < 0.63, `la première image est à 0,60 s : le départ n'est jamais sauté ({filmTime()})`)
	check(puffs("Gust") == 18, "la bouffée du coup part avec elle")
	at2(0.815 + 0.3)
	check(near(filmTime(), 0.9, 0.03) and close(thief().HumanoidRootPart.Position * Vector3.new(1, 0, 1), P(hitter, 20, 0, -31.5) * Vector3.new(1, 0, 1), 2.5), "puis il part, à la vitesse normale")
	at2(4.9)
	check(filming(), "la fin glisse d'autant")
	at2(5.05)
	check(not filming() and playing().Last == "End", "film entier")
	atServer(10)
	courtFreed(viewer, before, "réponse tardive")
end
function RUN.courtlent()
	TRACK_LENGTH.HomeRunHitter = 0 -- animation jamais arrivée chez ce joueur
	local viewer = start()
	robbed(20, -10)
	assert(hitNow() == 2, "scène")
	at2(1)
	check(CAMERA.CameraType == "Enum.CameraType.Custom" and viewer.PlayerGui.UI_HUD.Enabled, "animation pas chargée : rien n'est pris")
	advance(0.4)
	check(playing().Last == "Late" and stage() == nil and cutscene.InScene(viewer) == nil, "une seconde après la réception : le jeu d'aujourd'hui")
	atServer(4)
	if VIEW == "Victim" then
		check(#sent("GlassThrow") > 0 and not PvPService.IsInside(victim, shopOf(hitter)), "la sortie retenue se fait")
	end
	check(walkSpeed(viewer) == WALK, "libre")
	sodaHome("animation pas chargée")
end
-- Message arrivé 3 s après le coup : pas de film, le jeu d'aujourd'hui.
function RUN.courttrop()
	local viewer = start()
	robbed(20, -10)
	local before = photo()
	assert(hitNow(0.05, 3) == 2, "scène")
	atServer(8)
	check(FILMED == 0 and playing().Last == "Late" and playing().Played == 1, `message trop vieux : aucune image ({FILMED}, {playing().Last})`)
	atServer(10)
	courtFreed(viewer, before, "message trop vieux")
end
-- Les copies de ce joueur se chargent : `at` s après le coup.
local function loadedAt(late)
	TRACK_LENGTH.HomeRunHitter = 0
	local viewer = start()
	robbed(20, -10)
	assert(hitNow() == 2, "scène")
	atServer(late)
	for _, track in TRACKS do
		if track.Name == "HomeRunHitter" then
			track.Length = 8.72
		end
	end
	return viewer
end
-- 0,9 s après la réception : trop tard, au lieu d'un film plus long que la protection.
function RUN.courtcharge()
	loadedAt(0.95)
	atServer(10)
	check(FILMED == 0 and playing().Last == "Late", `animation arrivée 0,9 s après la réception : refusé ({FILMED})`)
	check(EXPOSED == 0, `jamais à l'écran sans protection ({EXPOSED})`)
	sodaHome("animation tardive")
end
-- À la limite : le film joue en entier, protégé jusqu'à sa dernière image.
local function whole(label, ends)
	check(FILMED > 200 and playing().Last == "End", `{label} : il joue jusqu'au bout ({FILMED})`)
	check(near(LAST_FILMED - HIT_AT, ends, 0.06), `{label} : dernière image {ends} s après le coup ({LAST_FILMED - HIT_AT})`)
	check(EXPOSED == 0, `{label} : protégé jusqu'à la dernière image ({EXPOSED} sans)`)
	sodaHome(label)
end
function RUN.courtlimite()
	loadedAt(0.8) -- LateMax tombe 0,833 s après le coup
	atServer(10)
	whole("chargé juste à temps", if VIEW == "Hitter" then 4.96 else 8.06) -- part de 0,60 à 0,81
end
function RUN.courtlimitemessage() -- chez l'éjecté, un message tardif joue tout le film, depuis l'Impact
	start()
	robbed(20, -10)
	assert(hitNow(0, 0.8) == 2, "scène")
	atServer(10)
	whole("message juste à temps", 8.48)
	check(close(rootOf(victim).Position, P(victim, 0, 3, -31.6), 1), "il finit chez lui, à la place de la copie")
end
-- Une poursuite vient de finir : son champ de vision revient encore vers sa base quand la scène prend l'écran.
function RUN.courtchamp()
	start()
	robbed(20, -10)
	CAMERA.FieldOfView = 76
	assert(hitNow() == 2, "scène")
	at2(5)
	check(FILMED > 0 and CAMERA.FieldOfView == 70, `rendu à sa vraie valeur ({CAMERA.FieldOfView})`)
end
function RUN.courtchampcaisse() -- retour d'ouverture d'un colis : sa valeur d'arrivée est publiée sur la caméra
	start()
	robbed(20, -10)
	CAMERA.FieldOfView = 66
	CAMERA:SetAttribute("UnboxFovBase", 72)
	assert(hitNow() == 2, "scène")
	at2(5)
	check(FILMED > 0 and CAMERA.FieldOfView == 72, `rendu à la valeur annoncée ({CAMERA.FieldOfView})`)
end
-- Aucun objet à rendre : la vue du frappeur s'arrête à l'étincelle.
function RUN.courtsansobjet()
	local viewer = start()
	robbed(20, -10, { empty = true })
	local before = photo()
	check(hitNow() == 2 and sent("Cutscene", hitter)[1].args[9] == nil, "intrus les mains vides : la scène part, sans objet")
	at2(3.12)
	check(filming() and BINDS.CutsceneWalk ~= nil and itemAt() == nil, "elle joue jusqu'à 3,15 s")
	at2(3.18)
	check(not filming() and playing().Last == "End" and BINDS.CutsceneWalk == nil, "3,15 s : fin et main rendue")
	atServer(3.45)
	check(cutscene.InScene(hitter) == nil and walkSpeed(hitter) == WALK, "libre pour le serveur aussi")
	check(cutscene.InScene(victim) == "HomeRunVictim", "la personne frappée finit la sienne")
	atServer(10)
	courtFreed(viewer, before, "sans objet")
end
-- Le film est calculé une fois : ce qui change dans la map pendant la scène n'y change rien.
function RUN.courtunefois()
	start()
	robbed(20, -10)
	local plan = PLAN()
	local new, count = plan.New, 0
	plan.New = function(...)
		count += 1
		return new(...)
	end
	local made = reference(P(hitter, 20, 0.3, -6), P(hitter, 20, 0.3, -10), P(hitter, 0, 0, -1) - P(hitter, 0, 0, 0))
	count = 0
	assert(hitNow() == 2, "scène")
	at2(0.5)
	make("Part", { Name = "Neuf", Anchored = true, CFrame = refsOfShop(shopOf(hitter)).origin * CFrame.new(20, 10, -16), Size = Vector3.new(60, 40, 1) }, HUB)
	make("Part", { Name = "Neuf", Anchored = true, CFrame = refsOfShop(shopOf(hitter)).origin * CFrame.new(20, 10, 2), Size = Vector3.new(60, 40, 1) }, HUB)
	for _, t in { 0.8, 1.5, 2.5 } do
		at2(t)
		check(close(CAMERA.CFrame.Position, plan.Camera(made, filmTime()).Position, 0.05) and close(thief().HumanoidRootPart.Position, (plan.Victim(made, filmTime()) * CFrame.new(0, 3, 0)).Position, 0.05), `{t} s : la même image que sans le mur`)
	end
	at2(4)
	check(count == 1, `un seul calcul ({count})`)
end
-- Un client qui ment sur son clic ne change que son image.
function RUN.courtclicfaux()
	start()
	robbed(20, -10)
	clientModule("BatController").SwungAt = function()
		return now() + 50
	end
	assert(hitNow() == 2, "scène")
	sodaHome("clic faux")
	atServer(3.2)
	check(inOwn(victim) and #sent("GlassThrow") == 0, "la personne frappée rentre à son heure")
	atServer(5.05)
	check(cutscene.InScene(hitter) == nil and walkSpeed(hitter) == WALK, "lui est libre à la sienne")
	check(EXPOSED == 0, "et son film ne dure pas plus que sa protection")
	atServer(8.6)
	check(cutscene.InScene(victim) == nil and CAMERA.CameraType == "Enum.CameraType.Custom" and stage() == nil, "rien ne reste")
	local sentUp = 0
	for _, call in serverCalls("SwingBat") do
		sentUp += call.args.n
	end
	check(sentUp == 0, "son message de coup ne porte aucune valeur")
end

---------------------------------------------------------------- ce que Plan voit de la map
function RUN.courtvue()
	start()
	local stageModule = requireModule(SHARED:FindFirstChild("Cutscene"):FindFirstChild("Stage"), "client")
	local function see(hidden, near)
		return stageModule.Sight(hidden or {}, near or shopOf(bob):GetPivot().Position)(Vector3.new(400, 5, 0), Vector3.new(60, 0, 0))
	end
	local function box(name, x, transparency)
		return make("Part", { Name = name, Anchored = true, Transparency = transparency or 0, CFrame = CFrame.new(x, 5, 0), Size = Vector3.new(1, 10, 10) }, MAP)
	end
	check(see() == nil, "rien devant : rien")
	local wall = box("Mur", 450.5)
	local hit = see()
	check(hit and near(hit.Distance, 50, 0.01) and hit.Glass == false and hit.Part == wall, "un mur à 50 studs")
	local ghost = box("MurInvisible", 420, 1)
	check(near(see().Distance, 50, 0.01), "une pièce invisible ne compte pas")
	ghost.Transparency = 0.96
	check(near(see().Distance, 50, 0.01), "ni à 0,96")
	ghost.Transparency = 0
	ghost.LocalTransparencyModifier = 1
	check(near(see().Distance, 50, 0.01), "ni une pièce que ce joueur ne voit pas")
	ghost.LocalTransparencyModifier = 0
	check(near(see().Distance, 19.5, 0.01) and near(see({ ghost }).Distance, 50, 0.01), "visible, elle compte, sauf si la scène la cache")
	ghost.Transparency = 0.35
	check(see().Part == wall, "translucide, mais pas une vitre : elle ne compte pas")
	local store = make("Model", { Name = "STORE_Z1_Banc" }, MAP)
	addTag(store, "NPCStore")
	ghost.Parent = make("Model", { Name = "Window" }, store)
	check(see().Glass == true and see().Part == ghost, "dans la vitrine d'un magasin : du verre")
	ghost.Transparency = 0
	check(see().Glass == false and see().Part == ghost, "son cadre opaque : un mur")
	ghost:Destroy()
	local pane = make("Part", { Name = "Pane_L", Anchored = true, CanQuery = false, Transparency = 0.65, CFrame = CFrame.new(430, 5, 0), Size = Vector3.new(0.3, 10, 10) }, shopOf(bob))
	hit = see()
	check(hit.Part == pane and hit.Glass and near(hit.Distance, 30, 0.01), "une vitre de boutique, qu'un rayon ne voit pas (CanQuery coupé)")
	check(see(nil, shopOf(bob):GetPivot().Position + Vector3.new(0, 0, 130)).Part == wall, "boutique loin de la personne frappée : ses vitres ne sont pas relevées")
	pane.CFrame = CFrame.new(430, 5, 5.5)
	check(near(see().Distance, 50, 0.01), "à côté de la vitre : le mur")
	pane.CFrame = CFrame.new(455, 5, 0)
	check(see().Part == wall, "derrière le mur : le mur")
	pane.CFrame = CFrame.new(430, 5, 0)
	pane.Transparency = 1
	check(see().Part == wall, "vitre pas montrée : le mur")
	local root = rootOf(bob)
	moveTo(bob, Vector3.new(-60, 9, 0))
	check(close(stageModule.Feet(root), Vector3.new(-60, 0, 0), 0.01), "en plein saut, ses pieds sont au sol sous lui")
end

---------------------------------------------------------------- toutes les fins : joueur, caméra, objet rendus
-- Boutique ouverte ; ce qui arrive 1 s après le clic, puis ce qui doit suivre tout de suite.
local function stopped(label, reason, event, after)
	local viewer = start()
	robbed(20, -10)
	local before = photo()
	assert(hitNow() == 2, "scène")
	at2(1.1)
	check(filming() and anyChip() > 0, `{label} : la scène joue à 1,1 s`)
	event(viewer)
	advance(0.15, FINE)
	check(stage() == nil and overlay(viewer) == nil and playing().Last == reason, `{label} : arrêt ({playing().Last})`)
	check(anyChip() == 0 and CLEARS > 0 and BINDS.CutsceneWalk == nil and BINDS.CutsceneCamera == nil, `{label} : pièces, fumée, touches et caméra lâchées`)
	after(viewer, before)
end
-- Sa scène à elle s'arrête sans retour chez elle : le coup la fait sortir. Celle du frappeur : elle finit la sienne.
local function thenOut(label)
	return function(viewer, before)
		check(cutscene.InScene(viewer) == nil and viewer:GetAttribute("CutsceneSafe") == nil, `{label} : libre`)
		if VIEW == "Victim" then
			check(#sent("GlassThrow") > 0, `{label} : la sortie retenue se fait`)
			atServer(5)
			check(not PvPService.IsInside(victim, shopOf(hitter)) and not inOwn(victim), `{label} : hors de la boutique, comme aujourd'hui`)
		else
			atServer(3.2)
			check(inOwn(victim) and #sent("GlassThrow") == 0, `{label} : la personne frappée rentre chez elle quand même`)
		end
		atServer(10)
		sodaHome(label)
		check(walkSpeed(viewer) == WALK, `{label} : il marche`)
	end
end
function RUN.courtmort()
	stopped("mort", "Dead", kill, function(viewer)
		spawnCharacter(viewer, Vector3.new(0, 3, 0))
		atServer(10)
		check(inOwn(victim) and cutscene.InScene(hitter) == nil and cutscene.InScene(victim) == nil and walkSpeed(viewer) == WALK, "réapparu, libre, l'autre a fini")
		sodaHome("mort")
	end)
end
function RUN.courtnuit()
	stopped("nuit", "Night", function()
		assert(night.SkipTo("Night"), "nuit")
	end, function()
		advance(1)
		check(inOwn(victim) and cutscene.InScene(hitter) == nil and cutscene.InScene(victim) == nil, "la personne frappée est chez elle, tous deux libres")
		check(CAMERA.CameraType == "Enum.CameraType.Custom" and CAMERA.FieldOfView == 70, "caméra rendue")
		sodaHome("nuit")
	end)
end
function RUN.courtcamera()
	stopped("autre scène", "Camera", function()
		CAMERA.CFrame = CFrame.new(500, 50, 500)
	end, thenOut("autre scène"))
end
function RUN.courtcaisse()
	stopped("une caisse s'ouvre", "Unbox", function(viewer)
		viewer:SetAttribute("RevealProtected", true)
	end, function(viewer)
		check(CAMERA.CameraType == "Enum.CameraType.Custom" and CAMERA.FieldOfView == 70, "caméra rendue avant qu'elle la prenne")
		viewer:SetAttribute("RevealProtected", nil)
		thenOut("une caisse s'ouvre")(viewer)
	end)
end
function RUN.courterreur()
	stopped("erreur", "Error", function()
		requireModule(CONTROLLERS.Cutscene.Cast, "client").Pose = function()
			error("cassé par le banc")
		end
	end, thenOut("erreur"))
end
function RUN.courtdepart()
	local viewer = start()
	robbed(20, -10)
	assert(hitNow() == 2, "scène")
	at2(1)
	leave(if VIEW == "Hitter" then victim else hitter)
	advance(0.1)
	check(filming() and #people() == 2, "celui qui reste garde sa scène, avec les copies")
	atServer(10)
	check(stage() == nil and playing().Last == "End" and walkSpeed(viewer) == WALK and cutscene.InScene(viewer) == nil, "elle va au bout, il est libre")
	if VIEW == "Victim" then
		check(inOwn(victim), "elle est chez elle")
	end
	local owners = countSoda()
	check(owners == 1 and STORE[hitter.UserId].Items["v-soda"] ~= nil and STORE[hitter.UserId].Display["1"] == "v-soda", "l'objet est à son propriétaire, une seule fois")
end
function RUN.courtmuet()
	local viewer = start()
	robbed(20, -10)
	assert(hitNow() == 2, "scène")
	at2(1)
	renderStep = nil
	for name in BINDS do
		BINDS[name].fn = function() end
	end
	atServer(5.05)
	check(cutscene.InScene(hitter) == nil, "images arrêtées : le serveur libère le frappeur seul")
	atServer(10)
	check(cutscene.InScene(victim) == nil and inOwn(victim) and walkSpeed(victim) == WALK, "et ramène la personne frappée")
	check(stage() == nil and CAMERA.CameraType == "Enum.CameraType.Custom" and overlay(viewer) == nil and anyChip() == 0, "le client rend tout quand même")
	sodaHome("images arrêtées")
end
-- Effets réduits, dits par le réglage du jeu ou par l'appareil : pas de scène pour lui, comme avant.
function RUN.courtreduits()
	local viewer = start()
	robbed(20, -10)
	local reduced = if VIEW == "Hitter" then hitter else victim
	if REDUCED == "client" then
		GUI_SERVICE.ReducedMotionEnabled = true
	else
		reduced:SetAttribute("VfxEnabled", false)
	end
	hitNow()
	advance(0.3)
	check(#sent("Cutscene", reduced) == (if REDUCED == "client" then 1 else 0) and #sent("Cutscene", if reduced == hitter then victim else hitter) == 1, "pas de scène pour lui, l'autre a la sienne")
	check(stage() == nil and CAMERA.CameraType == "Enum.CameraType.Custom" and #EMITS == 0, "sa caméra n'est pas touchée")
	if reduced == hitter then
		check(cutscene.InScene(hitter) == nil and walkSpeed(hitter) == WALK, "il garde la main")
	end
	atServer(3.8)
	check(inOwn(victim) and (reduced == hitter or cutscene.InScene(victim) == nil), "la personne frappée est chez elle")
	atServer(10)
	sodaHome("effets réduits")
end

-- Il porte l'objet d'un magasin : pas de scène, il ne serait pas ramené chez lui avec.
function RUN.courtporteautre()
	start()
	robbed(20, -10, { empty = true })
	assert(CarryService.StartCarry(victim, table.clone(NPC_ITEM)), "porté")
	hitNow(0, 0)
	today("il porte l'objet d'un autre", true)
	check(CarryService.IsCarrying(victim), "il le garde, comme aujourd'hui")
end

---------------------------------------------------------------- les règles d'avant tiennent avec le film court
for _, name in { "fuyard", "renfort", "passant", "poursuivi", "verroutard", "verroucamera", "verroucaisse", "verrouerreur", "menteurplaying", "menteurmissing", "menteurloading",
	"menteurdead", "menteurinvente", "menteurfin", "verroufrappeur", "verroudepart", "verroumort", "verrouretour", "verroureduit" } do
	RUN[`court{name}`] = RUN[`reel{name}`]
end
RUN.courtavantnuit = RUN.reelnuit

---------------------------------------------------------------- coupé : tout ce que ce joueur voit et ce que le serveur fait, image par image
function RUN.courttrace()
	start()
	robbed(20, -10) -- HomeRunLastThief allumé, comme au DEV avant le film court
	assert(strike(), "le coup porte")
	local n = 0
	local function line(text)
		n += 1
		print("TRACE " .. text)
	end
	local function place(cf)
		local p, l = cf.Position, cf.LookVector
		return string.format("%.3f %.3f %.3f %.3f %.3f %.3f", p.X, p.Y, p.Z, l.X, l.Y, l.Z)
	end
	for _ = 1, 360 do
		advance(FRAME)
		line(`{string.format("%.3f", now())} caméra {tostring(CAMERA.CameraType)} {place(CAMERA.CFrame)} {string.format("%.3f", CAMERA.FieldOfView)}`)
		local scene = stage()
		for _, thing in if scene then scene:GetChildren() else {} do
			local track = if thing.Name == "CutscenePerson" then trackOf(thing) else nil
			if thing:IsA("PVInstance") and string.sub(thing.Name, 1, 5) ~= "Glass" then
				line(`  {thing.Name} {place(thing:GetPivot())} {if track then track.Name .. string.format(" %.3f", track.TimePosition) else ""}`)
			end
		end
		for _, player in { hitter, victim } do
			line(`  {player.Name} {place(rootOf(player).CFrame)} {tostring(walkSpeed(player))} {tostring(player:GetAttribute("CutsceneSafe"))} {tostring(cutscene.InScene(player))}`)
		end
	end
	for _, e in REMOTE_LOG do
		local args = {}
		for i = 1, e.args.n do
			table.insert(args, tostring(e.args[i]))
		end
		line(`{string.format("%.3f", e.t)} {e.name} > {if e.to then e.to.Name else "tous"} ({table.concat(args, ", ")})`)
	end
	check(n > 2000 and #sent("Cutscene", victim) == 1 and playing().Last == "End" and Workspace:FindFirstChild("_CutsceneFx") == nil, `film long joué jusqu'au bout, aucun effet neuf créé ({n} lignes)`)
end
