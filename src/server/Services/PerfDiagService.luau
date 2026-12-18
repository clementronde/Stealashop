--!strict
-- PerfDiagService (perf phase 2, Cantin 18/12) : côté serveur du diagnostic TEMPORAIRE des pauses de streaming, DEV et
-- Studio seulement (Features.PerfDiag / PerfDiagDev ; inerte en PROD : rien n'est branché). Reçoit le résumé texte de
-- PerfDiagController (remote PerfDiagReport, au plus un toutes les 10 s par joueur) et l'imprime en UNE ligne :
--   [PerfDiag] <joueur> <résumé client> | serveur hb pire=…ms lents=N/M | antitriche N (types, portage, sanction) | objet …
-- Ajouts serveur : Heartbeat du serveur depuis la ligne précédente (pire, nombre > SLOW_HEARTBEAT s), détections de
-- l'antitriche du joueur (AntiCheatService.OnDetection, retours en arrière compris) et objet porté (ItemId, poids,
-- mutation, CarryService.GetPayload). Aucun envoi vers les clients, aucune sauvegarde.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Features = require(Config:WaitForChild("Features")) :: any
local ProductIds = require(Config:WaitForChild("ProductIds")) :: any
local Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
local AntiCheatService = require(script.Parent.AntiCheatService) :: any
local CarryService = require(script.Parent.CarryService) :: any

local SLOW_HEARTBEAT = 1 / 30 -- s (> 33 ms)

local PerfDiagService = {}

function PerfDiagService.Enabled(): boolean
	return Features.PerfDiag == true
		or (Features.PerfDiagDev == true and (ProductIds.IsDev == true or ProductIds.InStudio == true or RunService:IsStudio()))
end

local beats, slowBeats, worstBeat = 0, 0, 0
local detections: { [Player]: { string } } = {}

local function carried(player: Player): string
	local ok, payload = pcall(CarryService.GetPayload, player)
	if not ok or type(payload) ~= "table" then
		return "objet=aucun"
	end
	local mutation = payload.Mutation
	local size = if type(mutation) == "table" and mutation.Size then mutation.Size else "-"
	local effect = if type(mutation) == "table" and mutation.Effect then mutation.Effect else "-"
	return `objet={payload.ItemId} ({payload.Kind}) poids={payload.Weight or "?"}kg mutation={size}/{effect}`
end

local function onReport(player: Player, text: string)
	local list = detections[player] or {}
	detections[player] = nil
	local cheat = if #list > 0 then `antitriche {#list} ({table.concat(list, ", ")})` else "antitriche 0"
	print(
		`[PerfDiag] {player.Name} {text} | serveur hb pire={math.floor(worstBeat * 1000 + 0.5)}ms lents={slowBeats}/{beats} | {cheat} | {carried(player)}`
	)
	beats, slowBeats, worstBeat = 0, 0, 0
end

function PerfDiagService.Start()
	if not PerfDiagService.Enabled() then
		return
	end
	RunService.Heartbeat:Connect(function(dt: number)
		beats += 1
		if dt > worstBeat then
			worstBeat = dt
		end
		if dt > SLOW_HEARTBEAT then
			slowBeats += 1
		end
	end)
	AntiCheatService.OnDetection(function(player: Player, detection: any)
		local list = detections[player]
		if list == nil then
			list = {}
			detections[player] = list
		end
		local entry = `{detection.Kind}{if detection.Carrying then " en portant" else ""}{if detection.Sanctioned then " retour" else " vu"}`
		if #list < 8 then
			table.insert(list :: { string }, entry)
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		detections[player] = nil
	end)
	Net.Server.PerfDiagReport:Connect(onReport)
	print("[PerfDiag] diagnostic serveur actif (DEV ou Studio) : une ligne [PerfDiag] par résumé client")
end

return PerfDiagService
