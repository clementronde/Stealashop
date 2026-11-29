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
--   4. Attendre la fin (ligne « LABS,FIN » dans la sortie) : environ 3 × (DUREE + 15) s, soit ~75 s avec les réglages
--      par défaut. Lire la sortie (get_console_output) : lignes « LABS, » (serveur) et « LABC, » (client), en CSV.
--   5. Stop. Pour une autre zone : changer ZONE plus bas et refaire 1 à 4 (les deux exécutions).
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
--   LABS,RESUME,... : une ligne par course (fin d'approche, pente de l'écart ensuite, capture).

local ZONE = 3 -- zone du magasin (1 à 6)
local MULTIPLES = { 0.5, 1, 2 } -- Speed affichée = multiple × panneau de la zone (Zones[ZONE].SpeedRequired)
local DUREE = 10 -- s de course au plus par essai (le vigile part Chase.StartDelay s après la prise)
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
local ZONE, MULTIPLES, DUREE, SENS = __ZONE__, __MULTIPLES__, __DUREE__, "__SENS__"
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
say(string.format("INFO,zone %d,panneau %s,GuardSpeed %.2f,economie table %d,ChaseV3 %s,Speed d'origine %s,trail %.3g,objet %s,sens %s,StartDelay %s,portee %s",
	ZONE, tostring(zone.SpeedRequired), zone.GuardSpeed, Economy.Version, tostring(ChaseV3.Enabled()), tostring(originalSpeed), trail, item.Id, SENS, tostring(Chase.StartDelay), tostring(Chase.ClientView.ContactReach)))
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

for index, multiple in MULTIPLES do
	local store = stores[(index - 1) % #stores + 1]
	local course = string.format("z%d_x%s", ZONE, tostring(multiple))
	-- Attendre que plus aucun vigile ne vise le joueur (essai précédent), 30 s au plus.
	local waited = os.clock()
	while guardOf() ~= nil and os.clock() - waited < 30 do task.wait(0.5) end
	task.wait(1)
	-- Speed : multiple × panneau (Speed affichée = Speed × trail).
	data.Stats.Speed = multiple * zone.SpeedRequired / trail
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
	while Workspace:GetServerTimeNow() - t0 < DUREE + Chase.StartDelay do
		task.wait(0.1)
		local now = Workspace:GetServerTimeNow()
		if guard == nil or guard.Parent == nil then
			guard = guardOf()
			guardRoot = guard and guard:FindFirstChild("HumanoidRootPart")
			guardHum = guard and guard:FindFirstChildOfClass("Humanoid")
		end
		if not CarryService.IsCarrying(player) then endReason = "plus de portage (capture ou zone safe)" break end
		if humanoid.WalkSpeed == 0 then endReason = "porteur immobilisé (capture)" break end
		if guardRoot == nil then continue end
		local gpos, ppos = flat(guardRoot.Position), flat(root.Position)
		local gap = (ppos - gpos).Magnitude
		local walk = humanoid.WalkSpeed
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
			if approachEnd then table.insert(cruise, { now - t0, gapEst }) end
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
	say(string.format("RESUME,%s,magasin %s,porteur %.2f studs/s,fin d'approche %s,pente ensuite %s,fin : %s",
		course, store.Name, humanoid.WalkSpeed, if approachEnd then string.format("%.2f s (écart %.1f)", approachEnd, approachGap) else "jamais",
		if slope then string.format("%.2f studs/s", slope) else "—", endReason or "durée écoulée"))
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
	:gsub("__MULTIPLES__", "{ " .. table.concat(list, ", ") .. " }")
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
print(`[LAB poursuite] serveur lancé : zone {ZONE}, multiples {table.concat(list, " ")}, {DUREE} s par course, sens {SENS}`)
return "serveur lancé"
