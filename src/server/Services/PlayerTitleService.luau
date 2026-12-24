--!strict
-- PlayerTitleService (L-394, L-741 ; Features.PlayerTitles / PlayerTitlesDev) : qui possède quel titre au-dessus de la
-- tête, et lequel il montre. Règles et noms : Config/Titles.
--
-- Rôle :
--   - à l'arrivée d'un joueur : son rang et son rôle dans le groupe du studio (Config/Admin.GroupId ; 0 = le groupe
--     propriétaire du jeu) sont lus une fois par GroupService:GetGroupsAsync (Titles.GroupReadTries essais, à
--     Titles.GroupRetrySeconds s d'écart ; tous ratés : rang 0, seules les listes de UserId comptent). Titres possédés =
--     Titles.Owned, posés en attribut TitlesOwned (« Owner,Tester », absent = aucun) ;
--   - VIP (L-804, Features.VIPPass) : gamepass VIP (MonetizationService.HasPass) ; MonetizationService appelle Republish
--     à chaque réponse de Roblox pour ce gamepass et Equip(« VIP ») à l'achat s'il ne montre aucun titre ;
--   - OG : plus de règle par la date de création du profil (Cantin, 12/12 : OG seulement par le jour 2 des récompenses,
--     Features.DailyJ2OGTitle, RewardService, champ TitleOG du profil) ; ici OG = TitleOG du profil ou OGUserIds ;
--   - NIGHT SURVIVOR (L-1043, Features.NightQuests) : nuits gagnées du profil (NightsSurvived, NightQuestService) ;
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
--   PlayerTitleService.Republish(player)                    titres remis d'après le profil, sans relire le groupe (OG du
--                                                           jour 2, Features.DailyJ2OGTitle, RewardService)
--   PlayerTitleService.AdminGrant(player, titleId?) -> (ok, raison?)   L-797 (panneau admin, AdminTargetService ; derrière
--                                                           Features.AdminTargetBoosts, vérifié par l'appelant) : titre de
--                                                           Config/Titles donné pour la SESSION (jamais sauvegardé comme
--                                                           possédé) et montré tout de suite ; nil = titres donnés retirés
--                                                           et plus aucun titre montré. Raisons : « Off », « NotReady »,
--                                                           « Unknown ». Sans appel, rien ne change.
--   PlayerTitleService.AdminClearGranted(player) -> (ok, raison?)  L-856 (RESET « Titles » du panneau admin v5) : titres donnés
--                                                           par un admin retirés, titre choisi par le joueur gardé
-- L-856 (Clément 14/12, Features.AdminTitlesTab / …Dev, lu par AdminTitlesService.On) : GIVE TITLE donne le titre POUR TOUJOURS :
-- AdminGrant l'ajoute aussi au champ TitlesGranted du profil (Ids connus, sans titre de la semaine ; Owner jamais : session seulement)
-- et renvoie (true, « Saved ») ;
-- REMOVE TITLE (AdminGrant(nil)) et AdminClearGranted vident ce champ. Titres possédés = en plus TitlesGranted et les titres de
-- la semaine (AdminTitlesService.Owned). Un titre de la semaine (Config/Titles, Weekly) est refusé par AdminGrant (« Unknown »).
-- Coupé : TitlesGranted jamais lu ni écrit, aucun titre de la semaine, exactement comme avant.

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
local granted: { [Player]: { string } } = {} -- L-797 : titres donnés par un admin pour la session (AdminGrant)

-- L-856 : AdminTitlesService cherché au premier besoin (pas de require croisé au chargement ; absent d'un banc : coupé).
local adminTitlesModule: any = nil
local function adminTitles(): any
	if adminTitlesModule == nil then
		local ok, result = pcall(function(): any
			local module = script.Parent:FindFirstChild("AdminTitlesService")
			return if module ~= nil then (require :: any)(module) else nil
		end)
		adminTitlesModule = if ok and type(result) == "table" then result else false
	end
	return if adminTitlesModule then adminTitlesModule else nil
end

local function savedOn(): boolean
	local service = adminTitles()
	if service == nil then
		return false
	end
	local ok, on = pcall(service.On)
	return ok and on == true
end

-- L-856 : titres donnés pour toujours, lisibles (Ids connus de Config/Titles, sans titre de la semaine ni Owner, sans doublon).
-- Owner (Cantin 11/12 : exactement deux comptes) n'est jamais sauvegardé : donné par GIVE TITLE, il reste pour la session.
local function savedTitles(value: any): { string }
	local list: { string } = {}
	if type(value) ~= "table" then
		return list
	end
	for _, id in value do
		local title = if type(id) == "string" then Titles.ById[id] else nil
		if title ~= nil and (title.Weekly ~= true or title.Event == true) and id ~= "Owner" and table.find(list, id) == nil and #list < #Titles.List then
			table.insert(list, id)
		end
	end
	return list
end

-- Titres de fête (Config/Titles, Event ; CountdownService) : ce qu'un retrait des titres par un admin laisse dans TitlesGranted.
local function eventTitles(value: any): { string }?
	local list: { string } = {}
	for _, id in savedTitles(value) do
		if Titles.ById[id].Event == true then
			table.insert(list, id)
		end
	end
	return if #list > 0 then list else nil
end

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

-- L-804 (Features.VIPPass) : gamepass VIP possédé ? MonetizationService cherché au premier besoin (pas de require croisé au
-- chargement ; absent d'un banc : jamais VIP). Le titre n'est dans Config/Titles qu'avec l'offre VIP allumée.
local monetizationModule: any = nil
local function ownsVip(player: Player): boolean
	if monetizationModule == nil then
		local ok, result = pcall(function(): any
			local module = script.Parent:FindFirstChild("MonetizationService")
			return if module ~= nil then (require :: any)(module) else nil
		end)
		monetizationModule = if ok and type(result) == "table" then result else false
	end
	if not monetizationModule then
		return false
	end
	local ok, owns = pcall(monetizationModule.HasPass, player, "VIP")
	return ok and owns == true
end

-- Titres possédés d'après le groupe lu (infos) et OG sauvegardé, puis attributs (rien tant que le groupe n'est pas lu).
local function compute(player: Player): { string }?
	local info = infos[player]
	if info == nil or player.Parent ~= Players then
		return nil
	end
	local data = DataService.Get(player)
	info.OG = data ~= nil and data.TitleOG == true
	info.VIP = Titles.ById.VIP ~= nil and ownsVip(player)
	info.NightsSurvived = if data ~= nil then data.NightsSurvived else nil -- L-1043
	local list = Titles.Owned(info)
	local extra = granted[player] -- L-797 : titres donnés par un admin (session)
	if extra ~= nil then
		for _, id in extra do
			if table.find(list, id) == nil then
				table.insert(list, id)
			end
		end
	end
	if savedOn() then -- L-856 : titres donnés pour toujours, puis titres de la semaine
		local more = savedTitles(data and (data :: any).TitlesGranted)
		local service = adminTitles()
		local okWeekly, weekly = pcall(service.Owned, player)
		if okWeekly and type(weekly) == "table" then
			for _, id in weekly do
				table.insert(more, id)
			end
		end
		for _, id in more do
			if Titles.ById[id] ~= nil and table.find(list, id) == nil then
				table.insert(list, id)
			end
		end
	end
	owned[player] = list
	publish(player)
	return list
end

-- Profil chargé : titres et attributs.
local function onProfileLoaded(player: Player)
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

-- L-797 (voir l'en-tête) : titre donné par un admin pour la session, ou retiré (nil). Sans yield.
function PlayerTitleService.AdminGrant(player: Player, titleId: string?): (boolean, string?)
	if not enabled then
		return false, "Off"
	end
	local data = DataService.Get(player)
	if infos[player] == nil or data == nil then
		return false, "NotReady"
	end
	local saved = savedOn()
	if titleId == nil then
		granted[player] = nil
		if saved then
			(data :: any).TitlesGranted = eventTitles((data :: any).TitlesGranted) -- L-856 : REMOVE TITLE retire aussi les titres donnés pour toujours
		end
		data.Title = ""
		compute(player)
		log(`{player.Name} : titres donnés par un admin retirés, aucun titre montré`)
		return true, nil
	end
	if Titles.ById[titleId] == nil or Titles.ById[titleId].Weekly == true then
		return false, "Unknown"
	end
	local list = granted[player] or {}
	granted[player] = list
	if table.find(list, titleId) == nil then
		table.insert(list, titleId)
	end
	saved = saved and titleId ~= "Owner" -- L-856 : Owner reste pour la session (savedTitles)
	if saved then -- L-856 : GIVE TITLE pour toujours (champ TitlesGranted du profil)
		-- Entrées gardées telles quelles, même inconnues aujourd'hui (VIP offre coupée…) : jamais effacées par un autre don.
		local keep: { string } = {}
		local old = (data :: any).TitlesGranted
		for _, id in (if type(old) == "table" then old else {}) :: { any } do
			if type(id) == "string" and table.find(keep, id) == nil and #keep < 32 then
				table.insert(keep, id)
			end
		end
		if table.find(keep, titleId) == nil then
			table.insert(keep, titleId)
		end
		(data :: any).TitlesGranted = keep
	end
	data.Title = titleId
	compute(player)
	log(`{player.Name} : titre « {titleId} » donné par un admin ({if saved then "pour toujours" else "session"})`)
	return true, if saved then "Saved" else nil
end

-- L-856 (RESET « Titles » du panneau admin v5) : retire les seuls titres donnés par un admin (AdminGrant). Le titre sauvegardé
-- (data.Title) est effacé s'il vient d'un don et que le joueur ne le possède pas par lui-même ; un titre gagné qu'il avait
-- choisi reste. Raisons : « Off », « NotReady ».
function PlayerTitleService.AdminClearGranted(player: Player): (boolean, string?)
	if not enabled then
		return false, "Off"
	end
	local data = DataService.Get(player)
	if infos[player] == nil or data == nil then
		return false, "NotReady"
	end
	local given = table.clone(granted[player] or {})
	granted[player] = nil
	if savedOn() then -- L-856 : les titres donnés pour toujours aussi
		for _, id in savedTitles((data :: any).TitlesGranted) do
			table.insert(given, id)
		end
		(data :: any).TitlesGranted = eventTitles((data :: any).TitlesGranted)
	end
	local list = compute(player) or {}
	local title = data.Title
	if type(title) == "string" and title ~= "" and table.find(given, title) ~= nil and table.find(list, title) == nil then
		data.Title = ""
		publish(player)
	end
	log(`{player.Name} : titres donnés par un admin retirés`)
	return true, nil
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
		granted[player] = nil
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
