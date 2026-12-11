--!strict
-- PlayerTitleService (L-394, L-741 ; Features.PlayerTitles / PlayerTitlesDev) : qui possède quel titre au-dessus de la
-- tête, et lequel il montre. Règles et noms : Config/Titles.
--
-- Rôle :
--   - à l'arrivée d'un joueur : son rang et son rôle dans le groupe du studio (Config/Admin.GroupId ; 0 = le groupe
--     propriétaire du jeu) sont lus une fois par GroupService:GetGroupsAsync (Titles.GroupReadTries essais, à
--     Titles.GroupRetrySeconds s d'écart ; tous ratés : rang 0, seules les listes de UserId comptent). Titres possédés =
--     Titles.Owned, posés en attribut TitlesOwned (« Owner,Tester », absent = aucun) ;
--   - OG (Cantin, 11/12) : les clés OG_EndUnix et OG_StartUnix de ConfigService sont relues toutes les
--     Titles.OGRefreshSeconds s (sans republier ; illisibles : les valeurs d'avant, 0 au départ = personne). Un profil
--     créé dans la fenêtre (DataService.CreatedAt, Titles.EarnsOG) gagne OG : TitleOG = true dans le profil, pour
--     toujours (jamais remis à false, même clé retirée ou fenêtre finie). Vérifié au chargement du profil et à chaque
--     relecture des clés ;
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
--   PlayerTitleService.RefreshOG()                          relit les clés OG, donne OG aux profils de la fenêtre (yield)
--   PlayerTitleService.Republish(player)                    titres remis d'après le profil, sans relire le groupe (OG du
--                                                           jour 2, Features.DailyJ2OGTitle, RewardService)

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
local infos: { [Player]: Titles.Info } = {} -- ce que le serveur a lu du groupe, par joueur
-- Fenêtre OG en vigueur (secondes unix) : clés OGStartKey et OGEndKey ; 0 = absente (fin 0 : personne ne gagne OG).
local ogStart, ogEnd = 0, 0
local ogWarned = false

local function log(message: string)
	if IS_STUDIO then
		print(`[PlayerTitleService] {message}`)
	end
end

-- Relit les clés OG (yield). ConfigService illisible : les valeurs d'avant restent (0 au démarrage).
local function readOGWindow()
	local ok, snapshot = pcall(function(): any
		return game:GetService("ConfigService"):GetConfigAsync()
	end)
	if not ok or snapshot == nil then
		if not ogWarned then
			ogWarned = true
			warn(`[PlayerTitleService] ConfigService illisible ({tostring(snapshot)}) : fenêtre OG inchangée`)
		end
		return
	end
	local function value(key: string): number
		local okValue, raw = pcall(function(): any
			return snapshot:GetValue(key)
		end)
		return if okValue and type(raw) == "number" and raw == raw then raw else 0
	end
	ogStart = value(Titles.OGStartKey)
	ogEnd = value(Titles.OGEndKey)
end

-- Profil chargé créé dans la fenêtre OG : TitleOG = true, une fois pour toutes. true si OG vient d'être gagné.
local function awardOG(player: Player): boolean
	local data = DataService.Get(player)
	if data == nil or data.TitleOG == true then
		return false
	end
	if not Titles.EarnsOG(DataService.CreatedAt(player), ogStart, ogEnd) then
		return false
	end
	data.TitleOG = true
	log(`{player.Name} ({player.UserId}) : OG gagné (profil créé le {DataService.CreatedAt(player)}, fenêtre {ogStart} à {ogEnd})`)
	return true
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

-- Titres possédés d'après le groupe lu (infos) et OG sauvegardé, puis attributs (rien tant que le groupe n'est pas lu).
local function compute(player: Player): { string }?
	local info = infos[player]
	if info == nil or player.Parent ~= Players then
		return nil
	end
	local data = DataService.Get(player)
	info.OG = data ~= nil and data.TitleOG == true
	local list = Titles.Owned(info)
	owned[player] = list
	publish(player)
	return list
end

-- Profil chargé : OG gagné s'il est dans la fenêtre, puis titres et attributs.
local function onProfileLoaded(player: Player)
	awardOG(player)
	compute(player)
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
	infos[player] = info
	local list = compute(player)
	if list ~= nil then
		log(`{player.Name} ({player.UserId}) : rang {info.Rank}, rôle « {info.Role} », titres : {if #list > 0 then table.concat(list, ", ") else "aucun"}`)
	end
end

-- 11/12 (Features.DailyJ2OGTitle, RewardService) : titres possédés et attributs remis d'après le profil (TitleOG vient
-- d'être noté), sans relire le groupe ni yield. Coupé, ou groupe pas encore lu : rien (Refresh le fera).
function PlayerTitleService.Republish(player: Player)
	if enabled then
		compute(player)
	end
end

function PlayerTitleService.RefreshOG()
	if not enabled then
		return
	end
	readOGWindow()
	for _, player in Players:GetPlayers() do
		if awardOG(player) then
			compute(player)
		end
	end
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
	DataService.OnProfileLoaded(onProfileLoaded)
	Players.PlayerAdded:Connect(function(player: Player)
		PlayerTitleService.Refresh(player)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		owned[player] = nil
		infos[player] = nil
	end)
end

function PlayerTitleService.Start()
	if not enabled then
		return
	end
	task.spawn(function()
		while true do
			local ok, err = pcall(PlayerTitleService.RefreshOG :: any) -- :: any : sinon l'ancien solveur croit que pcall ne renvoie qu'une valeur
			if not ok and not ogWarned then
				ogWarned = true
				warn(`[PlayerTitleService] fenêtre OG : {err}`)
			end
			task.wait(Titles.OGRefreshSeconds)
		end
	end)
	for _, player in Players:GetPlayers() do
		if owned[player] == nil then
			task.spawn(PlayerTitleService.Refresh, player)
		end
	end
end

return PlayerTitleService
