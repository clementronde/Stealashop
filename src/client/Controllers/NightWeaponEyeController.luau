--!strict
-- NightWeaponEyeController (client, L-1043 ; Features.NightBatBat) : l'œil de Bat Bat s'ouvre quand elle frappe. Au marqueur Impact de
-- chaque coup de son porteur, la pièce OeilOuvert de l'arme se montre, puis se cache Seconds s plus tard, d'un coup (Clément, note
-- 2026-12-24_alarme_et_batbat_code.md ; réglages Config/NightQuests.Eye). Un nouveau coup relance la durée ; arme rangée : œil caché.
-- Chez chaque joueur, pour toutes les Bat Bat qu'il voit : rien n'est envoyé. Arme pas en jeu (Config/Tools.ById) : rien n'est branché.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
local NightQuests = require(Config:WaitForChild("NightQuests"))
local Tools = require(Config:WaitForChild("Tools"))

local TOOL_ID_ATTRIBUTE = "ToolId" -- ToolService
local IMPACT_MARKER = "Impact"
local EYE = NightQuests.Eye

local NightWeaponEyeController = {}

local function setEye(tool: Tool, transparency: number)
	local eye = tool:FindFirstChild(EYE.Part)
	if eye and eye:IsA("BasePart") then
		eye.Transparency = transparency
	end
end

local onHit: { [Model]: () -> () } = {} -- personnage avec une Bat Bat en main -> ouvre son œil
local heard: { [AnimationTrack]: boolean } = setmetatable({}, { __mode = "k" }) :: any -- une piste rejoue : un seul branchement

local function listen(character: Model, track: AnimationTrack)
	if heard[track] then
		return
	end
	heard[track] = true
	track:GetMarkerReachedSignal(IMPACT_MARKER):Connect(function()
		local hit = onHit[character]
		if hit then
			hit()
		end
	end)
end

-- Suit les coups de `character` tant qu'il a `tool` en main.
local function follow(character: Model, tool: Tool)
	local hits = 0
	local function hit()
		hits += 1
		local mine = hits
		setEye(tool, 0)
		task.delay(EYE.Seconds, function()
			if hits == mine then
				setEye(tool, 1)
			end
		end)
	end
	onHit[character] = hit
	local played: RBXScriptConnection? = nil
	local away: RBXScriptConnection
	away = tool.AncestryChanged:Connect(function()
		if tool.Parent == character then
			return
		end
		away:Disconnect()
		if played then
			played:Disconnect()
		end
		if onHit[character] == hit then
			onHit[character] = nil
		end
		hits += 1 -- une fermeture encore en attente ne compte plus
		setEye(tool, 1)
	end)
	local humanoid = character:WaitForChild("Humanoid", 10)
	local animator = if humanoid then humanoid:WaitForChild("Animator", 10) else nil
	if onHit[character] == hit and animator and animator:IsA("Animator") then
		played = animator.AnimationPlayed:Connect(function(track: AnimationTrack)
			listen(character, track)
		end)
		for _, track in animator:GetPlayingAnimationTracks() do
			listen(character, track)
		end
	end
end

local function onChild(character: Model, child: Instance)
	if child:IsA("Tool") and child:GetAttribute(TOOL_ID_ATTRIBUTE) == Tools.NightWeapon.Id then
		task.spawn(follow, character, child)
	end
end

local function onCharacter(character: Model)
	character.ChildAdded:Connect(function(child: Instance)
		onChild(character, child)
	end)
	for _, child in character:GetChildren() do
		onChild(character, child)
	end
end

local function onPlayer(player: Player)
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then
		onCharacter(player.Character)
	end
end

function NightWeaponEyeController.Start()
	if Tools.ById[Tools.NightWeapon.Id] == nil then
		return
	end
	Players.PlayerAdded:Connect(onPlayer)
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end
end

return NightWeaponEyeController
