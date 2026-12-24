--!strict
-- NightQuest/Decor (client ; L-1043) : gyrophares et ouvriers sur une boutique en panne, pour tous les joueurs. Une copie locale de
-- chaque modèle de Config/NightQuests.Decor (ReplicatedStorage/Assets, n'importe quel sous-dossier) sur ses Attachments, sans
-- collision, Animations/Repair en boucle s'il y en a une ; retirée à la fin de la panne. Modèle ou point absent : rien.
--
-- API : Decor.Refresh()     un passage : pose ce qui manque sur les boutiques en panne, retire le reste

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local NightQuests = require(Shared:WaitForChild("Config"):WaitForChild("NightQuests"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))

local SCAN = 3 -- s entre deux recherches de ce qui manque (modèle, point ou boutique chargés après : streaming)

type Shown = { ScannedAt: number, Copies: { [string]: Instance } } -- copies par point d'accroche

local Decor = {}

local shops: { [Instance]: Shown } = {}

local function place(source: PVInstance, point: Attachment): Instance
	local copy = source:Clone()
	for _, descendant in copy:GetDescendants() do
		if descendant:IsA("BaseScript") then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = false
		end
	end
	local base = if copy:IsA("Model") then copy.PrimaryPart else copy :: BasePart
	if base then
		base.Anchored = true
	end
	copy:PivotTo(point.WorldCFrame)
	copy.Parent = Workspace
	local animation = Find.path(copy, `Animations.{NightQuests.WorkerAnimation}`)
	local animator = copy:FindFirstChildWhichIsA("Animator", true)
	if animation and animation:IsA("Animation") and animator then
		local ok, track = pcall(function(): AnimationTrack
			return animator:LoadAnimation(animation)
		end)
		if ok then
			track.Looped = true
			track:Play()
		end
	end
	return copy
end

local function scan(plot: Instance, copies: { [string]: Instance })
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	for _, decor in NightQuests.Decor do
		local source = if assets then assets:FindFirstChild(decor.Asset, true) else nil
		if source and source:IsA("PVInstance") then
			for index = 1, decor.Max do
				local name = string.format(decor.Point, index)
				local point = if not copies[name] then Find.path(plot, name) else nil
				if point and point:IsA("Attachment") then
					copies[name] = place(source, point)
				end
			end
		end
	end
end

function Decor.Refresh()
	local broken: { [Instance]: boolean } = {}
	for _, plot in CollectionService:GetTagged("PlayerPlot") do
		if plot:GetAttribute(NightQuests.PlotAttribute) == true then
			broken[plot] = true
			local shown: Shown = shops[plot] or { ScannedAt = -math.huge, Copies = {} } :: Shown
			shops[plot] = shown
			if os.clock() - shown.ScannedAt >= SCAN then
				shown.ScannedAt = os.clock()
				scan(plot, shown.Copies)
			end
		end
	end
	for plot, shown in shops do
		if not broken[plot] then
			shops[plot] = nil
			for _, copy in shown.Copies do
				copy:Destroy()
			end
		end
	end
end

return Decor
