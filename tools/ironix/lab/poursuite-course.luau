--!nocheck
-- LAB, essai de la poursuite (29/11, critère de Cantin ; option A, itération 1) : le porteur d'un objet fait le trajet réel
-- d'un vol, à pleine allure, de la sortie du magasin jusqu'à la zone safe la plus proche, devant le vigile de magasin de
-- jour ; mesure 10 fois par seconde. NE CHANGE RIEN AU JEU : ni src/, ni la place (tout ce que ce script crée vit dans le
-- Play et disparaît au Stop ; la Speed du profil LAB est remise comme avant à la fin).
-- Pendant du modèle hors Studio : tools/ironix/poursuite/modele.sh (ligne droite, Humanoid et réseau parfaits).
--
-- MODE D'EMPLOI (chef code, Studio de la place LAB, un seul Play, un seul joueur, DE JOUR : la nuit, le mur ferme le
-- couloir et ce sont les vigiles de nuit) :
--   0. Vérifier le studio_id, le GameId de LAB (10779757060) et la révision des scripts ; aucun autre Play en cours.
--   1. Play (F5). Attendre que le profil soit chargé (HUD affiché) et que le perso soit dans le hub, hors tutoriel.
--   2. execute_luau côté CLIENT avec ce fichier : il arme le coureur (Humanoid:Move continu le long du trajet que le
--      serveur lui donne) et rend la main tout de suite.
--   3. execute_luau côté SERVEUR avec ce fichier : il pose un Script temporaire dans ServerScriptService (seul moyen de
--      toucher les vrais services : execute_luau a sa propre copie des modules) et rend la main tout de suite.
--   4. Vidéo : chaque course commence par « LABS,VIDEO,<course>,<début> » (début = heure serveur, GetServerTimeNow, du
--      départ), puis le porteur attend PAUSE s devant la porte : lancer la capture à cette ligne. Puis la prise de
--      l'objet et la course.
--   5. Attendre la fin (ligne « LABS,FIN ») : environ 4 × 25 s, soit ~1 min 40 en zone 3 avec les réglages par défaut.
--      Lire la sortie (get_console_output) : lignes « LABS, » (serveur) et « LABC, » (client), en CSV. Lire d'abord
--      « LABS,CONFIG,… » (la configuration effectivement chargée par ce serveur au moment de l'essai), puis
--      « LABS,TRAJET,… » (comment le trajet a été trouvé) et « LABS,RESUME,… » (une ligne par course).
--   6. Stop. Pour une autre zone : changer ZONE plus bas et refaire 1 à 5 (les deux exécutions).
-- Ce qu'il mesure (option A de Cantin, 29/11, vigile de magasin de jour en V3, base = marche d'un porteur au panneau,
-- objet compris) : par course, l'écart à la fin de l'approche, puis l'écart à l'arrivée en zone safe, ou l'instant de la
-- capture et la distance qui restait jusqu'à la zone safe. Attendu : 0,5 × et 0,9 × le panneau, l'écart baisse
-- (base − marche) ; 1 × et 1,1 ×, il reste à D. Arrêt net et demi-tour (MANOEUVRES = true) : capture. Zone 1 (panneau
-- 0) : cas à part, Speed 0 (marche = base) et Chase.Zone1SpeedRequired.
-- Il s'arrête tout seul (sans rien toucher) si GameEnv.IsLab est faux, s'il n'y a pas exactement un joueur, si le joueur
-- porte déjà quelque chose, ou sans zone safe (tag SafeZone) dans la map.
--
-- TRAJET (pris dans la map à l'exécution) : départ à DEPART_PORTE studs devant la porte (`Door` du magasin), du côté de
-- l'axe du couloir (droite qui passe par les magasins de zone 1 et de zone 6) ; arrivée à DANS_SAFE studs à l'intérieur
-- de la zone safe (volume tagué `SafeZone`) la plus proche de la porte, au point de son volume le plus proche du départ.
-- Entre les deux : PathfindingService (agent de 2 studs de rayon, sans saut) ; s'il échoue, trois segments (départ → axe
-- du couloir → axe en face de la zone safe → arrivée). Le serveur envoie les points au client (attribut LabPath) ; le
-- client avance vers le point suivant (Humanoid:Move), passe au suivant à moins de 3 studs, et après le dernier garde la
-- même direction.
--
-- CHEMIN LE PLUS COURT VERS « PORTEUR POURSUIVI » : CarryService.StartCarry(joueur, payload NPCItem), l'appel même que
-- fait StoreHeistService.grantItem à la prise de l'objet sur le rayon ; GuardService l'écoute (OnCarryStarted) et lance
-- le vigile du magasin StoreId (vigile de ronde en DEV, sinon GuardSpawn), après Chase.StartDelay. Aucun crochet de test
-- n'existe pour la poursuite. SlotId vaut « LAB_Poursuite » (aucun vrai rayon) ; à la fin, CarryService.FailNoDrop(
-- joueur, "LabFin") : l'objet ne tombe pas, le vigile abandonne et rentre (un avertissement de StoreHeistService sur un
-- objet inconnu est possible et sans effet).
-- Speed : DataService.Get(joueur).Stats.Speed = multiple × panneau ÷ trail, puis StatsService.Refresh (la marche du jeu :
-- Formulas.WalkSpeed(Speed, trail) × 0,9 du portage, posé une fois par CarryService). Remise comme avant à la fin.
--
-- Sorties (une ligne par échantillon, toutes les 0,1 s ; t = workspace:GetServerTimeNow(), commun aux deux machines) :
--   LABS,course,t,phase,ecart_recu,ecart_estime,D,ws_vigile,v_vigile_reelle,ws_porteur,v_porteur_recue,lag_s,ping_serveur_s,reste_safe
--     ecart_recu   : à plat, vigile → copie du porteur reçue par le serveur ;
--     ecart_estime : vigile → position estimée (reçue + vitesse au sol bornée à la marche × ClientView.Lag) : l'écart que
--                    mesure la loi V3 (sans le contrôle de mur d'Estimate) ;
--     ws_vigile    : Humanoid.WalkSpeed posée par le serveur (vitesse demandée) ; v_vigile_reelle : dérivée des positions ;
--     phase        : attente (avant le premier pas du vigile), approche (jusqu'à |ecart_estime − D| ≤ 1 la 1re fois),
--                    puis croisiere / rapprochement / ecart_croissant, arret / demitour (après la manœuvre) ;
--     reste_safe   : studs de trajet restant jusqu'au bord de la zone safe.
--   LABC,course,t,ecart_vu_racine,ecart_vu_corps,v_porteur_reelle,point
--     ecart_vu_racine : chez le joueur, son HumanoidRootPart → celui du vigile répliqué ; ecart_vu_corps : → la tête du
--                       vigile (l'image freinée de GuardViewController décale le corps, pas la racine) ;
--     v_porteur_reelle : dérivée de ses positions (vitesse parcourue) ; point : n° du point de trajet visé (0 : manœuvre).
--   LABS,CONFIG,... : en tête, lu sur le serveur testé au moment de l'essai (Features vivantes, attribut ChaseV3Test,
--     économie, Chase.V3, base du vigile de la zone, distances, portée de capture).
--   LABS,VIDEO,<course>,<début> ; LABS,TRAJET,<course>,... ; LABS,RESUME,<course>,... (une ligne par course).

local ZONE = 3 -- zone du magasin (1 à 6)
-- Courses : multiples du panneau (Speed affichée = multiple × Zones[ZONE].SpeedRequired). Zone 1 (panneau 0) : remplacées
-- plus bas par Speed 0 et Chase.Zone1SpeedRequired.
local MULTIPLES = { 0.5, 0.9, 1, 1.1 }
local MANOEUVRES = false -- true : en plus, au panneau, un arrêt net et un demi-tour (droit sur le vigile) à MANOEUVRE_A s
local MANOEUVRE_A = 6 -- s après la prise de l'objet
local PAUSE = 3 -- s devant la porte avant la prise de l'objet (capture vidéo : ligne LABS,VIDEO juste avant)
local DUREE = 40 -- s de course au plus par essai (sécurité : la course finit d'elle-même en zone safe ou à la capture)
local DEPART_PORTE = 5 -- studs devant la porte du magasin
local DANS_SAFE = 4 -- studs à l'intérieur de la zone safe pour le dernier point

local LAB_GAME_ID = 10779757060
local DEV_GAME_ID = 10774974820 -- 01/12 : le LAB est l'atelier de Clément ; Cantin a autorisé ces essais sur le DEV
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local okEnv, GameEnv = pcall(function()
	return require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("GameEnv"))
end)
if not okEnv or type(GameEnv) ~= "table"
	or not ((GameEnv.IsLab == true and game.GameId == LAB_GAME_ID) or (GameEnv.IsDev == true and game.GameId == DEV_GAME_ID))
then
	warn(`[LAB poursuite] ARRÊT : ni la place LAB ni la place DEV (GameId {game.GameId}, GameEnv.IsLab {if okEnv and type(GameEnv) == "table" then tostring(GameEnv.IsLab) else "illisible"})`)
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
	local function flat(v)
		return Vector3.new(v.X, 0, v.Z)
	end
	-- Trajet reçu du serveur (attribut LabPath, « x,y,z;x,y,z;… »), relu quand il change.
	local pathText, points, index, lastDir = nil, {}, 1, nil
	local function readPath()
		local text = player:GetAttribute("LabPath")
		if text == pathText then
			return
		end
		pathText, points, index, lastDir = text, {}, 1, nil
		if type(text) == "string" then
			for part in string.gmatch(text, "[^;]+") do
				local x, y, z = string.match(part, "^([^,]+),([^,]+),([^,]+)$")
				if x then
					table.insert(points, Vector3.new(tonumber(x), tonumber(y), tonumber(z)))
				end
			end
		end
	end
	-- Après le ControlModule (priorité Input) et avant la retenue au contact de GuardViewController (Input + 2) : la
	-- présentation du jeu reste intacte (comme FullStickController, Input + 1).
	RunService:BindToRenderStep(STEP, Enum.RenderPriority.Input.Value + 1, function()
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not (humanoid and root) or player:GetAttribute("LabCourse") == nil then
			return
		end
		-- Manœuvre posée par le serveur (arrêt net : zéro ; demi-tour : vers le vigile) : elle passe avant le trajet.
		local override = player:GetAttribute("LabDir")
		if typeof(override) == "Vector3" then
			humanoid:Move(override, false)
			return
		end
		readPath()
		local pos = flat(root.Position)
		while points[index] and (flat(points[index]) - pos).Magnitude < 3 do
			index += 1
		end
		local target = points[index]
		if target then
			local d = flat(target) - pos
			if d.Magnitude > 1e-3 then
				lastDir = d.Unit
			end
		end
		if lastDir then
			humanoid:Move(lastDir, false)
		end
	end)
	task.spawn(function()
		local started = os.clock()
		local lastPos, lastT = nil, nil
		while os.clock() - started < 900 do
			local course = player:GetAttribute("LabCourse")
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if course ~= nil and root then
				local now = workspace:GetServerTimeNow()
				local pos = root.Position
				local v = 0
				if lastPos and lastT and now > lastT then
					v = (flat(pos) - flat(lastPos)).Magnitude / (now - lastT)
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
								gapRoot = (flat(groot.Position) - flat(pos)).Magnitude
							end
							if head then
								gapBody = (flat(head.Position) - flat(pos)).Magnitude
							end
							break
						end
					end
				end
				local point = if typeof(player:GetAttribute("LabDir")) == "Vector3" then 0 else index
				print(string.format("LABC,%s,%.3f,%.2f,%.2f,%.2f,%d", tostring(course), now, gapRoot, gapBody, v, point))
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
local ZONE, MULTIPLES, MANOEUVRES, MANOEUVRE_A, PAUSE, DUREE, DEPART_PORTE, DANS_SAFE = __ZONE__, __MULTIPLES__, __MANOEUVRES__, __MANOEUVRE__, __PAUSE__, __DUREE__, __DEPART__, __DANS__
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")
local PathfindingService = game:GetService("PathfindingService")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage.Shared
local Services = ServerScriptService.Server.Services
local GameEnv = require(Shared.Config.GameEnv)
if GameEnv.IsLab ~= true and not (GameEnv.IsDev == true and game.GameId == 10774974820) then
	warn("[LAB poursuite] ARRÊT : ni LAB ni DEV")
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
local WindowService = require(Services.WindowService)
local NightCycleService = require(Services.NightCycleService)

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
	warn("[LAB poursuite] ARRÊT : magasins des zones 1 et 6 introuvables (axe du couloir)")
	return
end
local axis = flat(c6 - c1).Unit -- du hub vers le fond du couloir
-- Point de l'axe du couloir (droite par les centres des zones 1 et 6) en face de `p`.
local function onAxis(p)
	local q = flat(c1) + axis * flat(p - c1):Dot(axis)
	return Vector3.new(q.X, p.Y, q.Z)
end

-- Zones safe : volumes tagués SafeZone (pièce, ou modèle : sa boîte englobante).
local safes = {}
for _, inst in CollectionService:GetTagged("SafeZone") do
	if inst:IsDescendantOf(Workspace) then
		if inst:IsA("BasePart") then
			table.insert(safes, { inst = inst, cf = inst.CFrame, size = inst.Size })
		elseif inst:IsA("Model") then
			local cf, size = inst:GetBoundingBox()
			table.insert(safes, { inst = inst, cf = cf, size = size })
		end
	end
end
if #safes == 0 then
	warn("[LAB poursuite] ARRÊT : aucune zone safe (tag SafeZone) dans la map")
	return
end
-- Point du volume le plus proche de `p` (à plat ; hauteur de `p`), et `p` est-il dedans (à plat) ?
local function closestIn(s, p, inset)
	local l = s.cf:PointToObjectSpace(p)
	local hx, hz = math.max(s.size.X / 2 - inset, 0), math.max(s.size.Z / 2 - inset, 0)
	local w = s.cf:PointToWorldSpace(Vector3.new(math.clamp(l.X, -hx, hx), l.Y, math.clamp(l.Z, -hz, hz)))
	return Vector3.new(w.X, p.Y, w.Z)
end
local function inside(s, p)
	local l = s.cf:PointToObjectSpace(p)
	return math.abs(l.X) <= s.size.X / 2 and math.abs(l.Z) <= s.size.Z / 2
end
local function inAnySafe(p)
	for _, s in safes do
		if inside(s, p) then return true end
	end
	return false
end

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
say(string.format("CONFIG,D = max(%s; %s s x marche),ReturnGain %s,ReturnSurplusFactor %s,FleeLow %s,FleeHigh %s,AimLeadSeconds %s,StartDelay %s,HoldMinSpeed %s,portee %s,CatchDistance %s,BaseSeconds %s,Zone1SpeedRequired %s,ReturnDistance %s",
	tostring(V3.HoldDistance), tostring(V3.HoldSeconds), tostring(V3.ReturnGain), tostring(V3.ReturnSurplusFactor), tostring(V3.FleeLow), tostring(V3.FleeHigh),
	tostring(V3.AimLeadSeconds), tostring(Chase.StartDelay), tostring(Chase.HoldMinSpeed), tostring(Chase.ClientView.ContactReach), tostring(Balance.Guard.CatchDistance),
	tostring(Chase.ClientView.BaseSeconds), tostring(Chase.Zone1SpeedRequired), tostring(zone.ReturnDistance)))
say(string.format("CONFIG,Speed d'origine %s,trail %.3g,objet %s,zones safe %d,manoeuvres %s,pause %s s,duree max %s s",
	tostring(originalSpeed), trail, item.Id, #safes, tostring(MANOEUVRES), tostring(PAUSE), tostring(DUREE)))
if not ChaseV3.Enabled() then
	warn("[LAB poursuite] la poursuite V3 n'est PAS allumée sur ce serveur : l'essai mesure la poursuite d'avant")
end
-- Zone 1 (panneau 0) : cas à part, Speed absolues (0 × panneau = 0 pour tous les multiples).
local plan = {}
if zone.SpeedRequired <= 0 then
	plan = { { speed = 0, label = "z1_speed0" }, { speed = Chase.Zone1SpeedRequired, label = "z1_speed" .. tostring(Chase.Zone1SpeedRequired) } }
	if MANOEUVRES then
		table.insert(plan, { speed = 0, maneuver = "arret", label = "z1_speed0_arret" })
		table.insert(plan, { speed = 0, maneuver = "demitour", label = "z1_speed0_demitour" })
	end
else
	for _, m in MULTIPLES do
		table.insert(plan, { speed = m * zone.SpeedRequired, label = string.format("z%d_x%s", ZONE, tostring(m)) })
	end
	if MANOEUVRES then
		table.insert(plan, { speed = zone.SpeedRequired, maneuver = "arret", label = string.format("z%d_x1_arret", ZONE) })
		table.insert(plan, { speed = zone.SpeedRequired, maneuver = "demitour", label = string.format("z%d_x1_demitour", ZONE) })
	end
end
-- 01/12 (deuxième essai sur le DEV) : la nuit est tombée au milieu des courses (joueur renvoyé chez lui). Jour forcé
-- 10 min (NightCycleService.SkipTo, Studio seulement) ; le cycle reprend ensuite tout seul.
say(`CONFIG,jour forcé 600 s : {tostring(NightCycleService.SkipTo("Day", 600))}`)
say("course,t,phase,ecart_recu,ecart_estime,D,ws_vigile,v_vigile_reelle,ws_porteur,v_porteur_recue,lag_s,ping_serveur_s,reste_safe")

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
	-- 01/12 : de y0 + 4 et non + 40 (sur le DEV, le rayon tombait sur la marquise au-dessus du trottoir, à y 22).
	local hit = Workspace:Raycast(Vector3.new(x, y0 + 4, z), Vector3.new(0, -200, 0), params)
	return if hit then hit.Position.Y else y0
end

-- Trajet du vol : départ devant la porte → zone safe la plus proche. Renvoie points, méthode, zone safe visée.
local function routeOf(store, lift)
	-- 01/12 (Cantin, après trois essais où le vigile restait coincé) : le processus normal. Vitrine cassée, le porteur
	-- est DANS le magasin, DEPART_PORTE studs derrière la vitrine, y prend l'objet et sort par la vitrine. Avant, il
	-- partait de devant la porte sans être entré : à la fin du chrono, le braquage se fermait (rideau baissé) et le
	-- vigile restait coincé derrière.
	local window = store:FindFirstChild("Window", true)
	local anchor = if window and window:IsA("BasePart") then window.Position else store:GetPivot().Position
	local street = onAxis(anchor)
	local out = flat(street - anchor)
	if out.Magnitude < 1 then out = flat(store:GetPivot().LookVector) end
	out = out.Unit
	local s0 = anchor - out * DEPART_PORTE
	local start = Vector3.new(s0.X, groundAt(s0.X, s0.Z, anchor.Y) + lift, s0.Z)
	local safe, best = nil, math.huge
	for _, s in safes do
		local d = (flat(closestIn(s, anchor, 0)) - flat(anchor)).Magnitude
		if d < best then safe, best = s, d end
	end
	local edge = closestIn(safe, start, 0)
	local goal = closestIn(safe, start, DANS_SAFE)
	goal = Vector3.new(goal.X, groundAt(goal.X, goal.Z, start.Y) + lift, goal.Z)
	local points, method = nil, nil
	local okPath, path = pcall(function()
		local p = PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = false, WaypointSpacing = 8 })
		p:ComputeAsync(start, goal)
		return p
	end)
	if okPath and path and path.Status == Enum.PathStatus.Success then
		points = {}
		for _, wp in path:GetWaypoints() do
			table.insert(points, Vector3.new(wp.Position.X, start.Y, wp.Position.Z))
		end
		method = "PathfindingService"
	else
		points = { start, onAxis(start), onAxis(goal), goal }
		method = "repli (axe du couloir)" .. (if okPath and path then " : " .. tostring(path.Status) else "")
	end
	-- Le dernier point est dans la zone safe ; on l'y prolonge un peu (le client garde la direction après le dernier).
	return start, points, method, safe, edge
end

-- 01/12 (premier essai sur le DEV) : vitrine et porte fermées, le vigile reste enfermé dans le magasin. Comme dans un
-- vrai vol, la vitrine est cassée d'abord (vraie chaîne WindowService._Hit, joueur posé devant, outil en main) ; elle
-- reste ouverte la durée du braquage puis se reconstruit.
local function breakWindow(store, lift)
	local id = WindowService.GetWindowId(store)
	local win = store:FindFirstChild("Window", true)
	if type(id) ~= "string" or not (win and win:IsA("BasePart")) then
		say(`FENETRE,{store.Name},pas de vitrine reconnue : pas de casse`)
		return
	end
	local front = win.Position
	local out = flat(onAxis(front) - front)
	out = if out.Magnitude > 1e-3 then out.Unit else flat(store:GetPivot().LookVector).Unit
	local spot = front + out * 4
	spot = Vector3.new(spot.X, groundAt(spot.X, spot.Z, front.Y) + lift, spot.Z)
	local tries = 0
	while not WindowService.IsBroken(id) and tries < 40 do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			AntiCheatService.Allow(player, 1, "LAB poursuite : casse de la vitrine")
			character:PivotTo(CFrame.lookAt(spot, Vector3.new(front.X, spot.Y, front.Z)))
			for _, container in { character, player:FindFirstChild("Backpack") } do
				for _, child in (if container then container:GetChildren() else {}) do
					if child:IsA("Tool") and child:GetAttribute("ToolId") ~= nil and child.Parent ~= character then
						humanoid:EquipTool(child)
					end
				end
			end
			WindowService._Hit(player, id)
		end
		tries += 1
		task.wait(0.25)
	end
	say(`FENETRE,{store.Name},cassée {tostring(WindowService.IsBroken(id))},{tries} coup(s)`)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid:UnequipTools()
	end
end

-- Studs de trajet restant depuis `p` jusqu'au dernier point (projection sur le segment le plus proche).
local function remainingOf(points, p)
	local bestD, bestRest = math.huge, 0
	local fp = flat(p)
	for i = 1, #points - 1 do
		local a, b = flat(points[i]), flat(points[i + 1])
		local ab = b - a
		local len = ab.Magnitude
		local t = if len > 1e-6 then math.clamp((fp - a):Dot(ab) / (len * len), 0, 1) else 0
		local q = a + ab * t
		local d = (fp - q).Magnitude
		if d < bestD then
			local rest = (1 - t) * len
			for j = i + 1, #points - 1 do rest += (flat(points[j + 1]) - flat(points[j])).Magnitude end
			bestD, bestRest = d, rest
		end
	end
	return bestRest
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
	breakWindow(store, humanoid.HipHeight + root.Size.Y / 2)
	local start, points, method, safe, edge = routeOf(store, humanoid.HipHeight + root.Size.Y / 2)
	-- Longueur du trajet jusqu'au bord de la zone safe (le dernier point est DANS_SAFE studs plus loin, dedans).
	local total = remainingOf(points, start)
	local toEdge = math.max(total - DANS_SAFE, 0)
	local encoded = {}
	for i, p in points do encoded[i] = string.format("%.2f,%.2f,%.2f", p.X, p.Y, p.Z) end
	say(string.format("TRAJET,%s,magasin %s,%s,%d points,%.1f studs jusqu'au bord de la zone safe %s (bord le plus proche %.1f studs à vol d'oiseau)",
		course, store.Name, method, #points, toEdge, safe.inst:GetFullName(), (flat(edge) - flat(start)).Magnitude))
	AntiCheatService.Allow(player, 3, "LAB poursuite : départ de course")
	local face = if #points >= 2 then flat(points[2] - points[1]) else axis
	character:PivotTo(CFrame.lookAt(start, start + (if face.Magnitude > 1e-3 then face.Unit else axis)))
	-- Vidéo : la ligne, puis PAUSE s devant la porte, puis la prise.
	say(string.format("VIDEO,%s,%.3f", course, Workspace:GetServerTimeNow() + PAUSE))
	task.wait(PAUSE)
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
	player:SetAttribute("LabDir", nil)
	player:SetAttribute("LabPath", table.concat(encoded, ";"))
	player:SetAttribute("LabCourse", course)
	local guard, guardRoot, guardHum = nil, nil, nil
	local lastG, lastP, lastT = nil, nil, nil
	local moved, approachEnd, approachGap = false, nil, nil
	local maneuverAt, maneuverGap, endAt, endKind, endGap, endRest = nil, nil, nil, nil, nil, nil
	local lastGapEst, lastRest = nil, toEdge
	local carryWalk = nil -- marche du porteur, objet en main (lue au premier relevé)
	while Workspace:GetServerTimeNow() - t0 < DUREE + Chase.StartDelay do
		task.wait(0.1)
		local now = Workspace:GetServerTimeNow()
		local ppos = root.Position
		-- Arrivée en zone safe (copie serveur du porteur) : fin de course, écart du dernier relevé.
		if inAnySafe(ppos) then
			endAt, endKind, endGap, endRest = now - t0, "zone safe", lastGapEst, 0
			break
		end
		if guard == nil or guard.Parent == nil then
			guard = guardOf()
			guardRoot = guard and guard:FindFirstChild("HumanoidRootPart")
			guardHum = guard and guard:FindFirstChildOfClass("Humanoid")
		end
		-- Manœuvre (MANOEUVRES) : arrêt net, ou demi-tour droit sur le vigile.
		if entry.maneuver and maneuverAt == nil and now - t0 >= MANOEUVRE_A then
			maneuverAt = now - t0
			local back = if guardRoot then flat(guardRoot.Position - ppos) else -flat(root.AssemblyLinearVelocity)
			player:SetAttribute("LabDir", if entry.maneuver == "arret" or back.Magnitude < 1e-3 then Vector3.zero else back.Unit)
		end
		local rest = math.max(remainingOf(points, ppos) - DANS_SAFE, 0)
		if not CarryService.IsCarrying(player) or humanoid.WalkSpeed == 0 then
			endAt, endKind, endGap, endRest = now - t0, if CarryService.IsCarrying(player) then "capture (porteur immobilisé)" else "capture (plus de portage hors zone safe)", lastGapEst, lastRest
			break
		end
		lastRest = rest
		if guardRoot == nil then continue end
		local gpos = flat(guardRoot.Position)
		local fpos = flat(ppos)
		local gap = (fpos - gpos).Magnitude
		local walk = humanoid.WalkSpeed
		carryWalk = carryWalk or walk
		local lag = ClientView.Lag(player)
		local vel = flat(root.AssemblyLinearVelocity)
		if vel.Magnitude > walk and vel.Magnitude > 0 then vel = vel.Unit * walk end
		local gapEst = (fpos + vel * lag - gpos).Magnitude
		lastGapEst = gapEst
		local D = math.max(V3.HoldDistance, V3.HoldSeconds * walk)
		local vg, vp = 0, 0
		if lastT and now > lastT then
			vg = (gpos - lastG).Magnitude / (now - lastT)
			vp = (fpos - lastP).Magnitude / (now - lastT)
		end
		lastG, lastP, lastT = gpos, fpos, now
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
			if maneuverAt ~= nil then
				phase = entry.maneuver
				maneuverGap = maneuverGap or gapEst
			end
		end
		local okPing, ping = pcall(function() return player:GetNetworkPing() end)
		say(string.format("%s,%.3f,%s,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.3f,%.3f,%.1f", course, now, phase, gap, gapEst, D,
			guardHum and guardHum.WalkSpeed or -1, vg, walk, vp, lag, if okPing then ping else -1, rest))
	end
	player:SetAttribute("LabCourse", nil)
	player:SetAttribute("LabDir", nil)
	player:SetAttribute("LabPath", nil)
	if CarryService.IsCarrying(player) then
		pcall(CarryService.FailNoDrop, player, "LabFin")
	end
	local w = carryWalk or humanoid.WalkSpeed
	local D = math.max(V3.HoldDistance, V3.HoldSeconds * w)
	local finText
	if endKind == "zone safe" then
		finText = string.format("ARRIVÉE EN ZONE SAFE à %.2f s, écart %s", endAt, if endGap then string.format("%.1f", endGap) else "— (vigile jamais vu)")
	elseif endKind then
		finText = string.format("%s à %.2f s, à %.1f studs de la zone safe, dernier écart %s", string.upper(endKind), endAt, endRest or -1,
			if endGap then string.format("%.1f", endGap) else "—")
	else
		finText = string.format("durée écoulée (%s s) sans zone safe ni capture, à %.1f studs de la zone safe", tostring(DUREE), lastRest or -1)
	end
	local maneuverText = "aucune"
	if entry.maneuver then
		maneuverText = string.format("%s à %s s (écart %s)", entry.maneuver, if maneuverAt then string.format("%.2f", maneuverAt) else "jamais",
			if maneuverGap then string.format("%.1f", maneuverGap) else "—")
	end
	say(string.format("RESUME,%s,magasin %s,Speed %s,porteur %.3f studs/s,base du vigile %.3f (marche - base %+.3f),D %.1f,trajet %.1f studs (%s),fin d'approche %s,manoeuvre %s,%s",
		course, store.Name, tostring(entry.speed), w, base, w - base, D, toEdge, method,
		if approachEnd then string.format("%.2f s, écart %.1f", approachEnd, approachGap) else "jamais",
		maneuverText, finText))
end

data.Stats.Speed = originalSpeed
StatsService.Refresh(player)
player:SetAttribute("LabFini", true)
say("FIN")
script:Destroy()
]==========]

local list = {}
for i, m in MULTIPLES do
	list[i] = tostring(m)
end
local source = SOURCE
	:gsub("__ZONE__", tostring(ZONE))
	:gsub("__MULTIPLES__", function() return "{ " .. table.concat(list, ", ") .. " }" end)
	:gsub("__MANOEUVRES__", tostring(MANOEUVRES))
	:gsub("__MANOEUVRE__", tostring(MANOEUVRE_A))
	:gsub("__PAUSE__", tostring(PAUSE))
	:gsub("__DUREE__", tostring(DUREE))
	:gsub("__DEPART__", tostring(DEPART_PORTE))
	:gsub("__DANS__", tostring(DANS_SAFE))
local ServerScriptService = game:GetService("ServerScriptService")
local old = ServerScriptService:FindFirstChild("_LAB_PoursuiteCourse")
if old then
	old:Destroy()
end
local runner = Instance.new("Script")
runner.Name = "_LAB_PoursuiteCourse"
runner.Source = source
runner.Parent = ServerScriptService
print(`[LAB poursuite] serveur lancé : zone {ZONE}, multiples {table.concat(list, " ")}, manœuvres {tostring(MANOEUVRES)}, trajet jusqu'à la zone safe`)
return "serveur lancé"
