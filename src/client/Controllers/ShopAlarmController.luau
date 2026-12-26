--!strict
-- ShopAlarmController (client ; L-1057, Clément 26/12 ; Features.MomentSounds) : l'alarme d'une boutique de joueur. Son seulement, chez
-- chaque joueur ; rien n'est envoyé au serveur. Un son pas encore posé dans Assets/Sounds : rien.
--   Heist_Alarm    dès que la vitre d'une boutique casse (ShatterController), en boucle. Les autres joueurs l'entendent venir de la
--                  boutique ; son propriétaire l'entend partout, à la place de TheftAlert_Siren (V0), et aussi quand son alerte de vol
--                  s'ouvre vitre déjà cassée (TheftAlertController). Elle s'arrête en fondu quand plus aucun intrus n'est debout dedans (sorti,
--                  frappé à la batte, mort), quand l'alerte du propriétaire finit, sinon au bout de MAX_TIME s.
--   Alarm_Broken   la nuit, à une boutique dont l'alarme est en panne (NightQuestService) : BURST s au début de la panne, puis SHORT s
--                  toutes les PERIOD s, pour un joueur à moins de NEAR studs seulement.
--
-- API (client) :
--   ShopAlarmController.Broken(plot, at)       la vitre de la boutique `plot` vient de casser au point `at`
--   ShopAlarmController.RingOwn() -> boolean   l'alerte de vol du joueur local s'ouvre ; faux : son pas posé, à l'appelant de jouer le sien
--   ShopAlarmController.StopOwn()              son alerte est finie
--   ShopAlarmController.Silence()              tout arrêter : le verrou sonne à la place (LockTrapController)
--   ShopAlarmController.Step(now)              un passage (now : os.clock())

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local MomentSounds = require(Shared:WaitForChild("MomentSounds"))
local NightQuests = require(Shared:WaitForChild("Config"):WaitForChild("NightQuests"))
local ShopInside = require(Shared:WaitForChild("ShopInside"))

local ALARM, BROKEN = "Heist_Alarm", "Alarm_Broken"
-- V0 de Clément (26/12), sauf NEAR (« tout près ») et SHORT, proposés.
local FADE = 0.3
local MAX_TIME = 10 - FADE -- MomentSounds retire le point 3D à 10 s
local BURST, SHORT, PERIOD = 3, 1, 15
local NEAR = 25
local STUN = "BatStun" -- BatService : attribut du joueur frappé
local REFRESH = 0.1 -- s entre deux passages

type Ring = { Sound: Sound, StopAt: number, Entered: boolean }

local ShopAlarmController = {}

local localPlayer = Players.LocalPlayer
local rings: { [Instance]: Ring } = {}
local nextAt: { [Instance]: number } = {} -- boutiques en panne : prochaine sonnerie
local scanned = false

local function mine(plot: Instance): boolean
	return plot:GetAttribute("OwnerUserId") == localPlayer.UserId
end

local function boundsOf(plot: Instance): BasePart?
	local bounds = plot:FindFirstChild("Bounds")
	return if bounds and bounds:IsA("BasePart") then bounds else nil
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then root else nil
end

local function intruderInside(plot: Instance): boolean
	local bounds = boundsOf(plot)
	for _, player in Players:GetPlayers() do
		local counts = plot:GetAttribute("OwnerUserId") ~= player.UserId and player:GetAttribute(STUN) == nil
		local root = if counts then rootOf(player) else nil
		if bounds and root and ShopInside.Contains(plot, bounds, root.Position) then
			return true
		end
	end
	return false
end

local function fade(sound: Sound)
	TweenService:Create(sound, TweenInfo.new(FADE, Enum.EasingStyle.Linear), { Volume = 0 }):Play()
	task.delay(FADE, function()
		sound:Destroy()
	end)
end

local function stop(plot: Instance)
	local ring = rings[plot]
	rings[plot] = nil
	if ring then
		fade(ring.Sound)
	end
end

-- `at` nil : pour ce joueur seul (2D).
local function start(plot: Instance, at: Vector3?)
	if rings[plot] then
		return
	end
	local sound = if at then MomentSounds.PlayAt(ALARM, at) else MomentSounds.Play(ALARM)
	if sound then
		sound.Looped = true
		rings[plot] = { Sound = sound, StopAt = os.clock() + MAX_TIME, Entered = false }
	end
end

function ShopAlarmController.Broken(plot: Instance, at: Vector3)
	start(plot, if mine(plot) then nil else at)
end

function ShopAlarmController.RingOwn(): boolean
	if not MomentSounds.Has(ALARM) then
		return false
	end
	for _, plot in CollectionService:GetTagged("PlayerPlot") do
		if mine(plot) then
			start(plot, nil)
		end
	end
	return true
end

function ShopAlarmController.StopOwn()
	for plot in table.clone(rings) do
		if mine(plot) then
			stop(plot)
		end
	end
end

function ShopAlarmController.Silence()
	for plot in table.clone(rings) do
		stop(plot)
	end
end

-- Alarme en panne ---------------------------------------------------------------------------------------------------------------

local function near(bounds: BasePart): boolean
	local root = rootOf(localPlayer)
	if root == nil then
		return false
	end
	local point, half = bounds.CFrame:PointToObjectSpace(root.Position), bounds.Size / 2
	local out = Vector3.new(math.max(math.abs(point.X) - half.X, 0), math.max(math.abs(point.Y) - half.Y, 0), math.max(math.abs(point.Z) - half.Z, 0))
	return out.Magnitude <= NEAR
end

local function sputter(plot: Instance, seconds: number)
	local bounds = boundsOf(plot)
	if bounds == nil or not near(bounds) then
		return
	end
	local sound = MomentSounds.PlayAt(BROKEN, bounds.CFrame * Vector3.new(0, 0, -bounds.Size.Z / 2)) -- la façade (contrat 10.4 : avant vers -Z)
	if sound then
		sound.Looped = true
		task.delay(seconds, fade, sound)
	end
end

local function stepBroken(now: number)
	for _, plot in CollectionService:GetTagged("PlayerPlot") do
		local at = nextAt[plot]
		if plot:GetAttribute(NightQuests.PlotAttribute) ~= true then
			nextAt[plot] = nil
		elseif at == nil then
			nextAt[plot] = now + PERIOD
			if scanned then -- premier passage : panne d'avant l'arrivée, pas de salve
				sputter(plot, BURST)
			end
		elseif now >= at then
			nextAt[plot] = now + PERIOD
			sputter(plot, SHORT)
		end
	end
	scanned = true
end

function ShopAlarmController.Step(now: number)
	for plot, ring in table.clone(rings) do
		local inside = intruderInside(plot)
		ring.Entered = ring.Entered or inside
		if now >= ring.StopAt or plot.Parent == nil or (ring.Entered and not inside) then
			stop(plot)
		end
	end
	stepBroken(now)
end

function ShopAlarmController.Start()
	while true do
		local ok, err = pcall(ShopAlarmController.Step :: any, os.clock())
		if not ok then
			warn(`[ShopAlarmController] {err}`)
		end
		task.wait(REFRESH)
	end
end

return ShopAlarmController
