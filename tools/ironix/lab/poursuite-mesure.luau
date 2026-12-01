--!nocheck
-- poursuite-mesure (01/12, Cantin : « je fais le test moi-même, tu regardes de ton côté ») : mesure passive des
-- poursuites du vigile de magasin de jour pendant que Cantin JOUE le vrai parcours (casser la vitrine, entrer, ouvrir un
-- colis du rayon, sortir, courir vers la zone safe). Aucune téléportation, aucun objet donné.
--
-- MODE D'EMPLOI (chef code) : pendant le Play de Cantin sur le DEV, execute_luau côté SERVEUR : crée un Script dont la
-- Source est ce fichier, dans ServerScriptService (execute_luau a sa propre copie des modules). Lecture à tout moment,
-- sans couper le Play : ServerStorage._LAB_Mesure (StringValue Resume : une ligne par poursuite ; Releves : le CSV à
-- 10 Hz). Arrêt : détruire le Script (la Speed est rendue).
--
-- Option A (zone ZONE_MULTIPLES seulement) : à chaque objet pris dans un magasin de cette zone, la Speed de la sauvegarde
-- est posée à multiple × panneau (MULTIPLES, à tour de rôle), en mémoire, puis rendue dès la fin du portage (capture,
-- zone safe, dépôt…). Ne pas couper le Play pendant un portage (la sauvegarde pourrait garder la Speed de l'essai).
-- Les autres zones : mesure à la Speed du joueur, sans rien changer.
-- 01/12 soir (essai de la rampe sous le panneau, Features.ChaseRampDev, Chase.V3.Ramp) : ordre 0,75 ×, 0,5 ×, 1 ×
-- (Cantin) ; chaque résumé donne aussi la position de départ du vigile, le début de la rampe (attribut ChaseRampAt du
-- vigile, posé par le serveur) et le lieu de capture.

local ZONE_MULTIPLES = 6 -- 01/12 : Play ciblé de la zone 6 (zone 3 : 0,75 / 0,5 / 1)
local MULTIPLES = { 0.5 }

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Shared = ReplicatedStorage.Shared
local Services = ServerScriptService.Server.Services
local GameEnv = require(Shared.Config.GameEnv)
if not (GameEnv.IsDev == true and game.GameId == 10774974820) and GameEnv.IsLab ~= true then
	warn("[LAB mesure] ARRÊT : ni DEV ni LAB")
	return
end
local Zones = require(Shared.Config.Zones)
local Chase = require(Shared.Config.Chase)
local ChaseV3 = require(Shared.ChaseV3)
local CarryService = require(Services.CarryService)
local GuardService = require(Services.GuardService)
local StatsService = require(Services.StatsService)
local DataService = require(Services.DataService)
local ClientView = require(Services.Guard.ClientView)
local V3 = Chase.V3

local folder = ServerStorage:FindFirstChild("_LAB_Mesure") or Instance.new("Folder")
folder.Name = "_LAB_Mesure"
folder.Parent = ServerStorage
local function value(name: string): StringValue
	local v = folder:FindFirstChild(name) or Instance.new("StringValue")
	v.Name = name
	v.Parent = folder
	return v
end
local resumeV, samplesV = value("Resume"), value("Releves")
local function keep(v: StringValue, line: string)
	v.Value = if v.Value == "" then line else v.Value .. "\n" .. line
end
local function say(line: string)
	print("LABM," .. line)
	keep(resumeV, line)
end
local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

-- Zones safe (tag SafeZone) : distance à plat jusqu'au bord le plus proche (0 dedans).
local safes = {}
for _, inst in CollectionService:GetTagged("SafeZone") do
	if inst:IsDescendantOf(Workspace) then
		if inst:IsA("BasePart") then
			table.insert(safes, { cf = inst.CFrame, size = inst.Size })
		elseif inst:IsA("Model") then
			local cf, size = inst:GetBoundingBox()
			table.insert(safes, { cf = cf, size = size })
		end
	end
end
local function toSafe(p: Vector3): number
	local best = math.huge
	for _, s in safes do
		local l = s.cf:PointToObjectSpace(p)
		local dx = math.max(math.abs(l.X) - s.size.X / 2, 0)
		local dz = math.max(math.abs(l.Z) - s.size.Z / 2, 0)
		best = math.min(best, math.sqrt(dx * dx + dz * dz))
	end
	return best
end

local function guardOf(player: Player): Model?
	local active = Workspace:FindFirstChild("ActiveGuards")
	if active == nil then
		return nil
	end
	for _, model in active:GetChildren() do
		if model:GetAttribute("TargetUserId") == player.UserId then
			return model
		end
	end
	return nil
end

keep(samplesV, "course,t,phase,ecart_recu,ecart_estime,D,ws_vigile,v_vigile_reelle,ws_porteur,v_porteur_recue,lag_s,reste_safe,rampe")
say(string.format("CONFIG,place %d,jeu %d,ChaseV3.Enabled %s,PanelBase %s,D = max(%s; %s s x marche),StartDelay %s,CatchDistance %s,multiples en zone %d : %s",
	game.PlaceId, game.GameId, tostring(ChaseV3.Enabled()), tostring(V3.PanelBase), tostring(V3.HoldDistance), tostring(V3.HoldSeconds),
	tostring(Chase.StartDelay), tostring(require(Shared.Config.Balance).Guard.CatchDistance), ZONE_MULTIPLES, table.concat(MULTIPLES, " ")))

do
	local okSwitch, Switch = pcall(require, Services.Guard.Switch)
	local ramp = (V3 :: any).Ramp
	local zones = {}
	for z, on in (if ramp then ramp.Zones else {}) do
		if on then table.insert(zones, tostring(z)) end
	end
	say(string.format("CONFIG,rampe sous le panneau : interrupteur %s,Gain %s,montée %s s,zones %s,LawSlack %s,SpeedSlack %s",
		if okSwitch then tostring(Switch.On("ChaseRamp")) else "module absent", tostring(ramp and ramp.Gain), tostring(ramp and ramp.Seconds),
		table.concat(zones, " "), tostring(ramp and ramp.LawSlack), tostring(ramp and ramp.SpeedSlack)))
end

local count = 0
local nextMultiple = 1
local runs: { [Player]: any } = {}
local restoreSpeed: { [Player]: number } = {}

local function restore(player: Player)
	local original = restoreSpeed[player]
	if original == nil then
		return
	end
	restoreSpeed[player] = nil
	local data = DataService.Get(player)
	if data then
		data.Stats.Speed = original
		StatsService.Refresh(player)
		say(string.format("SPEED,%s,rendue à %.17g", player.Name, original))
	end
end

local function finish(player: Player, kind: string)
	local run = runs[player]
	if run == nil then
		return
	end
	runs[player] = nil
	local now = Workspace:GetServerTimeNow()
	local ph = {}
	for k, v in run.phases do
		table.insert(ph, `{k} {v}`)
	end
	table.sort(ph)
	local base = run.base
	local where = if run.guardStart then string.format("vigile vu à %.2f s en (%.0f, %.0f, %.0f), %.1f studs du porteur (écart estimé %.1f), parti à %s",
		run.guardStart.t, run.guardStart.pos.X, run.guardStart.pos.Y, run.guardStart.pos.Z, run.guardStart.gap, run.guardStart.est,
		if run.guardMoved then string.format("%.2f s", run.guardMoved) else "jamais") else "vigile jamais vu"
	local rampText = if run.ramp then string.format("rampe à %.2f s (écart estimé %.1f, %.1f studs avant la safe, rapprochement visé %.2f)",
		run.ramp.t, run.ramp.est, run.ramp.rest, run.ramp.target) else "pas de rampe"
	local lastPos = run.lastPos
	say(string.format("RESUME,%s,zone %d,magasin %s,multiple %s,Speed affichée %.4g,porteur %.3f studs/s,base du vigile %.3f (marche - base %+.3f),D %.1f,%s,%s,fin d'approche %s,écart mini après l'approche %s,écart moyen des 3 dernières s %s,phases %s,FIN %s à %.2f s,%.1f studs de la zone safe,porteur en %s",
		run.label, run.zone, run.store, run.multiple or "sa Speed", run.shown, run.walk or -1, base, (run.walk or 0) - base,
		run.D or -1, where, rampText, if run.approachEnd then string.format("%.2f s (écart %.1f)", run.approachEnd, run.approachGap) else "jamais",
		if run.minGap < math.huge then string.format("%.1f", run.minGap) else "—",
		if #run.last > 0 then string.format("%.1f", (function()
			local sum = 0
			for _, g in run.last do
				sum += g
			end
			return sum / #run.last
		end)()) else "—",
		table.concat(ph, " / "), kind, now - run.t0, run.rest or -1,
		if lastPos then string.format("(%.0f, %.0f, %.0f)", lastPos.X, lastPos.Y, lastPos.Z) else "?"))
	restore(player)
end

local function onStart(player: Player, payload)
	if payload == nil or payload.Kind ~= "NPCItem" or type(payload.Zone) ~= "number" or Zones[payload.Zone] == nil then
		return
	end
	local zone = Zones[payload.Zone]
	count += 1
	local data = DataService.Get(player)
	local trail = StatsService.GetTrailMultiplier(player)
	if type(trail) ~= "number" or trail <= 0 then
		trail = 1
	end
	local multiple = nil
	if payload.Zone == ZONE_MULTIPLES and data and zone.SpeedRequired > 0 then
		multiple = MULTIPLES[(nextMultiple - 1) % #MULTIPLES + 1]
		nextMultiple += 1
		if restoreSpeed[player] == nil then
			restoreSpeed[player] = data.Stats.Speed
		end
		data.Stats.Speed = multiple * zone.SpeedRequired / trail
		StatsService.Refresh(player)
	end
	local shown = if data then data.Stats.Speed * trail else -1
	local base = if V3.PanelBase == true and zone.PanelCarrySpeed then zone.PanelCarrySpeed else zone.GuardSpeed
	runs[player] = {
		label = string.format("n%d_z%d_%s", count, payload.Zone, if multiple then "x" .. tostring(multiple) else "libre"),
		zone = payload.Zone, store = tostring(payload.StoreId), multiple = multiple and tostring(multiple), shown = shown,
		base = base, t0 = Workspace:GetServerTimeNow(), phases = {}, minGap = math.huge, last = {}, moved = false,
	}
	say(string.format("DEBUT,%s,zone %d,magasin %s,objet %s,Speed affichée %.4g (panneau %s)%s", runs[player].label, payload.Zone,
		tostring(payload.StoreId), tostring(payload.ItemId), shown, tostring(zone.SpeedRequired),
		if multiple then string.format(",Speed posée à %s × panneau pour ce portage", tostring(multiple)) else ""))
end

local connections = {}
table.insert(connections, CarryService.OnCarryStarted(onStart))
table.insert(connections, CarryService.OnCarryEnded(function(player, _payload, result, reason)
	task.defer(function()
		if runs[player] then
			finish(player, string.format("portage fini (%s, %s)", tostring(result), tostring(reason)))
		else
			restore(player)
		end
	end)
end))
table.insert(connections, GuardService.OnCatch(function(player, zone, night, carrying)
	if runs[player] and not night then
		finish(player, string.format("CAPTURE (zone %d, porteur %s)", zone, tostring(carrying)))
	end
end))

local lastSample = 0
local heartbeat = RunService.Heartbeat:Connect(function()
	local now = Workspace:GetServerTimeNow()
	if now - lastSample < 0.1 then
		return
	end
	lastSample = now
	for player, run in runs do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not (root and humanoid) then
			continue
		end
		local ppos = root.Position
		run.lastPos = ppos
		run.rest = toSafe(ppos)
		if run.rest <= 0 then
			finish(player, "ZONE SAFE")
			continue
		end
		local guard = guardOf(player)
		local groot = guard and guard:FindFirstChild("HumanoidRootPart")
		local ghum = guard and guard:FindFirstChildOfClass("Humanoid")
		if groot == nil then
			continue
		end
		local gpos, fpos = flat(groot.Position), flat(ppos)
		local walk = humanoid.WalkSpeed
		run.walk = run.walk or walk
		local lag = ClientView.Lag(player)
		local vel = flat(root.AssemblyLinearVelocity)
		if vel.Magnitude > walk and vel.Magnitude > 0 then
			vel = vel.Unit * walk
		end
		local gap = (fpos - gpos).Magnitude
		local gapEst = (fpos + vel * lag - gpos).Magnitude
		if run.guardStart == nil then
			run.guardStart = { t = now - run.t0, pos = groot.Position, gap = gap, est = gapEst }
		end
		local rampAt = guard:GetAttribute("ChaseRampAt")
		if run.ramp == nil and type(rampAt) == "number" and rampAt >= run.t0 then
			local zoneCfg = Zones[run.zone]
			local ratio = if run.shown > 0 and zoneCfg.SpeedRequired > 0 then run.shown / zoneCfg.SpeedRequired else 1
			local rampCfg = (V3 :: any).Ramp
			run.ramp = { t = rampAt - run.t0, est = gapEst, rest = run.rest, target = if rampCfg then rampCfg.Gain * math.max(1 - ratio, 0) else 0 }
		end
		local D = math.max(V3.HoldDistance, V3.HoldSeconds * walk)
		run.D = D
		local vg, vp = 0, 0
		if run.lastT and now > run.lastT then
			vg = (gpos - run.lastG).Magnitude / (now - run.lastT)
			vp = (fpos - run.lastP).Magnitude / (now - run.lastT)
		end
		run.lastG, run.lastP, run.lastT = gpos, fpos, now
		if vg > 1 and now - run.t0 >= Chase.StartDelay then
			if not run.moved then
				run.guardMoved = now - run.t0
			end
			run.moved = true
		end
		local phase
		if not run.moved then
			phase = "attente"
		else
			if run.approachEnd == nil and gapEst <= D + 1 then
				run.approachEnd, run.approachGap = now - run.t0, gapEst
			end
			if run.approachEnd == nil then
				phase = "approche"
			elseif math.abs(gapEst - D) <= 1 then
				phase = "croisiere"
			elseif gapEst < D then
				phase = "rapprochement"
			else
				phase = "ecart_croissant"
			end
			if run.approachEnd then
				run.minGap = math.min(run.minGap, gapEst)
				run.phases[phase] = (run.phases[phase] or 0) + 1
				table.insert(run.last, gapEst)
				if #run.last > 30 then
					table.remove(run.last, 1)
				end
			end
		end
		keep(samplesV, string.format("%s,%.2f,%s,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.3f,%.1f,%d", run.label, now - run.t0, phase, gap, gapEst, D,
			ghum and ghum.WalkSpeed or -1, vg, walk, vp, lag, run.rest, if run.ramp then 1 else 0))
	end
end)

local function stopAll()
	heartbeat:Disconnect()
	for _, disconnect in connections do
		pcall(disconnect)
	end
	for player in restoreSpeed do
		restore(player)
	end
end
Players.PlayerRemoving:Connect(restore)
script.AncestryChanged:Connect(function()
	if not script:IsDescendantOf(game) then
		stopAll()
	end
end)
print("[LAB mesure] prêt : joue le vrai parcours ; résumés dans ServerStorage._LAB_Mesure.Resume")
