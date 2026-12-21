--!strict
-- StealStreakService (Cantin 21/12, Features.StealStreak / StealStreakDev ; valeurs : Config/StealStreak) : série de vols
-- réussis d'affilée de chaque joueur, sans être frappé ni attrapé. Serveur seulement, aucun remote : le client lit deux
-- attributs du Player (StealStreak, StealStreakTier), absents à 0. Aucun gain, rien dans le profil : la série vit le temps
-- de la session (V0).
--
--   +1 : objet de magasin PNJ, de camion ou de fourgon rapporté (UnboxService.OnItemStowed) ; objet volé à un vrai joueur et
--        déposé chez soi (PvPService.OnTheftEnded « Stolen » ; un vol au bot n'y passe pas, comme pour les classements).
--   0  : coup de batte reçu (BatService.OnHit, et OnBotHit du bot), quel que soit l'usage ; capture par un vigile, un policier
--        ou un conducteur (GuardService.OnCatch) ; agent de sécurité ou piège d'une boutique (CarryService.OnCarryEnded) ; mort.
-- Un vol raté sans coup ni capture (nuit, inventaire plein) ne change rien. Coupé : aucun écouteur, aucun attribut.
--
-- API (serveur) :
--   StealStreakService.Get(player) -> number   vols d'affilée

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config.StealStreak)
local LiveFeatures = require(Shared.LiveFeatures)

local BatService = require(script.Parent.BatService)
local CarryService = require(script.Parent.CarryService)
local GuardService = require(script.Parent.GuardService)
local PvPService = require(script.Parent.PvPService)
local UnboxService = require(script.Parent.UnboxService)

local HUMANOID_WAIT = 10 -- attente max (s) du Humanoid d'un perso qui apparaît

local StealStreakService = {}
StealStreakService.Priority = 245 -- V0 : après les services écoutés

local streaks: { [Player]: number } = {}

local function set(player: Player, value: number)
	if player.Parent ~= Players or (streaks[player] or 0) == value then
		return
	end
	if value > 0 then
		streaks[player] = value
	else
		streaks[player] = nil
	end
	local tier = 0
	for index, needed in Config.Tiers do
		if value >= needed then
			tier = index
		end
	end
	player:SetAttribute(Config.Attribute, if value > 0 then value else nil)
	player:SetAttribute(Config.TierAttribute, if tier > 0 then tier else nil)
end

local function add(player: Player)
	set(player, (streaks[player] or 0) + 1)
end

local function reset(player: Player)
	set(player, 0)
end

local function onItemStowed(player: Player, _itemUid: string, _itemId: string, storeId: string?)
	for _, prefix in Config.NotThefts do
		if storeId ~= nil and string.sub(storeId, 1, #prefix) == prefix then
			return
		end
	end
	add(player)
end

local function watchPlayer(player: Player)
	local function watchCharacter(character: Model)
		local humanoid = character:WaitForChild("Humanoid", HUMANOID_WAIT)
		if humanoid ~= nil and humanoid:IsA("Humanoid") then
			humanoid.Died:Connect(function()
				reset(player)
			end)
		end
	end
	player.CharacterAdded:Connect(watchCharacter)
	if player.Character then
		task.spawn(watchCharacter, player.Character)
	end
end

function StealStreakService.Get(player: Player): number
	return streaks[player] or 0
end

function StealStreakService.Init()
	if not LiveFeatures.On("StealStreak") then
		return
	end
	UnboxService.OnItemStowed(onItemStowed :: any)
	PvPService.OnTheftEnded(function(thief: Player, _victim: Player, _itemId: string, result: PvPService.TheftResult)
		if result == "Stolen" then
			add(thief)
		end
	end)
	BatService.OnHit(function(_hitter: Player, target: Player)
		reset(target)
	end)
	BatService.OnBotHit(function(_plot: Model, target: Player)
		reset(target)
	end)
	GuardService.OnCatch(function(player: Player)
		reset(player)
	end)
	CarryService.OnCarryEnded(function(player: Player, _payload: any, _result: string, reason: string)
		if Config.CaughtReasons[reason] then
			reset(player)
		end
	end)
	Players.PlayerAdded:Connect(watchPlayer)
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		streaks[player] = nil
	end)
end

return StealStreakService
