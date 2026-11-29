--!nocheck
-- LAB, essai de la poursuite (29/11) : retard réseau du vigile chez le joueur, à 0, 50, 100, 150 et 250 ms d'aller-retour
-- simulés. NE CHANGE RIEN AU JEU : ni src/, ni la place ; tout ce que ce script crée vit dans le Play (Script temporaire,
-- dossier Workspace/_SANDBOX_IRONIX/_LAB_Reseau, RemoteEvent de mesure) ; la Speed du profil LAB et les réglages réseau
-- de Studio sont remis comme avant à la fin.
--
-- Pour chaque niveau, une course comme poursuite-course.luau (zone 3, Speed = 2 × panneau : le vigile reste à peu près
-- à sa distance de croisière, il court vite et longtemps), puis :
--   * ping_client : Players.LocalPlayer:GetNetworkPing() (Roblox : « round-trip, isolated network latency … in seconds »,
--     aller-retour en secondes), moyenne pendant la course ; ping_serveur : player:GetNetworkPing() lu par le serveur ;
--   * lag_jeu : Guard/ClientView.Lag(joueur) tel que le serveur le calcule (min(BaseSeconds + LagPingFactor × ping
--     serveur, MaxSeconds), Config/Chase.ClientView et Chase.LagPingFactor) ; lag_formule_client : la même formule avec
--     le ping du client ; plafond : le ping à partir duquel la formule bute sur MaxSeconds ((Max − Base) ÷ facteur) ;
--   * décalage visuel réel du vigile chez le joueur : le serveur envoie la place de la racine du vigile à chaque image,
--     horodatée par workspace:GetServerTimeNow() (horloge commune aux deux machines) ; le client relève 20 fois par
--     seconde la place qu'il voit (racine répliquée, et tête : l'image freinée de GuardViewController décale le corps),
--     et cherche sur la trajectoire du serveur l'instant où le vigile y était : retard = t_client − cet instant (en
--     secondes ; médiane et moyenne) ; décalage = distance à la place du serveur au même instant (studs).
--
-- LATENCE SIMULÉE (à vérifier au premier essai, je ne suis pas sûr qu'elle se règle en plein Play) :
--   METHODE = "MinDelay" : settings().Network.InboundNetworkMinDelayMs et OutboundNetworkMinDelayMs (doc Roblox :
--     « Adds latency to playtest connections », serveur → client et client → serveur, en ms, sécurité Plugin : réglés
--     par la partie lancée depuis execute_luau, pas par le Script du jeu), chacun à la moitié de l'aller-retour visé ;
--   METHODE = "IncomingReplicationLag" : settings().Network.IncomingReplicationLag (secondes, « delay all incoming
--     messages » de la machine qui le règle), à la moitié de l'aller-retour visé.
--   Contrôle : si ping_client ne suit pas le niveau visé (écart de plus de 40 %), la ligne LABR le signale. Alors :
--   régler la latence à la main avant le Play (File > Studio Settings > Network, mêmes noms), mettre NIVEAUX = { le
--   niveau } et refaire un Play par niveau.
--
-- MODE D'EMPLOI (chef code, Studio de la place LAB, un seul joueur, aucun autre Play) :
--   1. Play (F5), profil chargé, perso dans le hub, hors tutoriel.
--   2. execute_luau côté CLIENT avec ce fichier (il arme le coureur et la mesure, rend la main tout de suite).
--   3. execute_luau côté SERVEUR avec ce fichier (il pose le Script temporaire et le fil qui change la latence, rend la
--      main tout de suite).
--   4. Attendre « LABR,FIN » : environ 5 × (MESURE + 20) s, soit ~2 min 30. Lire la sortie : lignes « LABR, » (client).
--   5. Stop. Vérifier que File > Studio Settings > Network est revenu à 0 (le script le remet, sauf s'il est coupé).
-- Il s'arrête tout seul si GameEnv.IsLab est faux.

local NIVEAUX = { 0, 50, 100, 150, 250 } -- aller-retour visé (ms)
local METHODE = "MinDelay" -- ou "IncomingReplicationLag"
local MESURE = 8 -- s de course par niveau
local ZONE, MULTIPLE, SENS = 3, 2, "fond"

local LAB_GAME_ID = 10779757060
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local okEnv, GameEnv = pcall(function()
	return require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("GameEnv"))
end)
if not okEnv or type(GameEnv) ~= "table" or GameEnv.IsLab ~= true or game.GameId ~= LAB_GAME_ID then
	warn(`[LAB réseau] ARRÊT : ce n'est pas la place LAB (GameId {game.GameId})`)
	return "pas LAB"
end

-------------------------------------------------------------------------------------------------- côté CLIENT
if RunService:IsClient() then
	local player = Players.LocalPlayer
	local Chase = require(ReplicatedStorage.Shared.Config.Chase) -- réglages seulement (copie d'execute_luau)
	local CV = Chase.ClientView
	local base, top, factor = CV.BaseSeconds, CV.MaxSeconds, Chase.LagPingFactor
	print(string.format("LABR,INFO,BaseSeconds %.3f,MaxSeconds %.3f,LagPingFactor %s,plafond atteint à ping = %.3f s (aller-retour si GetNetworkPing est l'aller-retour)",
		base, top, tostring(factor), (top - base) / factor))
	print("LABR,niveau_ms,ping_client_s,ping_serveur_s,lag_jeu_s,lag_formule_client_s,plafond_atteint,retard_racine_median_s,retard_racine_moyen_s,decalage_racine_moyen_studs,retard_corps_median_s,decalage_corps_moyen_studs,n,controle")
	local STEP = "LAB_PoursuiteReseau"
	pcall(function()
		RunService:UnbindFromRenderStep(STEP)
	end)
	RunService:BindToRenderStep(STEP, Enum.RenderPriority.Input.Value + 1, function()
		local dir = player:GetAttribute("LabDir")
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid and typeof(dir) == "Vector3" then
			humanoid:Move(dir, false)
		end
	end)
	local server = {} -- { t, x, z, v }
	local seen = {} -- { t, rx, rz, bx, bz }
	local pings = {}
	local meta = {}
	local function median(list)
		if #list == 0 then
			return -1
		end
		table.sort(list)
		return list[math.ceil(#list / 2)]
	end
	-- Instant du serveur où le vigile était au plus près de (x, z), autour de t ; nil si trop loin de sa trajectoire.
	local function matchTime(t, x, z)
		local best, bestT = math.huge, nil
		for i = 2, #server do
			local a, b = server[i - 1], server[i]
			if b[1] >= t - 1.5 and a[1] <= t + 0.3 then
				local ax, az, bx, bz = a[2], a[3], b[2], b[3]
				local dx, dz = bx - ax, bz - az
				local len2 = dx * dx + dz * dz
				local u = if len2 > 1e-9 then math.clamp(((x - ax) * dx + (z - az) * dz) / len2, 0, 1) else 0
				local px, pz = ax + u * dx, az + u * dz
				local d = math.sqrt((x - px) ^ 2 + (z - pz) ^ 2)
				if d < best then
					best, bestT = d, a[1] + u * (b[1] - a[1])
				end
			end
		end
		return if best <= 2 then bestT else nil
	end
	local function serverAt(t)
		for i = 2, #server do
			local a, b = server[i - 1], server[i]
			if a[1] <= t and b[1] >= t then
				local u = if b[1] > a[1] then (t - a[1]) / (b[1] - a[1]) else 0
				return a[2] + u * (b[2] - a[2]), a[3] + u * (b[3] - a[3]), b[4]
			end
		end
		return nil
	end
	local function report(level)
		local rootLag, bodyLag, rootOff, bodyOff = {}, {}, {}, {}
		for _, s in seen do
			local sx, sz, v = serverAt(s[1])
			if sx and v and v > 10 then
				local tr = matchTime(s[1], s[2], s[3])
				if tr then
					table.insert(rootLag, s[1] - tr)
				end
				local tb = matchTime(s[1], s[4], s[5])
				if tb then
					table.insert(bodyLag, s[1] - tb)
				end
				table.insert(rootOff, math.sqrt((s[2] - sx) ^ 2 + (s[3] - sz) ^ 2))
				table.insert(bodyOff, math.sqrt((s[4] - sx) ^ 2 + (s[5] - sz) ^ 2))
			end
		end
		local function mean(list)
			if #list == 0 then
				return -1
			end
			local sum = 0
			for _, x in list do
				sum += x
			end
			return sum / #list
		end
		local pingC = mean(pings)
		local formula = math.min(base + factor * pingC, top)
		local check = "ok"
		if level > 0 and math.abs(pingC * 1000 - level) > 0.4 * level then
			check = string.format("ping client %.0f ms au lieu de %d : latence simulée non prise, voir l'en-tête", pingC * 1000, level)
		end
		local meanRoot = mean(rootLag)
		print(string.format("LABR,%d,%.3f,%.3f,%.3f,%.3f,%s,%.3f,%.3f,%.2f,%.3f,%.2f,%d,%s", level, pingC, meta.pingServer or -1,
			meta.lag or -1, formula, if base + factor * pingC >= top then "oui" else "non", median(rootLag), meanRoot,
			mean(rootOff), median(bodyLag), mean(bodyOff), #rootLag, check))
	end
	task.spawn(function()
		local sandbox = workspace:WaitForChild("_SANDBOX_IRONIX", 120)
		local folder = sandbox and sandbox:WaitForChild("_LAB_Reseau", 60)
		local remote = folder and folder:WaitForChild("Mesure", 60)
		if remote == nil then
			warn("[LAB réseau] client : RemoteEvent de mesure introuvable (partie serveur pas lancée ?)")
			return
		end
		local level = nil
		local done = false
		remote.OnClientEvent:Connect(function(kind, a, b)
			if kind == "debut" then
				level, server, seen, pings, meta = a, {}, {}, {}, {}
			elseif kind == "g" then
				for _, s in a do
					table.insert(server, s)
				end
				meta.pingServer, meta.lag = b.ping, b.lag
			elseif kind == "fin" then
				report(a)
				level = nil
			elseif kind == "tout" then
				done = true
			end
		end)
		while not done do
			if level ~= nil then
				local now = workspace:GetServerTimeNow()
				table.insert(pings, player:GetNetworkPing())
				local guards = workspace:FindFirstChild("ActiveGuards")
				if guards then
					for _, model in guards:GetChildren() do
						if model:GetAttribute("TargetUserId") == player.UserId then
							local root = model:FindFirstChild("HumanoidRootPart")
							local body = model:FindFirstChild("Head") or model:FindFirstChild("UpperTorso") or root
							if root and body then
								table.insert(seen, { now, root.Position.X, root.Position.Z, body.Position.X, body.Position.Z })
							end
							break
						end
					end
				end
			end
			task.wait(0.05)
		end
		pcall(function()
			RunService:UnbindFromRenderStep(STEP)
		end)
		print("LABR,FIN")
	end)
	print("[LAB réseau] client armé ; lancer maintenant la partie SERVEUR")
	return "client armé"
end

-------------------------------------------------------------------------------------------------- côté SERVEUR
local SOURCE = [==========[
local ZONE, MULTIPLE, SENS, MESURE, NIVEAUX = __ZONE__, __MULTIPLES__, "__SENS__", __MESURE__, __NIVEAUX__
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage.Shared
local Services = ServerScriptService.Server.Services
if require(Shared.Config.GameEnv).IsLab ~= true then
	warn("[LAB réseau] ARRÊT : GameEnv.IsLab faux")
	return
end
local Zones = require(Shared.Config.Zones)
local Items = require(Shared.Config.Items)
local CarryService = require(Services.CarryService)
local StatsService = require(Services.StatsService)
local DataService = require(Services.DataService)
local AntiCheatService = require(Services.AntiCheatService)
local ClientView = require(Services.Guard.ClientView)
local function flat(v) return Vector3.new(v.X, 0, v.Z) end

local player = Players:GetPlayers()[1]
local data = player and DataService.Get(player)
if #Players:GetPlayers() ~= 1 or data == nil or CarryService.IsCarrying(player) then
	warn("[LAB réseau] ARRÊT : il faut un seul joueur, profil chargé, sans rien porter")
	return
end
local sandbox = Workspace:FindFirstChild("_SANDBOX_IRONIX") or Instance.new("Folder")
sandbox.Name = "_SANDBOX_IRONIX"
sandbox.Parent = Workspace
local folder = sandbox:FindFirstChild("_LAB_Reseau") or Instance.new("Folder")
folder.Name = "_LAB_Reseau"
folder.Parent = sandbox
local remote = folder:FindFirstChild("Mesure") or Instance.new("RemoteEvent")
remote.Name = "Mesure"
remote.Parent = folder
task.wait(2) -- le client trouve le RemoteEvent

local zone = Zones[ZONE]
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
local function centre(list)
	local sum, n = Vector3.zero, 0
	for _, m in list or {} do sum += m:GetPivot().Position; n += 1 end
	return if n > 0 then sum / n else nil
end
local c1, c6 = centre(byZone[1]), centre(byZone[6])
if #stores == 0 or c1 == nil or c6 == nil then
	warn("[LAB réseau] ARRÊT : magasins introuvables")
	return
end
local axis = flat(c6 - c1).Unit
local dir = if SENS == "hub" then -axis else axis
local item
for _, it in Items.List do
	if it.Zone == ZONE then item = it; break end
end
item = item or Items.List[1]
local originalSpeed = data.Stats.Speed
local trail = StatsService.GetTrailMultiplier(player)
if type(trail) ~= "number" or trail <= 0 then trail = 1 end

local function guardOf()
	local active = Workspace:FindFirstChild("ActiveGuards")
	if active == nil then return nil end
	for _, model in active:GetChildren() do
		if model:GetAttribute("TargetUserId") == player.UserId then return model end
	end
	return nil
end

for index, level in NIVEAUX do
	-- Le fil d'execute_luau (sécurité Plugin) règle la latence quand l'attribut LabNiveau change, et répond LabNiveauPret.
	script:SetAttribute("LabNiveauPret", nil)
	script:SetAttribute("LabNiveau", level)
	local asked = os.clock()
	while script:GetAttribute("LabNiveauPret") ~= level and os.clock() - asked < 10 do task.wait(0.2) end
	task.wait(3) -- la latence s'installe
	local waited = os.clock()
	while guardOf() ~= nil and os.clock() - waited < 30 do task.wait(0.5) end
	local store = stores[(index - 1) % #stores + 1]
	data.Stats.Speed = MULTIPLE * zone.SpeedRequired / trail
	StatsService.Refresh(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not (root and humanoid) then continue end
	local door = store:FindFirstChild("Door", true)
	local anchor = if door and door:IsA("BasePart") then door.Position else store:GetPivot().Position
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local hit = Workspace:Raycast(Vector3.new(anchor.X, anchor.Y + 40, 0), Vector3.new(0, -200, 0), params)
	local start = Vector3.new(anchor.X, (if hit then hit.Position.Y else anchor.Y) + humanoid.HipHeight + root.Size.Y / 2, 0)
	AntiCheatService.Allow(player, 3, "LAB réseau : départ de course")
	character:PivotTo(CFrame.lookAt(start, start + dir))
	task.wait(0.5)
	local payload = { Kind = "NPCItem", ItemId = item.Id, Rarity = item.Rarity, Zone = ZONE, StoreId = store.Name, SlotId = "LAB_Reseau", Luck = 1 }
	local ok, started = pcall(CarryService.StartCarry, player, payload)
	if not (ok and started) then
		warn(`[LAB réseau] StartCarry refusé ({started}) : niveau {level} sauté`)
		continue
	end
	remote:FireClient(player, "debut", level)
	player:SetAttribute("LabDir", dir)
	local batch, lastPos, lastT = {}, nil, nil
	local t0 = os.clock()
	local connection = RunService.Heartbeat:Connect(function()
		local guard = guardOf()
		local groot = guard and guard:FindFirstChild("HumanoidRootPart")
		if groot == nil then return end
		local now = Workspace:GetServerTimeNow()
		local p = groot.Position
		local v = 0
		if lastPos and now > lastT then v = (flat(p) - flat(lastPos)).Magnitude / (now - lastT) end
		lastPos, lastT = p, now
		table.insert(batch, { now, p.X, p.Z, v })
		if #batch >= 6 then
			local okPing, ping = pcall(function() return player:GetNetworkPing() end)
			remote:FireClient(player, "g", batch, { ping = if okPing then ping else -1, lag = ClientView.Lag(player) })
			batch = {}
		end
	end)
	while os.clock() - t0 < MESURE + 1 and CarryService.IsCarrying(player) do task.wait(0.1) end
	connection:Disconnect()
	player:SetAttribute("LabDir", nil)
	if CarryService.IsCarrying(player) then pcall(CarryService.FailNoDrop, player, "LabFin") end
	task.wait(0.5)
	remote:FireClient(player, "fin", level)
end
data.Stats.Speed = originalSpeed
StatsService.Refresh(player)
script:SetAttribute("LabNiveau", -1) -- le fil d'execute_luau remet la latence à 0
remote:FireClient(player, "tout")
print("LABR,FIN serveur")
task.wait(5)
folder:Destroy()
script:Destroy()
]==========]

local list = {}
for i, n in NIVEAUX do
	list[i] = tostring(n)
end
local source = SOURCE
	:gsub("__ZONE__", tostring(ZONE))
	:gsub("__MULTIPLES__", tostring(MULTIPLE))
	:gsub("__SENS__", SENS)
	:gsub("__MESURE__", tostring(MESURE))
	:gsub("__NIVEAUX__", "{ " .. table.concat(list, ", ") .. " }")
local ServerScriptService = game:GetService("ServerScriptService")
local old = ServerScriptService:FindFirstChild("_LAB_PoursuiteReseau")
if old then
	old:Destroy()
end
local network = settings().Network
local function setLatency(roundTripMs: number)
	local half = math.max(roundTripMs, 0) / 2
	if METHODE == "IncomingReplicationLag" then
		network.IncomingReplicationLag = half / 1000
	else
		network.InboundNetworkMinDelayMs = half
		network.OutboundNetworkMinDelayMs = half
	end
end
local runner = Instance.new("Script")
runner.Name = "_LAB_PoursuiteReseau"
runner.Source = source
-- Fil à la sécurité d'execute_luau : lui seul peut régler NetworkSettings (sécurité Plugin).
runner:GetAttributeChangedSignal("LabNiveau"):Connect(function()
	local level = runner:GetAttribute("LabNiveau")
	if type(level) ~= "number" then
		return
	end
	local ok, err = pcall(setLatency, if level < 0 then 0 else level)
	if not ok then
		warn(`[LAB réseau] réglage de la latence refusé ({err}) : la régler à la main (voir l'en-tête)`)
	end
	runner:SetAttribute("LabNiveauPret", level)
end)
runner.Parent = ServerScriptService
print(`[LAB réseau] serveur lancé : niveaux {table.concat(list, " ")} ms, méthode {METHODE}, {MESURE} s par niveau`)
return "serveur lancé"
