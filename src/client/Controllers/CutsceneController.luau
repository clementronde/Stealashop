--!strict
-- CutsceneController (client ; L-982, Clément 24/12 ; Features.HomeRunScene / …Dev et PoliceScene / …Dev) : joue la scène que le
-- serveur envoie à ce joueur (remote Cutscene, CutsceneService) : « home run » vu par le frappeur ou par la personne frappée,
-- arrestation par la police. Le film est dans Cutscene/Scene. Le serveur a déjà tout décidé : ici rien ne change au jeu. Une scène
-- pas jouée, arrêtée ou finie est dite au serveur (remote CutsceneDone), qui reprend la suite d'aujourd'hui.
-- Interrupteurs coupés : aucun message n'arrive et rien n'est chargé.
--
-- API (client ; banc) : CutsceneController.GetState() -> { Played, Last }     Last : dernière fin

local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local Net = require(Shared:WaitForChild("Net"):WaitForChild("Net"))
local Stage = require(Shared:WaitForChild("Cutscene"):WaitForChild("Stage"))
local Scene = require(script.Parent:WaitForChild("Cutscene"):WaitForChild("Scene"))

local SWITCHES: { [string]: string } = { HomeRun = "HomeRunScene", Police = "PoliceScene" }

local CutsceneController = {}

local played = 0
local last: string? = nil

local function onCutscene(id: number, scene: string, startAt: number, otherId: number, at: Vector3, yaw: number, homeAt: Vector3, homeYaw: number, itemId: string?)
	local function done(reason: string)
		last = reason
		if RunService:IsStudio() then
			print(`[Cutscene] {scene} : {reason}`)
		end
		Net.Client.CutsceneDone:Fire(id, reason)
	end
	local ok, err = pcall(Scene.Play :: any, {
		Id = id,
		Scene = scene,
		StartAt = startAt,
		Other = if otherId ~= 0 then Players:GetPlayerByUserId(otherId) else nil,
		Place = CFrame.new(at) * CFrame.Angles(0, math.rad(yaw), 0),
		Home = CFrame.new(homeAt) * CFrame.Angles(0, math.rad(homeYaw), 0),
		ItemId = itemId,
	}, done)
	if not ok then
		warn(`[Cutscene] {err}`)
		done("Error")
	else
		played += 1
	end
end

function CutsceneController.GetState(): { Played: number, Last: string? }
	return { Played = played, Last = last }
end

function CutsceneController.Init()
	Net.Client.Cutscene:Connect(onCutscene)
	Net.Client.CutsceneStop:Connect(Scene.Stop)
end

-- Animations et images en mémoire avant la première scène : une copie sans son animation resterait figée.
function CutsceneController.Start()
	local assets: { Instance } = {}
	for kind, switch in SWITCHES do
		local needed = if LiveFeatures.On(switch) then Stage.Assets(kind) else nil
		if needed then
			table.move(needed, 1, #needed, #assets + 1, assets)
		end
	end
	if #assets > 0 then
		ContentProvider:PreloadAsync(assets)
	end
end

return CutsceneController
