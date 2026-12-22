--!strict
-- ArrivalService (L-1004, Clément et Cantin 22/12 ; Features.LoadingBreak / LoadingBreakDev) : l'arrivée dans le jeu, côté
-- serveur : ce joueur a-t-il déjà vu son avatar casser l'écran de chargement (src/first/LoadingBreak) ?
--   - profil chargé : attribut LoadingBreakSeen du Player (true : déjà vue), posé avant ProfileLoaded (les écouteurs
--     de DataService passent avant), donc connu du client avant la fin de son chargement ;
--   - casse à voir : attribut LoadingBreakAvatar à true quand l'avatar est complet (CharacterAppearanceLoaded ne se déclenche que
--     sur le serveur) : la casse montre l'avatar du joueur tel quel, jamais à moitié habillé ;
--   - remote LoadingBreakSeen : champ LoadingBreakSeen du profil à true, une seule fois.
-- Le client peut mentir sans conséquence : le champ ne sert qu'à choisir SA propre arrivée (la revoir, ou ne pas la voir) ;
-- ni argent, ni stat, ni autre joueur n'en dépend. Interrupteur coupé : aucun attribut, aucune écriture.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local LiveFeatures = require(Shared.LiveFeatures)
local Net = require(Shared.Net.Net)

local DataService = require(script.Parent.DataService)

local FEATURE = "LoadingBreak"
local SEEN_ATTRIBUTE = "LoadingBreakSeen" -- même nom que LoadingConfig.Break.SeenAttribute

local AVATAR_ATTRIBUTE = "LoadingBreakAvatar" -- même nom que LoadingConfig.Break.AvatarAttribute

local ArrivalService = {}

local function watchAvatar(player: Player)
	local function ready()
		player:SetAttribute(AVATAR_ATTRIBUTE, true)
	end
	if player:HasAppearanceLoaded() then
		ready()
	else
		player.CharacterAppearanceLoaded:Once(ready)
	end
end

local function onProfileLoaded(player: Player)
	local data = DataService.Get(player)
	if data == nil or not LiveFeatures.On(FEATURE) then
		return
	end
	local seen = data.LoadingBreakSeen == true
	player:SetAttribute(SEEN_ATTRIBUTE, seen)
	if not seen then
		watchAvatar(player)
	end
end

local function onSeen(player: Player)
	local data = DataService.Get(player)
	if data == nil or data.LoadingBreakSeen == true or not LiveFeatures.On(FEATURE) then
		return
	end
	data.LoadingBreakSeen = true
	player:SetAttribute(SEEN_ATTRIBUTE, true)
end

function ArrivalService.Init()
	Net.Server.LoadingBreakSeen:Connect(onSeen)
	DataService.OnProfileLoaded(onProfileLoaded)
end

return ArrivalService
