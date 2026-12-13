---------------------------------------------------------------- scénarios « coup refusé sans impact » (Cantin, 11/12)
-- Après le monde du banc a16 (magasins A « STORE_Z1_Superette » et B « STORE_Z1_Kiosque » de la zone 1, joueur local
-- LOCAL, autre joueur OTHER) : une boutique de OTHER (porte Plot_1), puis les vrais WindowService, WindowController,
-- ShatterController et HitController. Un coup du joueur local = clic sur l'outil, marqueur Impact de la piste factice.
local MODE = REFUSED_MODE
local ON = MODE ~= "coupe"
local A, B = "STORE_Z1_Superette", "STORE_Z1_Kiosque"

local function main()
	print("== Banc refusedhit, scénario " .. MODE)
	-- Lot vitres (13/12, L-889, Features.WindowHPOnGlassDev allumé dans le scénario regle) : propriétés de Roblox absentes du
	-- faux d'a16 (ajout pur, aucune vérification changée) : BillboardGui.SizeOffset sur les modèles de barres, et
	-- Camera.ViewportSize / WorldToViewportPoint (projection en perspective) sur la caméra du monde. Copie d'avant :
	-- tests.luau.avant-vitres.
	do
		local function known(inst, key, value)
			rawget(inst, "_known")[key] = true
			if rawget(inst, "_props")[key] == nil then
				rawget(inst, "_props")[key] = value
			end
		end
		for _, gui in ReplicatedStorage.Assets.UI:GetDescendants() do
			if gui:IsA("BillboardGui") then
				known(gui, "SizeOffset", Vector2.new(0, 0))
			end
		end
		local cam = Workspace.CurrentCamera
		known(cam, "ViewportSize", Vector2.new(1280, 720))
		known(cam, "WorldToViewportPoint", function(self, p)
			local q = self.CFrame:PointToObjectSpace(p)
			local depth = -q.Z
			local focal = 360 / math.tan(math.rad(self.FieldOfView) / 2)
			local d = if depth > 1e-3 then depth else 1e-3
			return Vector3.new(640 + q.X * focal / d, 360 - q.Y * focal / d, depth), depth > 0
		end)
	end
	-- Boutique de OTHER (UserId 2), à l'écart des magasins : sa porte est une vitrine « Plot ».
	local plot = new("Model", { Name = "PLOT_Test" })
	plot.WorldPivot = CFrame.new(-40, 0, 20)
	new("Part", { Name = "Window", Size = Vector3.new(6, 7, 0.4), CFrame = CFrame.new(-40, 4, 20) }, plot)
	plot:SetAttribute("PlotIndex", 1)
	plot:SetAttribute("OwnerUserId", 2)
	plot.Parent = Workspace.Map
	addTag(plot, "PlayerPlot")

	local WS = requireModule(MODULES["server/Services/WindowService.luau"], "server")
	WS.Init()
	taskLib.spawn(WS.Start)
	local WC = requireModule(MODULES["client/Controllers/WindowController.luau"], "client")
	local SC = requireModule(MODULES["client/Controllers/ShatterController.luau"], "client")
	local HC = requireModule(MODULES["client/Controllers/HitController.luau"], "client")
	requireModule(MODULES["client/Controllers/AnimationController.luau"], "client")
	WC.Init()
	taskLib.spawn(WC.Start)
	taskLib.spawn(SC.Start)
	taskLib.spawn(HC.Start)
	step(0.5)
	local RH = requireModule(MODULES["shared/RefusedHit.luau"], "client")
	local RHserver = requireModule(MODULES["shared/RefusedHit.luau"], "server")
	local Features = requireModule(MODULES["shared/Config/Features.luau"], "client")
	local Balance = requireModule(MODULES["shared/Config/Balance.luau"], "server")
	local SkillTree = requireModule(MODULES["shared/Config/SkillTree.luau"], "client")
	local HeistStores = requireModule(MODULES["server/Services/Heist/HeistStores.luau"], "server")

	print("\n== 1. Interrupteur")
	if MODE == "prodon" then
		check(Features.RefusedHitNoFx == true, "prodon : RefusedHitNoFx allumé dans le faux arbre")
	else
		check(Features.RefusedHitNoFx == false and Features.RefusedHitNoFxDev == true, "fichier : PROD false, DEV true (convention des voisins)")
	end
	check(RH.on() == ON and RHserver.on() == ON, "RefusedHit.on() = " .. tostring(ON) .. " (client et serveur)")
	check(WC.GetWindow(A) ~= nil and WC.GetWindow(B) ~= nil and WC.GetWindow("Plot_1") ~= nil, "vitrines A, B et porte Plot_1 enregistrées")

	-- Espions : retours de verre locaux et HitWindow envoyés par le client.
	local localHits = {}
	local realLocalHit = SC.LocalHit
	SC.LocalHit = function(id, point, track)
		table.insert(localHits, id)
		return realLocalHit(id, point, track)
	end
	local sent = {}
	local hitWindow = FAKE_NET.Client.HitWindow
	local realFire = hitWindow.Fire
	hitWindow.Fire = function(self, id, ...)
		table.insert(sent, id)
		return realFire(self, id, ...)
	end
	local function echoes(id, since)
		local n = 0
		for _, e in FAKE_REMOTES.WindowHit.sent do
			if e.args[1] == id and e.args[3] == LOCAL and e.t >= since then
				n += 1
			end
		end
		return n
	end
	local function notices(pattern, since)
		local n = 0
		for _, e in FAKE_REMOTES.Notify.sent do
			if e.to == LOCAL and e.t >= since and string.find(e.args[1], pattern, 1, true) then
				n += 1
			end
		end
		return n
	end

	DAMAGE[LOCAL] = 1 -- 1 de dégâts par coup : les vitrines de la zone 1 tiennent tous les coups du scénario
	rawget(LOCAL.Character.Humanoid, "_props").MoveDirection = Vector3.new(0, 0, 0) -- coups variés (HitVariants, L-562)
	local tool = new("Tool", { Name = "Poings" })
	tool:SetAttribute("ToolId", "Fists")
	tool.Parent = LOCAL.Character
	ANIM.NoTrack = false
	step(0.1)
	local root = LOCAL.Character.HumanoidRootPart
	local function face(id)
		if id == A then
			root.CFrame = CFrame.new(-3, 3, 15) * CFrame.Angles(0, math.pi, 0)
		elseif id == B then
			root.CFrame = CFrame.new(-3, 3, -15)
		else
			root.CFrame = CFrame.new(-40, 3, 15) * CFrame.Angles(0, math.pi, 0)
		end
	end
	-- Un clic face à `id`, puis le marqueur Impact : { local = retour local joué, muted = piste muette au marqueur,
	-- sent = HitWindow parti, echo = coup compté par le serveur, glass = son de verre local, t = heure du clic }.
	local function click(id)
		step(0.3)
		face(id)
		step(0.05)
		local t = now()
		local nLocal, nSent = #localHits, #sent
		tool.Activated:Fire()
		local track = ANIM.Last
		local muted = RH.isMuted(track)
		step(0.1)
		track:FireMarker("Impact")
		step(0.25)
		local r = {
			["local"] = #localHits > nLocal and localHits[#localHits] == id,
			muted = muted,
			sent = #sent > nSent and sent[#sent] == id,
			echo = echoes(id, t) > 0,
			glass = soundCount("Glass_Hit", t) > 0,
			t = t,
			track = track,
		}
		return r
	end
	local function serverNow()
		return Workspace:GetServerTimeNow()
	end

	print("\n== 2. Coup valide : impact joué comme avant")
	local r = click(A)
	check(r["local"] and not r.muted and r.glass, "retour local, son de verre, piste pas muette")
	check(r.sent and r.echo, "HitWindow parti et compté par le serveur")
	local started = LOCAL:GetAttribute(RHserver.StartedWindowAttribute)
	local untilAt = LOCAL:GetAttribute(RHserver.StartedUntilAttribute)
	if ON then
		check(started == A, "attribut StartedWindow = A (vitrine commencée)")
		check(type(untilAt) == "number" and math.abs(untilAt - (serverNow() + Balance.Window.OneAtATimeDuration)) < 1, "attribut StartedWindowUntil ≈ heure serveur + OneAtATimeDuration")
	else
		check(started == nil and untilAt == nil, "coupé : aucun attribut publié")
	end

	print("\n== 3. Une vitrine à la fois : coup sur B refusé")
	r = click(B)
	check(r.sent, "HitWindow part quand même (le serveur envoie son message)")
	if ON then
		check(not r["local"] and not r.glass, "refus prévu : ni retour de verre ni son de verre")
		check(r.muted, "refus prévu : piste muette à son marqueur (ni son MarkerSounds ni arrêt sur image)")
		check(not r.echo, "serveur : coup refusé, aucun WindowHit")
		check(notices("Finish the window", r.t) == 1, "message « Finish the window you started! » reçu (le message reste)")
		check(RH.isMuted(r.track), "piste encore muette juste après le marqueur")
		step(RH.MuteMax)
		check(not RH.isMuted(r.track), "plus muette après MuteMax s")
	else
		check(r["local"] and r.glass and not r.muted, "coupé : impact joué comme avant")
	end

	print("\n== 4. Capture : le verrou et l'attribut tombent")
	for _, listener in GUARD.catchListeners do
		listener(LOCAL, 1, false, false)
	end
	step(0.05)
	check(LOCAL:GetAttribute(RHserver.StartedWindowAttribute) == nil and LOCAL:GetAttribute(RHserver.StartedUntilAttribute) == nil, "après la capture : attributs retirés")
	r = click(B)
	check(r["local"] and not r.muted and r.echo, "coup sur B ensuite : valide, impact joué, compté")
	if ON then
		check(LOCAL:GetAttribute(RHserver.StartedWindowAttribute) == B, "vitrine commencée : B")
	end

	print("\n== 5. Un seul braquage à la fois (« greedy », attribut HeistStores)")
	LOCAL:SetAttribute(RHserver.HeistStoresAttribute, A)
	r = click(B)
	check(r.sent, "HitWindow part quand même")
	check(r["local"] == not ON and r.muted == ON, if ON then "braquage en cours sur A : coup sur B sans impact" else "coupé : impact joué")
	LOCAL:SetAttribute(RHserver.HeistStoresAttribute, B)
	r = click(B)
	check(r["local"] and not r.muted, "braquage en cours sur B lui-même : coup sur B avec impact")
	LOCAL:SetAttribute(RHserver.HeistStoresAttribute, "?")
	r = click(B)
	check(r["local"] == not ON, "magasin inconnu (« ? ») : tout autre magasin refusé")
	LOCAL:SetAttribute(RHserver.HeistStoresAttribute, nil)

	print("\n== 6. Zone safe : coup sur une vitrine PNJ depuis le lobby")
	local lobby = new("Part", { Name = "Lobby", Size = Vector3.new(10, 10, 10), CFrame = CFrame.new(-3, 3, -15), Anchored = true, CanCollide = false }, Workspace)
	addTag(lobby, "SafeZone")
	r = click(B)
	check(not r.echo, "serveur : refusé depuis la zone safe")
	check(r["local"] == not ON and r.muted == ON, if ON then "zone safe : sans impact" else "coupé : impact joué (comme avant)")
	lobby:Destroy()
	step(0.1)

	print("\n== 7. Porte d'une boutique : interdiction de la voler (RobCooldown_1) et verrou")
	LOCAL:SetAttribute("RobCooldown_1", serverNow() + 60)
	r = click("Plot_1")
	check(r.sent, "HitWindow part quand même")
	check(r["local"] == not ON and r.muted == ON, if ON then "interdit de voler cette boutique : sans impact" else "coupé : impact joué")
	if ON then
		check(not r.glass, "pas de son de verre local (l'écho du serveur, sans PvPService dans ce banc, ne rejoue pas l'effet)")
	end
	LOCAL:SetAttribute("RobCooldown_1", serverNow() - 1)
	r = click("Plot_1")
	check(r["local"] and not r.muted, "interdiction finie : impact joué")
	LOCAL:SetAttribute("RobCooldown_1", nil)
	plot:SetAttribute(SkillTree.Lock.UntilAttribute, serverNow() + 30)
	r = click("Plot_1")
	local lockRule = ON and SkillTree.LockOn() == true
	check(r["local"] == not lockRule and r.muted == lockRule, "boutique verrouillée (verrou " .. tostring(SkillTree.LockOn()) .. ") : impact " .. (if lockRule then "retiré" else "gardé"))
	plot:SetAttribute(SkillTree.Lock.UntilAttribute, nil)

	print("\n== 8. Coup dans le vide : rien ne change")
	step(0.3)
	root.CFrame = CFrame.new(0, 3, 0) * CFrame.Angles(0, math.pi / 2, 0)
	step(0.05)
	local nSent = #sent
	tool.Activated:Fire()
	check(ANIM.Last ~= nil and not RH.isMuted(ANIM.Last) and #sent == nSent, "animation jouée, pas muette, aucun HitWindow")
	step(0.4)

	print("\n== 9. Vitrine commencée cassée par un autre : l'attribut tombe")
	if ON then
		check(LOCAL:GetAttribute(RHserver.StartedWindowAttribute) == B, "vitrine commencée : B (avant la casse)")
	end
	OTHER.Character.HumanoidRootPart.CFrame = CFrame.new(4, 3, -14)
	DAMAGE[OTHER] = 100000
	for _, handler in FAKE_REMOTES.HitWindow.serverHandlers do
		taskLib.spawn(handler, OTHER, B)
	end
	step(0.2)
	check(WC.GetWindow(B) ~= nil and windowB:GetAttribute("Broken") == true, "B cassée par OTHER")
	check(LOCAL:GetAttribute(RHserver.StartedWindowAttribute) == nil, "attribut StartedWindow du joueur local retiré")

	print("\n== 10. HeistStores : même règle qu'otherHeist (StoreHeistService)")
	local stores = {
		{ Id = "S1", Open = true, Breaker = LOCAL, Locked = {} },
		{ Id = "S2", Open = true, Breaker = OTHER, Locked = {} },
		{ Id = "S3", Open = true, Breaker = LOCAL, Locked = { [LOCAL] = "Closed" } },
		{ Id = "S4", Open = false, Breaker = LOCAL, Locked = {} },
	}
	local function ids(payload)
		local list = HeistStores.Ids(LOCAL, stores, payload)
		table.sort(list)
		return table.concat(list, ",")
	end
	check(ids(nil) == "S1", "ouvert, cassé par lui, pas fermé pour lui : S1 seul")
	check(ids({ Kind = "NPCItem", StoreId = "S9" }) == "S1,S9", "porte un objet PNJ de S9 : S9 en plus")
	check(ids({ Kind = "NPCItem" }) == "?,S1", "objet PNJ d'un magasin inconnu : « ? »")
	check(ids({ Kind = "PlayerItem", StoreId = "S9" }) == "S1", "objet volé à un joueur : ignoré")
	check(RHserver.encodeStores({ "S2", "S1", "S2" }) == "S1,S2" and RHserver.encodeStores({}) == nil, "liste triée, sans doublon, nil si vide")
	local payloads = { [OTHER] = { Kind = "NPCItem", StoreId = "S7" } }
	HeistStores.Publish(stores, function(p)
		return payloads[p]
	end)
	if ON then
		check(LOCAL:GetAttribute("HeistStores") == "S1", "publié : joueur local = S1")
		check(OTHER:GetAttribute("HeistStores") == "S2,S7", "publié : autre joueur = S2,S7")
		check(FAR:GetAttribute("HeistStores") == nil, "publié : sans braquage, pas d'attribut")
	else
		check(LOCAL:GetAttribute("HeistStores") == nil and OTHER:GetAttribute("HeistStores") == nil, "coupé : rien de publié")
	end
	local heistSource = SOURCES["server/Services/StoreHeistService.luau"]
	local heistModule = SOURCES["server/Services/Heist/HeistStores.luau"]
	local rule = "store.Open and store.Breaker == player and not store.Locked[player]"
	check(string.find(heistSource, rule, 1, true) ~= nil and string.find(heistModule, rule, 1, true) ~= nil, "même condition dans otherHeist et HeistStores.Ids")
	check(string.find(heistSource, "payload.Kind == \"NPCItem\" and payload.StoreId ~= target.Id", 1, true) ~= nil, "otherHeist : objet PNJ d'un autre magasin (règle reprise par Ids)")
	check(string.find(heistSource, "pcall(heistStores.Publish, stores, CarryService.GetPayload)", 1, true) ~= nil, "StoreHeistService publie à chaque pas")

	print("\n== 11. AnimationController : marqueur muet pour un coup refusé")
	local anim = REAL_ANIMATION_CONTROLLER
	local soundAt = string.find(anim, "if impactMuted(entry.Anim) then", 1, true)
	local playAt = string.find(anim, "MarkerSounds.play(entry.Sound, rootPart())", 1, true)
	check(soundAt ~= nil and playAt ~= nil and soundAt < playAt, "son du marqueur : vérifie la piste muette avant de jouer")
	check(string.find(anim, "if track and not impactMuted(name) then", 1, true) ~= nil, "arrêt sur image : pas pour une piste muette")

	local warns = {}
	for _, line in LOG do
		if line.kind == "WARN" and string.find(line.text, "RefusedHit", 1, true) then
			table.insert(warns, line.text)
		end
	end
	check(#warns == 0, "aucun avertissement de RefusedHit")
end

local ok, err = pcall(main)
if not ok then
	FAILS += 1
	print("  ÉCHEC erreur : " .. tostring(err))
end
summary()
