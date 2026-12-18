--!strict
-- PerfDiagController (perf phase 2, Cantin 18/12) : diagnostic TEMPORAIRE des pauses de streaming, DEV et Studio seulement
-- (Features.PerfDiag / PerfDiagDev ; inerte en PROD). Aucune interface, aucun envoi par image : tout est agrégé ici, puis
-- un résumé texte part au serveur (remote PerfDiagReport) au plus une fois toutes les SEND_EVERY s, et tout de suite à la
-- fin d'une poursuite ; PerfDiagService l'imprime en une ligne [PerfDiag] dans la sortie du serveur.
--
-- Mesuré :
--   - pauses du jeu (Player.GameplayPaused, posé par le moteur avec StreamingIntegrityMode = PauseOutsideLoadedArea) :
--     nombre, durée cumulée, plus longue ; au début de chacune (les NOTES_MAX premières) : vitesse, position, poursuite,
--     objet porté (échelle, GetExtentsSize) et taille de la boîte du personnage (objet porté compris) ;
--   - temps d'image client (Heartbeat) : moyenne, pire, nombre d'images > SLOW_FRAME s ; vitesse horizontale maximale ;
--   - poursuite (ChaseState du serveur) : en cours, nombre de débuts.
-- Le serveur ajoute l'objet porté (ItemId, poids), les corrections de l'antitriche et le Heartbeat serveur.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Features = require(Config:WaitForChild("Features")) :: any

local SEND_EVERY = 10 -- s, au plus un résumé par période
local SLOW_FRAME = 0.05 -- s, image lente (< 20 images/s)
local NOTES_MAX = 4 -- pauses détaillées par résumé
local CARRY_VISUAL = "CarryVisual" -- nom du modèle porté (CarryService, VISUAL_NAME)

local env = (function(): (boolean, boolean)
	local module = Config:FindFirstChild("ProductIds")
	if module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return (result :: any).IsDev == true, (result :: any).InStudio == true
		end
	end
	return false, RunService:IsStudio()
end)
local isDev, inStudio = env()

local PerfDiagController = {}

function PerfDiagController.Enabled(): boolean
	return Features.PerfDiag == true or (Features.PerfDiagDev == true and (isDev or inStudio))
end

local player = Players.LocalPlayer

type Window = {
	pauses: number,
	pausedTotal: number,
	pausedMax: number,
	notes: { string },
	frames: number,
	frameSum: number,
	frameWorst: number,
	slow: number,
	speedMax: number,
	chaseStarts: number,
}

local function newWindow(): Window
	return { pauses = 0, pausedTotal = 0, pausedMax = 0, notes = {}, frames = 0, frameSum = 0, frameWorst = 0, slow = 0, speedMax = 0, chaseStarts = 0 }
end

local window = newWindow()
local pausedAt: number? = nil
local chasing = false
local lastSent = 0

local function n0(x: number): string
	return string.format("%d", math.floor(x + 0.5))
end

local function vec(v: Vector3): string
	return `{n0(v.X)}x{n0(v.Y)}x{n0(v.Z)}`
end

local function rootOf(): BasePart?
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root else nil
end

-- Objet porté et boîte du personnage (objet compris) ; calculé au début d'une pause et à l'envoi, jamais par image.
local function carryText(): string
	local character = player.Character
	if character == nil then
		return "perso=aucun"
	end
	local box = character:GetExtentsSize()
	local visual = character:FindFirstChild(CARRY_VISUAL)
	if visual == nil or not visual:IsA("Model") then
		return `porte=non boite={vec(box)}`
	end
	local model = visual :: Model
	return `porte=oui echelle={string.format("%.1f", model:GetScale())} objet={vec(model:GetExtentsSize())} boite={vec(box)}`
end

local function speedOf(root: BasePart?): number
	if root == nil then
		return 0
	end
	local v = root.AssemblyLinearVelocity
	return Vector3.new(v.X, 0, v.Z).Magnitude
end

local function onPaused()
	local now = os.clock()
	if player.GameplayPaused then
		if pausedAt == nil then
			pausedAt = now
			window.pauses += 1
			if #window.notes < NOTES_MAX then
				local root = rootOf()
				local at = if root then vec(root.Position) else "?"
				table.insert(window.notes, `[v={n0(speedOf(root))} pos={at} poursuite={if chasing then 1 else 0} {carryText()}]`)
			end
		end
	elseif pausedAt ~= nil then
		local length = now - (pausedAt :: number)
		pausedAt = nil
		window.pausedTotal += length
		window.pausedMax = math.max(window.pausedMax, length)
	end
end

local function summary(reason: string): string
	local w = window
	local mean = if w.frames > 0 then w.frameSum / w.frames else 0
	local open = if pausedAt ~= nil then " (pause en cours)" else ""
	local text = `{reason} pauses={w.pauses}{open} cumul={string.format("%.2f", w.pausedTotal)}s max={string.format("%.2f", w.pausedMax)}s`
		.. ` | image moy={string.format("%.1f", mean * 1000)}ms pire={n0(w.frameWorst * 1000)}ms lentes={w.slow}/{w.frames}`
		.. ` | vmax={n0(w.speedMax)} poursuite={if chasing then 1 else 0} debuts={w.chaseStarts} | {carryText()}`
	if #w.notes > 0 then
		text ..= ` | {table.concat(w.notes, " ")}`
	end
	return string.sub(text, 1, 900)
end

local remote: any = nil

local function send(reason: string)
	local w = window
	if remote == nil or (w.pauses == 0 and w.slow == 0 and w.chaseStarts == 0 and not chasing and reason ~= "fin-poursuite") then
		window = newWindow() -- rien à dire : fenêtre remise à zéro, aucun envoi
		lastSent = os.clock()
		return
	end
	local text = summary(reason)
	window = newWindow()
	lastSent = os.clock()
	pcall(function()
		remote:Fire(text)
	end)
end

local function step(dt: number)
	local w = window
	w.frames += 1
	w.frameSum += dt
	if dt > w.frameWorst then
		w.frameWorst = dt
	end
	if dt > SLOW_FRAME then
		w.slow += 1
	end
	local speed = speedOf(rootOf())
	if speed > w.speedMax then
		w.speedMax = speed
	end
	if os.clock() - lastSent >= SEND_EVERY then
		send("periode")
	end
end

function PerfDiagController.Start()
	if not PerfDiagController.Enabled() then
		return
	end
	lastSent = os.clock()
	player:GetPropertyChangedSignal("GameplayPaused"):Connect(onPaused)
	RunService.Heartbeat:Connect(step)
	-- Peut attendre que le serveur ait créé les remotes.
	local net = require(Shared:WaitForChild("Net"):WaitForChild("Net") :: ModuleScript) :: any
	remote = net.Client.PerfDiagReport
	net.Client.ChaseState:Connect(function(active: boolean)
		if active and not chasing then
			window.chaseStarts += 1
		end
		local ended = chasing and not active
		chasing = active
		if ended then
			send("fin-poursuite")
		end
	end)
	print("[PerfDiag] diagnostic client actif (résumé au plus toutes les 10 s dans la sortie du serveur)")
end

return PerfDiagController
