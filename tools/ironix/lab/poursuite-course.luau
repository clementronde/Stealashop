--!nocheck
-- LAB, essai de la poursuite (29/11, critère de Cantin) : le porteur d'un objet fuit tout droit à pleine allure devant le
-- vigile de magasin de jour ; mesure 10 fois par seconde. NE CHANGE RIEN AU JEU : ni src/, ni la place (tout ce que ce
-- script crée vit dans le Play et disparaît au Stop ; la Speed du profil LAB est remise comme avant à la fin).
-- Pendant du modèle hors Studio : tools/ironix/poursuite/modele.sh (même critère, Humanoid et réseau parfaits).
--
-- MODE D'EMPLOI (chef code, Studio de la place LAB, un seul Play, un seul joueur) :
--   0. Vérifier le studio_id, le GameId de LAB (10779757060) et la révision des scripts ; aucun autre Play en cours.
--   1. Play (F5). Attendre que le profil soit chargé (HUD affiché) et que le perso soit dans le hub, hors tutoriel.
--   2. execute_luau côté CLIENT avec ce fichier : il arme le coureur (Humanoid:Move continu) et rend la main tout de suite.
--   3. execute_luau côté SERVEUR avec ce fichier : il pose un Script temporaire dans ServerScriptService (seul moyen de
--      toucher les vrais services : execute_luau a sa propre copie des modules) et rend la main tout de suite.
--   4. Attendre la fin (ligne « LABS,FIN » dans la sortie) : environ 7 × (DUREE + 6) s, soit ~2 min 30 avec les réglages
--      par défaut. Lire la sortie (get_console_output) : lignes « LABS, » (serveur) et « LABC, » (client), en CSV. Lire
--      d'abord « LABS,CONFIG,… » : la configuration effectivement chargée par ce serveur au moment de l'essai.
--   5. Stop. Pour une autre zone : changer ZONE plus bas et refaire 1 à 4 (les deux exécutions). Zone 6 : SENS = "hub"
--      (pas de rue au-delà) ; zone 1 : cas à part (panneau 0, voir COURSES).
-- Ce qu'il mesure (option A de Cantin, 29/11, vigile de magasin de jour en V3, base = marche d'un porteur au panneau,
-- objet compris) : par course, la fin de l'approche, puis la pente de l'écart (studs/s) et l'écart 5 s et 10 s après.
-- Attendu : 0,5 × et 0,9 × le panneau, l'écart baisse (base − marche) ; 1 ×, 1,1 × et 2 ×, il reste à D ; arrêt net ou
-- demi-tour à MANOEUVRE_A s, au panneau : capture. Zone 1 (panneau 0) : Speed 0 (marche = base, écart stable) et
-- Chase.Zone1SpeedRequired (écart stable), plus l'arrêt net et le demi-tour à Speed 0.
-- Il s'arrête tout seul (sans rien toucher) si GameEnv.IsLab est faux, s'il n'y a pas exactement un joueur, ou si le
-- joueur porte déjà quelque chose.
--
-- CHEMIN LE PLUS COURT VERS « PORTEUR POURSUIVI » : CarryService.StartCarry(joueur, payload NPCItem), l'appel même que
-- fait StoreHeistService.grantItem à la prise de l'objet sur le rayon ; GuardService l'écoute (OnCarryStarted) et lance
-- le vigile du magasin StoreId (vigile de ronde en DEV, sinon GuardSpawn), après Chase.StartDelay. Aucun crochet de test
-- n'existe pour la poursuite (pas d'attribut *Test, rien au panneau admin : ForceNextUnbox choisit seulement le contenu
-- du prochain colis, il faudrait casser la vitrine et ouvrir un colis). SlotId vaut « LAB_Poursuite » (aucun vrai
-- rayon) ; à la fin, CarryService.FailNoDrop(joueur, "LabFin") : l'objet ne tombe pas, le vigile abandonne et rentre
-- (un avertissement de StoreHeistService sur un objet inconnu est possible et sans effet).
-- Speed : DataService.Get(joueur).Stats.Speed = multiple × panneau ÷ trail, puis StatsService.Refresh (la marche du jeu :
-- Formulas.WalkSpeed(Speed, trail) × 0,9 du portage, posé une fois par CarryService). Remise comme avant à la fin.
--
-- Sorties (une ligne par échantillon, toutes les 0,1 s ; t = workspace:GetServerTimeNow(), commun aux deux machines) :
--   LABS,course,t,phase,ecart_recu,ecart_estime,D,ws_vigile,v_vigile_reelle,ws_porteur,v_porteur_recue,lag_s,ping_serveur_s
--     ecart_recu   : à plat, vigile → copie du porteur reçue par le serveur ;
--     ecart_estime : vigile → position estimée (reçue + vitesse au sol bornée à la marche × ClientView.Lag) : l'écart que
--                    mesure la loi V3 (sans le contrôle de mur d'Estimate : la rue est droite) ;
--     ws_vigile    : Humanoid.WalkSpeed posée par le serveur (vitesse demandée) ; v_vigile_reelle : dérivée des positions ;
--     phase        : attente (avant le premier pas du vigile), approche (jusqu'à |ecart_estime − D| ≤ 1 la 1re fois),
--                    puis croisiere / rapprochement / ecart_croissant ; fin (capture, zone safe ou fin de course).
--   LABC,course,t,ecart_vu_racine,ecart_vu_corps,v_porteur_reelle,move
--     ecart_vu_racine : chez le joueur, son HumanoidRootPart → celui du vigile répliqué ; ecart_vu_corps : → la tête du
--                       vigile (l'image freinée de GuardViewController décale le corps, pas la racine) ;
--     v_porteur_reelle : dérivée de ses positions (vitesse parcourue) ; move : 1 si le coureur pousse encore.
--   LABS,RESUME,... : une ligne par course (marche, base, D, fin d'approche, pente de l'écart ensuite, écart à fin + 5 s
--     et + 10 s, manœuvre et capture).
--   LABS,CONFIG,... : en tête, lu sur le serveur testé au moment de l'essai (Features vivantes, attribut ChaseV3Test,
--     économie, Chase.V3, base du vigile de la zone, distances, portée de capture).

local ZONE = 3 -- zone du magasin (1 à 6)
-- Courses : { multiple du panneau, manœuvre (nil, "arret" ou "demitour") }. Speed affichée = multiple × panneau
-- (Zones[ZONE].SpeedRequired). Zone 1 (panneau 0) : remplacées plus bas par Speed 0, Chase.Zone1SpeedRequired, et
-- l'arrêt net et le demi-tour à Speed 0.
local COURSES = { { 0.5 }, { 0.9 }, { 1 }, { 1.1 }, { 2 }, { 1, "arret" }, { 1, "demitour" } }
local MANOEUVRE_A = 6 -- s après la prise de l'objet : arrêt net ou demi-tour (droit sur le vigile)
local DUREE = 15 -- s de course au plus par essai (le vigile part Chase.StartDelay s après la prise) : fin d'approche + 10 s
local SENS = "fond" -- "fond" : vers la zone 6 (ligne droite plus longue, pas de zone safe) ; "hub" : vers la zone safe

local LAB_GAME_ID = 10779757060
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local okEnv, GameEnv = pcall(function()
	return require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("GameEnv"))
end)
if not okEnv or type(GameEnv) ~= "table" or GameEnv.IsLab ~= true or game.GameId ~= LAB_GAME_ID then
	warn(`[LAB poursuite] ARRÊT : ce n'est pas la place LAB (GameId {game.GameId}, GameEnv.IsLab {if okEnv and type(GameEnv) == "table" then tostring(GameEnv.IsLab) else "illisible"})`)
	return "pas LAB"
end

-------------------------------------------------------------------------------------------------- côté CLIENT
if RunService:IsClient() then
	local player = Players.LocalPlayer
	local STEP = "LAB_PoursuiteCourse"
	player:SetAttribute("LabFini", nil) -- reste d'un essai précédent dans ce Play (valeur locale ; le serveur la reposera)
	pcall(function()
		RunService:UnbindFromRenderStep(STEP)
	end)
	-- Après le ControlModule (priorité Input) et avant la retenue au contact de GuardViewController (Input + 2) : la
	-- présentation du jeu reste intacte (comme FullStickController, Input + 1).
	RunService:BindToRenderStep(STEP, Enum.RenderPriority.Input.Value + 1, function()
		local dir = player:GetAttribute("LabDir")
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and typeof(dir) == "Vector3" and player:GetAttribute("LabCourse") ~= nil then
			humanoid:Move(dir, false)
		end
	end)
	task.spawn(function()
		local started = os.clock()
		local lastPos, lastT = nil, nil
		while os.clock() - started < 600 do
			local course = player:GetAttribute("LabCourse")
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if course ~= nil and root then
				local now = workspace:GetServerTimeNow()
				local pos = root.Position
				local v = 0
				if lastPos and lastT and now > lastT then
					v = (Vector3.new(pos.X, 0, pos.Z) - Vector3.new(lastPos.X, 0, lastPos.Z)).Magnitude / (now - lastT)
				end
				lastPos, lastT = pos, now
				local gapRoot, gapBody = -1, -1
				local folder = workspace:FindFirstChild("ActiveGuards")
				if folder then
					for _, model in folder:GetChildren() do
						if model:GetAttribute("TargetUserId") == player.UserId then
							local groot = model:FindFirstChild("HumanoidRootPart")
							local head = model:FindFirstChild("Head") or model:FindFirstChild("UpperTorso")
							if groot then
								gapRoot = (Vector3.new(groot.Position.X, 0, groot.Position.Z) - Vector3.new(pos.X, 0, pos.Z)).Magnitude
							end
							if head then
								gapBody = (Vector3.new(head.Position.X, 0, head.Position.Z) - Vector3.new(pos.X, 0, pos.Z)).Magnitude
							end
							break
						end
					end
				end
				print(string.format("LABC,%s,%.3f,%.2f,%.2f,%.2f,%d", tostring(course), now, gapRoot, gapBody, v, if player:GetAttribute("LabDir") then 1 else 0))
			else
				lastPos, lastT = nil, nil
			end
			if player:GetAttribute("LabFini") == true then
				break
			end
			task.wait(0.1)
		end
		pcall(function()
			RunService:UnbindFromRenderStep(STEP)
		end)
		print("LABC,FIN")
	end)
	print("[LAB poursuite] client armé : il court quand le serveur pose LabCourse ; lancer maintenant la partie SERVEUR")
	return "client armé"
end

-------------------------------------------------------------------------------------------------- côté SERVEUR
-- Le vrai travail tourne dans un Script temporaire (les vrais modules du jeu, pas la copie d'execute_luau).
local SOURCE = [==========[
local ZONE, COURSES, MANOEUVRE_A, DUREE, SENS = __ZONE__, __COURSES__, __MANOEUVRE__, __DUREE__, "__SENS__"
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage.Shared
local Services = ServerScriptService.Server.Services
local GameEnv = require(Shared.Config.GameEnv)
if GameEnv.IsLab ~= true then
	warn("[LAB poursuite] ARRÊT : GameEnv.IsLab faux")
	return
end
local Zones = require(Shared.Config.Zones)
local Chase = require(Shared.Config.Chase)
local Economy = require(Shared.Config.Economy)
local Items = require(Shared.Config.Items)
local Features = require(Shared.Config.Features)
local Balance = require(Shared.Config.Balance)
local Formulas = require(Shared.Config.Formulas)
local ChaseV3 = require(Shared.ChaseV3)
local CarryService = require(Services.CarryService)
local StatsService = require(Services.StatsService)
local DataService = require(Services.DataService)
local AntiCheatService = require(Services.AntiCheatService)
local ClientView = require(Services.Guard.ClientView)

local function say(line) print("LABS," .. line) end
local function flat(v) return Vector3.new(v.X, 0, v.Z) end

local players = Players:GetPlayers()
if #players ~= 1 then
	warn(`[LAB poursuite] ARRÊT : {#players} joueur(s), il en faut exactement 1`)
	return
end
local player = players[1]
if CarryService.IsCarrying(player) then
	warn("[LAB poursuite] ARRÊT : le joueur porte déjà quelque chose")
	return
end
local data = DataService.Get(player)
if data == nil then
	warn("[LAB poursuite] ARRÊT : profil pas chargé")
	return
end
local zone = Zones[ZONE]
local V3 = Chase.V3
player:SetAttribute("LabFini", nil)

-- Magasins de la zone (tag NPCStore, attribut Zone), dans la map ; un par essai, à tour de rôle.
local stores, byZone = {}, {}
for _, inst in CollectionService:GetTagged("NPCStore") do
	if inst:IsA("Model") and inst:IsDescendantOf(Workspace) then
		local z = inst:GetAttribute("Zone")
		byZone[z] = byZone[z] or {}
		table.insert(byZone[z], inst)
		if z == ZONE then table.insert(stores, inst) end
	end
end
table.sort(stores, function(a, b) return a.Name < b.Name end)
if #stores == 0 then
	warn(`[LAB poursuite] ARRÊT : aucun magasin NPCStore en zone {ZONE}`)
	return
end
local function centre(list)
	local sum, n = Vector3.zero, 0
	for _, m in list or {} do sum += m:GetPivot().Position; n += 1 end
	return if n > 0 then sum / n else nil
end
local c1, c6 = centre(byZone[1]), centre(byZone[6])
if c1 == nil or c6 == nil then
	warn("[LAB poursuite] ARRÊT : magasins des zones 1 et 6 introuvables (sens du couloir)")
	return
end
local axis = flat(c6 - c1).Unit -- du hub vers le fond du couloir
local dir = if SENS == "hub" then -axis else axis

-- Un objet valide (CarryService vérifie ItemId, Rarity, Zone, StoreId, SlotId, Luck).
local item
for _, it in Items.List do
	if it.Zone == ZONE then item = it; break end
end
item = item or Items.List[1]

local originalSpeed = data.Stats.Speed
local trail = StatsService.GetTrailMultiplier(player)
if type(trail) ~= "number" or trail <= 0 then trail = 1 end
-- Configuration effectivement chargée par CE serveur, au moment de l'essai : Features vivantes (Shared/LiveFeatures :
-- surcharges ConfigService ou admin comprises), attribut de Studio ChaseV3Test, modules déjà chargés par le jeu (même
-- VM : ce Script lit les mêmes tables que GuardService).
local function feat(name) return tostring((Features :: any)[name]) end
local panelBase = V3.PanelBase == true and zone.PanelCarrySpeed ~= nil
local base = if panelBase then zone.PanelCarrySpeed else zone.GuardSpeed
local panelWalk = math.min(Formulas.WalkSpeed(zone.SpeedRequired, 1) * Balance.Carry.NPCBoxSpeedMultiplier, Formulas.MaxWalkSpeed())
say(string.format("CONFIG,place %d,jeu %d,ChaseV3 %s,ChaseV3Dev %s,ChaseV3Test %s,ChaseV3.Enabled %s,ChaseContactReach %s,ChaseContactReachDev %s,economie table %s,Economy.IsDev %s",
	game.PlaceId, game.GameId, feat("ChaseV3"), feat("ChaseV3Dev"), tostring(Workspace:GetAttribute("ChaseV3Test")), tostring(ChaseV3.Enabled()),
	feat("ChaseContactReach"), feat("ChaseContactReachDev"), tostring(Economy.Version), tostring(Economy.IsDev)))
say(string.format("CONFIG,zone %d,panneau Speed %s,Chase.V3.PanelBase %s,base du vigile %.4f (%s),GuardSpeed %.4f,PanelCarrySpeed %s,marche au panneau avec l'objet %.4f,objet x %s,MaxWalkSpeed %s",
	ZONE, tostring(zone.SpeedRequired), tostring(V3.PanelBase), base, if panelBase then "PanelCarrySpeed, option A" else "GuardSpeed", zone.GuardSpeed,
	if zone.PanelCarrySpeed then string.format("%.4f", zone.PanelCarrySpeed) else "absent", panelWalk, tostring(Balance.Carry.NPCBoxSpeedMultiplier), tostring(Formulas.MaxWalkSpeed())))
say(string.format("CONFIG,D = max(%s; %s s x marche),ReturnGain %s,ReturnSurplusFactor %s,FleeLow %s,FleeHigh %s,AimLeadSeconds %s,StartDelay %s,HoldMinSpeed %s,portee %s,CatchDistance %s,BaseSeconds %s,Zone1SpeedRequired %s",
	tostring(V3.HoldDistance), tostring(V3.HoldSeconds), tostring(V3.ReturnGain), tostring(V3.ReturnSurplusFactor), tostring(V3.FleeLow), tostring(V3.FleeHigh),
	tostring(V3.AimLeadSeconds), tostring(Chase.StartDelay), tostring(Chase.HoldMinSpeed), tostring(Chase.ClientView.ContactReach), tostring(Balance.Guard.CatchDistance),
	tostring(Chase.ClientView.BaseSeconds), tostring(Chase.Zone1SpeedRequired)))
say(string.format("CONFIG,Speed d'origine %s,trail %.3g,objet %s,sens %s,courses %d,manoeuvre a %s s,duree %s s",
	tostring(originalSpeed), trail, item.Id, SENS, #COURSES, tostring(MANOEUVRE_A), tostring(DUREE)))
if not ChaseV3.Enabled() then
	warn("[LAB poursuite] la poursuite V3 n'est PAS allumée sur ce serveur : l'essai mesure la poursuite d'avant")
end
-- Zone 1 (panneau 0) : cas à part, Speed absolues (0 × panneau = 0 pour tous les multiples).
local plan = {}
if zone.SpeedRequired <= 0 then
	plan = { { speed = 0, label = "z1_speed0" }, { speed = Chase.Zone1SpeedRequired, label = "z1_speed" .. tostring(Chase.Zone1SpeedRequired) },
		{ speed = 0, maneuver = "arret", label = "z1_speed0_arret" }, { speed = 0, maneuver = "demitour", label = "z1_speed0_demitour" } }
else
	for _, c in COURSES do
		table.insert(plan, { speed = c[1] * zone.SpeedRequired, maneuver = c[2],
			label = string.format("z%d_x%s%s", ZONE, tostring(c[1]), if c[2] then "_" .. c[2] else "") })
	end
end
say("course,t,phase,ecart_recu,ecart_estime,D,ws_vigile,v_vigile_reelle,ws_porteur,v_porteur_recue,lag_s,ping_serveur_s")

local function guardOf()
	local folder = Workspace:FindFirstChild("ActiveGuards")
	if folder == nil then return nil end
	for _, model in folder:GetChildren() do
		if model:GetAttribute("TargetUserId") == player.UserId then return model end
	end
	return nil
end

local function groundAt(x, z, y0)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character, Workspace:FindFirstChild("ActiveGuards") }
	local hit = Workspace:Raycast(Vector3.new(x, y0 + 40, z), Vector3.new(0, -200, 0), params)
	return if hit then hit.Position.Y else y0
end

for index, entry in plan do
	local store = stores[(index - 1) % #stores + 1]
	local course = entry.label
	-- Attendre que plus aucun vigile ne vise le joueur (essai précédent), 30 s au plus.
	local waited = os.clock()
	while guardOf() ~= nil and os.clock() - waited < 30 do task.wait(0.5) end
	task.wait(1)
	-- Speed : multiple × panneau (Speed affichée = Speed × trail).
	data.Stats.Speed = entry.speed / trail
	StatsService.Refresh(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not (root and humanoid and humanoid.Health > 0) then
		warn("[LAB poursuite] personnage absent : essai sauté")
		continue
	end
	-- Devant la porte du magasin, au milieu de la rue (z = 0 : on ne traverse aucun Bounds), tourné vers `dir`.
	local door = store:FindFirstChild("Door", true)
	local anchor = if door and door:IsA("BasePart") then door.Position else store:GetPivot().Position
	local y = groundAt(anchor.X, 0, anchor.Y) + humanoid.HipHeight + root.Size.Y / 2
	local start = Vector3.new(anchor.X, y, 0)
	AntiCheatService.Allow(player, 3, "LAB poursuite : départ de course")
	character:PivotTo(CFrame.lookAt(start, start + dir))
	task.wait(0.5)
	local payload = {
		Kind = "NPCItem", ItemId = item.Id, Rarity = item.Rarity, Mutation = nil, Zone = ZONE,
		StoreId = store.Name, SlotId = "LAB_Poursuite", Luck = 1, Weight = nil,
	}
	local okStart, started = pcall(CarryService.StartCarry, player, payload)
	if not (okStart and started) then
		warn(`[LAB poursuite] StartCarry refusé ({started}) : essai sauté`)
		continue
	end
	local t0 = Workspace:GetServerTimeNow()
	player:SetAttribute("LabDir", dir)
	player:SetAttribute("LabCourse", course)
	local guard, guardRoot, guardHum = nil, nil, nil
	local lastG, lastP, lastT = nil, nil, nil
	local moved, approachEnd, approachGap, endReason = false, nil, nil, nil
	local cruise = {}
	local gap5, gap10, maneuverAt, maneuverGap, endAt = nil, nil, nil, nil, nil
	local carryWalk = nil -- marche du porteur, objet en main (lue au premier relevé)
	while Workspace:GetServerTimeNow() - t0 < DUREE + Chase.StartDelay do
		task.wait(0.1)
		local now = Workspace:GetServerTimeNow()
		-- Manœuvre au panneau : arrêt net (direction nulle) ou demi-tour (droit sur le vigile, sens opposé à la course).
		if entry.maneuver and maneuverAt == nil and now - t0 >= MANOEUVRE_A then
			maneuverAt = now - t0
			player:SetAttribute("LabDir", if entry.maneuver == "arret" then Vector3.zero else -dir)
		end
		if guard == nil or guard.Parent == nil then
			guard = guardOf()
			guardRoot = guard and guard:FindFirstChild("HumanoidRootPart")
			guardHum = guard and guard:FindFirstChildOfClass("Humanoid")
		end
		if not CarryService.IsCarrying(player) then endReason = "plus de portage (capture ou zone safe)" endAt = now - t0 break end
		if humanoid.WalkSpeed == 0 then endReason = "porteur immobilisé (capture)" endAt = now - t0 break end
		if guardRoot == nil then continue end
		local gpos, ppos = flat(guardRoot.Position), flat(root.Position)
		local gap = (ppos - gpos).Magnitude
		local walk = humanoid.WalkSpeed
		carryWalk = carryWalk or walk
		local lag = ClientView.Lag(player)
		local vel = flat(root.AssemblyLinearVelocity)
		if vel.Magnitude > walk and vel.Magnitude > 0 then vel = vel.Unit * walk end
		local gapEst = (ppos + vel * lag - gpos).Magnitude
		local D = math.max(V3.HoldDistance, V3.HoldSeconds * walk)
		local vg, vp = 0, 0
		if lastT and now > lastT then
			vg = (gpos - lastG).Magnitude / (now - lastT)
			vp = (ppos - lastP).Magnitude / (now - lastT)
		end
		lastG, lastP, lastT = gpos, ppos, now
		-- Le vigile de ronde (DEV) marche déjà avant la poursuite : on ne compte son départ qu'après StartDelay.
		if vg > 1 and now - t0 >= Chase.StartDelay then moved = true end
		local phase
		if not moved then
			phase = "attente"
		else
			if approachEnd == nil and gapEst <= D + 1 then approachEnd, approachGap = now - t0, gapEst end
			if approachEnd == nil then phase = "approche"
			elseif math.abs(gapEst - D) <= 1 then phase = "croisiere"
			elseif gapEst < D then phase = "rapprochement"
			else phase = "ecart_croissant" end
			if maneuverAt ~= nil then phase = entry.maneuver end
			-- Pente et écarts à fin + 5 s / + 10 s : course tout droit seulement (avant la manœuvre).
			if approachEnd and maneuverAt == nil then
				table.insert(cruise, { now - t0, gapEst })
				if gap5 == nil and now - t0 >= approachEnd + 5 then gap5 = gapEst end
				if gap10 == nil and now - t0 >= approachEnd + 10 then gap10 = gapEst end
			end
			if maneuverAt ~= nil and maneuverGap == nil then maneuverGap = gapEst end
		end
		local okPing, ping = pcall(function() return player:GetNetworkPing() end)
		say(string.format("%s,%.3f,%s,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.3f,%.3f", course, now, phase, gap, gapEst, D,
			guardHum and guardHum.WalkSpeed or -1, vg, walk, vp, lag, if okPing then ping else -1))
	end
	player:SetAttribute("LabCourse", nil)
	player:SetAttribute("LabDir", nil)
	if CarryService.IsCarrying(player) then
		pcall(CarryService.FailNoDrop, player, "LabFin")
	end
	-- Pente de l'écart estimé après l'approche (moindres carrés, à partir d'1 s après sa fin).
	local n, sx, sy, sxx, sxy = 0, 0, 0, 0, 0
	for _, p in cruise do
		if approachEnd and p[1] >= approachEnd + 1 then
			n += 1; sx += p[1]; sy += p[2]; sxx += p[1] * p[1]; sxy += p[1] * p[2]
		end
	end
	local slope = if n >= 5 then (n * sxy - sx * sy) / (n * sxx - sx * sx) else nil
	local w = carryWalk or humanoid.WalkSpeed
	local maneuverText = "aucune"
	if entry.maneuver then
		maneuverText = string.format("%s à %s s (écart %s) : %s", entry.maneuver, if maneuverAt then string.format("%.2f", maneuverAt) else "jamais",
			if maneuverGap then string.format("%.1f", maneuverGap) else "—",
			if endAt and maneuverAt and endAt >= maneuverAt then string.format("fin %.2f s après", endAt - maneuverAt) else "PAS DE FIN (pas pris ?)")
	end
	say(string.format("RESUME,%s,magasin %s,Speed %s,porteur %.3f studs/s,base du vigile %.3f (marche - base %+.3f),D %.1f,fin d'approche %s,pente ensuite %s,écart à fin+5 s %s,à fin+10 s %s,manoeuvre %s,fin : %s",
		course, store.Name, tostring(entry.speed), w, base, w - base, math.max(V3.HoldDistance, V3.HoldSeconds * w),
		if approachEnd then string.format("%.2f s (écart %.1f)", approachEnd, approachGap) else "jamais",
		if slope then string.format("%.3f studs/s", slope) else "—",
		if gap5 then string.format("%.2f", gap5) else "—", if gap10 then string.format("%.2f", gap10) else "—",
		maneuverText, (endReason or "durée écoulée") .. (if endAt then string.format(" à %.2f s", endAt) else "")))
end

data.Stats.Speed = originalSpeed
StatsService.Refresh(player)
player:SetAttribute("LabFini", true)
say("FIN")
script:Destroy()
]==========]

local list, text = {}, {}
for i, c in COURSES do
	list[i] = if c[2] then string.format("{ %s, %q }", tostring(c[1]), c[2]) else string.format("{ %s }", tostring(c[1]))
	text[i] = tostring(c[1]) .. (if c[2] then "/" .. c[2] else "")
end
local source = SOURCE
	:gsub("__ZONE__", tostring(ZONE))
	:gsub("__COURSES__", function() return "{ " .. table.concat(list, ", ") .. " }" end)
	:gsub("__MANOEUVRE__", tostring(MANOEUVRE_A))
	:gsub("__DUREE__", tostring(DUREE))
	:gsub("__SENS__", SENS)
local ServerScriptService = game:GetService("ServerScriptService")
local old = ServerScriptService:FindFirstChild("_LAB_PoursuiteCourse")
if old then
	old:Destroy()
end
local runner = Instance.new("Script")
runner.Name = "_LAB_PoursuiteCourse"
runner.Source = source
runner.Parent = ServerScriptService
print(`[LAB poursuite] serveur lancé : zone {ZONE}, courses {table.concat(text, " ")}, {DUREE} s par course, sens {SENS}`)
return "serveur lancé"
