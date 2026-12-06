--!strict
-- Npc/NearSound (serveur, Cantin 06/12, audit L-566) : module d'aide de GuardService, WitnessService et BotService
-- (sous-dossier : le Loader ne le démarre pas). Un son ponctuel d'un PNJ, nommé dans Assets/Sounds (Shared/Anim/
-- MarkerSounds) et joué sur une pièce : Catch_Impact des vigiles, appel, flash et arrivée de la police du témoin, souffle
-- de la batte du bot.
-- Interrupteur Features.ClientMarkerSounds (PROD) / ClientMarkerSoundsDev (DEV et TEST), lu à chaque son
-- (Config/LiveFeatures.Hot : rallumable sans republier) :
--   allumé : le serveur ne crée plus le son ; il envoie le remote MarkerSound (nom, position de la pièce, pièce) aux
--     seuls joueurs dont le HumanoidRootPart est à moins de Config/AnimFeel.MarkerSoundRadius studs de la pièce, et
--     MarkerSoundController joue chez chacun la même copie sur la même pièce ;
--   coupé, son absent d'Assets/Sounds, source qui n'est pas une pièce, ou remote introuvable : MarkerSounds.play sur
--     le serveur, exactement comme avant.
--
-- API :
--   NearSound.play(name, at) -> number   nombre de joueurs à qui le son est envoyé (-1 : joué par le serveur)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = (ReplicatedStorage :: any).Shared
local Features = require(Shared.Config.Features) :: any
local MarkerSounds = require(Shared.Anim.MarkerSounds) :: any

local SWITCH = "ClientMarkerSounds"
local DEFAULT_RADIUS = 100 -- Config/AnimFeel.MarkerSoundRadius absent (V0 de Cantin, 06/12)

-- Config/ProductIds chargé s'il est là ; sans lui, IsDev faux (PROD). Comme Guard/Switch.
local isDev = (function(): boolean
	local module = Shared.Config:FindFirstChild("ProductIds")
	if module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return (result :: any).IsDev == true
		end
	end
	return false
end)()

local radius = (function(): number
	local module = Shared.Config:FindFirstChild("AnimFeel")
	if module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" and type((result :: any).MarkerSoundRadius) == "number" then
			return (result :: any).MarkerSoundRadius
		end
	end
	return DEFAULT_RADIUS
end)()

local NearSound = {}

local function on(): boolean
	return Features[SWITCH] == true or (isDev and Features[SWITCH .. "Dev"] == true)
end

-- Le remote MarkerSound, ou nil (Net ou remote absent : le serveur joue le son, comme avant).
local function remote(): any
	local ok, result = pcall(function(): any
		return (require(Shared.Net.Net) :: any).Server.MarkerSound
	end)
	return if ok then result else nil
end

function NearSound.play(name: string, at: Instance?): number
	local source = if at ~= nil and at:IsA("BasePart") then at :: BasePart else nil
	local event: any = if source ~= nil and on() and MarkerSounds.find(name) ~= nil then remote() else nil
	if source == nil or event == nil then
		MarkerSounds.play(name, at)
		return -1
	end
	local position = source.Position
	local sent = 0
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
		if root ~= nil and root:IsA("BasePart") and (root.Position - position).Magnitude <= radius then
			(event :: any):Fire(player, name, position, source)
			sent += 1
		end
	end
	return sent
end

return NearSound
