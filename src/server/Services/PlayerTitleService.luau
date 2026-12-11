--!strict
-- PlayerTitleService (L-394, L-741 ; Features.PlayerTitles / PlayerTitlesDev) : qui possède quel titre au-dessus de la
-- tête, et lequel il montre. Règles et noms : Config/Titles.
--
-- Rôle :
--   - à l'arrivée d'un joueur : son rang et son rôle dans le groupe du studio (Config/Admin.GroupId ; 0 = le groupe
--     propriétaire du jeu) sont lus une fois par GroupService:GetGroupsAsync (Titles.GroupReadTries essais, à
--     Titles.GroupRetrySeconds s d'écart ; tous ratés : rang 0, seules les listes de UserId comptent). Titres possédés =
--     Titles.Owned, posés en attribut TitlesOwned (« Owner,Tester », absent = aucun) ;
--   - le titre sauvegardé (champ Title du profil, Titles.Sanitize) est montré à tous par l'attribut PlayerTitle, s'il
--     est possédé ; sinon rien n'est montré, mais le choix reste sauvegardé (un groupe illisible ce jour-là ne l'efface
--     pas) ;
--   - EquipTitle(titleId) : Net a contrôlé la forme (texte de 0 à 32 caractères) et le débit. Le service refuse tout
--     titre inconnu ou pas possédé (Titles.CanEquip ; une ligne en Studio) ; "" = aucun titre. Accepté : profil Title
--     remplacé, attribut PlayerTitle remis.
-- Interrupteur coupé (lu à l'Init : pris au prochain serveur) : aucun attribut, EquipTitle ignoré, Title jamais lu.
-- Rien de sensible : un titre ne donne ni argent, ni stats, ni droits.
--
-- API (côté serveur) :
--   PlayerTitleService.Owned(player) -> { string }?          titres possédés (nil : pas encore lus)
--   PlayerTitleService.Equip(player, titleId) -> boolean     le traitement d'EquipTitle (bancs, panneau admin plus tard)
--   PlayerTitleService.Refresh(player)                      relit le groupe et republie (yield)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage.Shared
local Admin = require(Shared.Config.Admin)
local Titles = require(Shared.Config.Titles)
local Net = require(Shared.Net.Net)
local LiveFeatures = require(Shared.LiveFeatures)

local DataService = require(script.Parent.DataService)

local IS_STUDIO = RunService:IsStudio()

local PlayerTitleService = {}

local enabled = false
local owned: { [Player]: { string } } = {}

local function log(message: string)
	if IS_STUDIO then
		print(`[PlayerTitleService] {message}`)
	end
end

-- Groupe du studio : celui de Config/Admin, sinon le groupe propriétaire du jeu (même règle qu'AdminService) ; 0 = aucun.
local function groupId(): number
	if Admin.GroupId ~= 0 then
		return Admin.GroupId
	end
	if game.CreatorType == Enum.CreatorType.Group then
		return game.CreatorId
	end
	return 0
end

-- Ce que le serveur sait de `player` (yield : appel web). nil : le joueur est parti pendant la lecture.
local function readInfo(player: Player): Titles.Info?
	local info: Titles.Info = { UserId = player.UserId, Rank = 0, Role = "", Studio = IS_STUDIO }
	if IS_STUDIO and Titles.StudioGrantAll then
		return info
	end
	local group = groupId()
	if group == 0 then
		return info
	end
	local tries = math.max(1, Titles.GroupReadTries)
	for attempt = 1, tries do
		local ok, groups: any = pcall(function(): any
			return game:GetService("GroupService"):GetGroupsAsync(player.UserId)
		end)
		if player.Parent ~= Players then
			return nil
		end
		if ok and type(groups) == "table" then
			for _, entry in groups do
				if type(entry) == "table" and entry.Id == group then
					info.Rank = if type(entry.Rank) == "number" then entry.Rank else 0
					info.Role = if type(entry.Role) == "string" then entry.Role else ""
					break
				end
			end
			return info
		end
		warn(`[PlayerTitleService] groupe {group} de {player.Name} illisible (essai {attempt}/{tries}) : {groups}`)
		if attempt < tries then
			task.wait(Titles.GroupRetrySeconds)
			if player.Parent ~= Players then
				return nil
			end
		end
	end
	return info -- groupe illisible : seules les listes de UserId comptent
end

-- Attributs du joueur d'après ses titres possédés et son choix sauvegardé (rien tant que les titres ne sont pas lus).
local function publish(player: Player)
	local list = owned[player]
	if list == nil or player.Parent ~= Players then
		return
	end
	player:SetAttribute(Titles.OwnedAttribute, Titles.Pack(list))
	local data = DataService.Get(player)
	local chosen = if data then Titles.Sanitize(data.Title) else ""
	local shown: string? = if chosen ~= "" and table.find(list, chosen) ~= nil then chosen else nil
	player:SetAttribute(Titles.EquippedAttribute, shown)
end

function PlayerTitleService.Owned(player: Player): { string }?
	local list = owned[player]
	return if list then table.clone(list) else nil
end

function PlayerTitleService.Refresh(player: Player)
	if not enabled then
		return
	end
	local info = readInfo(player)
	if info == nil then
		return
	end
	local list = Titles.Owned(info)
	owned[player] = list
	log(`{player.Name} ({player.UserId}) : rang {info.Rank}, rôle « {info.Role} », titres : {if #list > 0 then table.concat(list, ", ") else "aucun"}`)
	publish(player)
end

function PlayerTitleService.Equip(player: Player, titleId: string): boolean
	if not enabled then
		return false
	end
	local list = owned[player]
	local data = DataService.Get(player)
	if list == nil or data == nil then
		log(`{player.Name} : titre « {titleId} » demandé avant le chargement, ignoré`)
		return false
	end
	if not Titles.CanEquip(list, titleId) then
		log(`{player.Name} : titre « {titleId} » refusé (inconnu ou pas possédé)`)
		return false
	end
	data.Title = titleId
	publish(player)
	return true
end

function PlayerTitleService.Init()
	enabled = LiveFeatures.On("PlayerTitles")
	if not enabled then
		return
	end
	Net.Server.EquipTitle:Connect(function(player: Player, titleId: string)
		PlayerTitleService.Equip(player, titleId)
	end)
	DataService.OnProfileLoaded(publish)
	Players.PlayerAdded:Connect(function(player: Player)
		PlayerTitleService.Refresh(player)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		owned[player] = nil
	end)
end

function PlayerTitleService.Start()
	if not enabled then
		return
	end
	for _, player in Players:GetPlayers() do
		if owned[player] == nil then
			task.spawn(PlayerTitleService.Refresh, player)
		end
	end
end

return PlayerTitleService
