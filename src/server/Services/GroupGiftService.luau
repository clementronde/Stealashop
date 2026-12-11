--!strict
-- GroupGiftService (Clément, 11/12, validé par Cantin ; Features.GroupJoinGift / GroupJoinGiftDev) : cadeau unique pour
-- avoir rejoint le groupe Roblox du studio. Roblox ne permet pas de vérifier un « like » : seule l'appartenance au groupe
-- est vérifiée, par le serveur. Valeurs : Config/Rewards.GroupGift.
--
-- Déroulé, pour chaque joueur dont le profil est chargé :
--   - FirstDelay s après le chargement, puis toutes les RecheckSeconds s tant que le cadeau n'est pas donné (champ
--     GroupGift du profil) et que le tuto est fini (Tutorial.Done, même règle que la récompense du jour) : le groupe du
--     studio (Config/Admin.GroupId ; 0 = le groupe propriétaire du jeu, comme AdminService et PlayerTitleService) est lu
--     par GroupService:GetGroupsAsync (ReadTries essais à RetrySeconds s d'écart ; tous ratés : rien de décidé, essai
--     suivant plus tard). GetGroupsAsync plutôt que Player:IsInGroup, dont la réponse reste en cache sur le serveur : un
--     joueur qui rejoint le groupe en jeu reçoit son cadeau sans se reconnecter ;
--   - membre : Rewards.GroupGift.Reward (un colis de sa meilleure zone, ouvert avec la scène des colis offerts) par
--     RewardService.Grant, et GroupGift = true dans la même exécution (sans yield, profil relu après la lecture du
--     groupe) : jamais deux fois, même s'il quitte et rejoint le groupe. Refusé (inventaire plein) : rien de noté, la raison
--     au joueur, nouvel essai à la vérification suivante (membre gardé en mémoire, groupe pas relu). Donné :
--     Messages.Thanks ;
--   - pas membre : Messages.Invite (« Like the game and join the group for a free gift! »), une fois par session.
-- Une seule boucle par session de joueur (une vérification à la fois). Interrupteur coupé au démarrage des services : rien
-- de branché (pris au prochain serveur) ; coupé en jeu : plus aucune lecture ni aucun message.
--
-- Tester dans Studio (barre de commande serveur ; hors de Studio, l'attribut n'est pas écouté) :
--   workspace:SetAttribute("GroupGiftTest", "member <joueur>")     comme s'il était membre (groupe pas lu), vérifié tout de suite
--   workspace:SetAttribute("GroupGiftTest", "nonmember <joueur>")  comme s'il n'était pas membre, vérifié tout de suite
--   workspace:SetAttribute("GroupGiftTest", "reset <joueur>")      GroupGift = false, message de la session oublié, vrai groupe relu

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Admin = require(Shared.Config.Admin)
local Rewards = require(Shared.Config.Rewards)
local LiveFeatures = require(Shared.LiveFeatures)
local Net = require(Shared.Net.Net)

local DataService = require(script.Parent.DataService)
local RewardService = require(script.Parent.RewardService)

local GIFT = Rewards.GroupGift
local SWITCH = "GroupJoinGift"
local IS_STUDIO = RunService:IsStudio()

local GroupGiftService = {}
GroupGiftService.Priority = 230 -- après RewardService (220), dont il appelle Grant (en jeu seulement)

type Session = {
	member: boolean?, -- membre vu (true, plus de relecture du groupe) ; Studio : forcé par « member » / « nonmember »
	invited: boolean?, -- Messages.Invite déjà envoyé dans cette session
	busy: boolean?, -- lecture du groupe en cours (yield)
}

local sessions: { [Player]: Session } = {}
local noGroupWarned = false

local function notify(player: Player, message: string, kind: string)
	local ok, err = pcall(function()
		Net.Server.Notify:Fire(player, message, kind)
	end)
	if not ok then
		warn(`[GroupGiftService] Notify vers {player.Name} : {err}`)
	end
end

-- Groupe du studio : celui de Config/Admin, sinon le groupe propriétaire du jeu ; 0 = aucun.
local function groupId(): number
	if Admin.GroupId ~= 0 then
		return Admin.GroupId
	end
	if game.CreatorType == Enum.CreatorType.Group then
		return game.CreatorId
	end
	return 0
end

-- true / false : membre ou pas du groupe du studio ; nil : illisible, aucun groupe, ou joueur parti. Yield (appel web).
local function readMember(player: Player): boolean?
	local group = groupId()
	if group == 0 then
		if not noGroupWarned then
			noGroupWarned = true
			-- print (pas warn) : dans le vrai jeu (au groupe RoundStone Studio) jamais vu ; hors du vrai jeu (bancs, fichier local), un simple avis
			print("[GroupGiftService] aucun groupe (Config/Admin.GroupId = 0 et jeu pas à un groupe) : cadeau du groupe jamais donné")
		end
		return nil
	end
	local tries = math.max(1, GIFT.ReadTries)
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
					return true
				end
			end
			return false
		end
		warn(`[GroupGiftService] groupe {group} de {player.Name} illisible (essai {attempt}/{tries}) : {groups}`)
		if attempt < tries then
			task.wait(GIFT.RetrySeconds)
			if player.Parent ~= Players then
				return nil
			end
		end
	end
	return nil
end

-- Tuto fini (même règle que la récompense du jour, Rewards.DailyAfterTutorial) ; profil sans tuto : fini.
local function tutorialDone(data: any): boolean
	local tutorial = data.Tutorial
	return Rewards.DailyAfterTutorial ~= true or not (type(tutorial) == "table" and tutorial.Done ~= true)
end

-- Une vérification. true : plus rien à faire dans cette session (cadeau donné, joueur parti, session remplacée).
local function check(player: Player, session: Session): boolean
	local data = DataService.Get(player)
	if data == nil or sessions[player] ~= session or data.GroupGift == true then
		return true
	end
	if session.busy or not LiveFeatures.On(SWITCH) or not tutorialDone(data) then
		return false
	end
	local member = session.member
	if member == nil then
		session.busy = true
		member = readMember(player)
		session.busy = false
		if sessions[player] ~= session then
			return true
		end
	end
	if member == nil then
		return false
	end
	if member == false then
		if not session.invited then
			session.invited = true
			notify(player, GIFT.Messages.Invite, "Info")
		end
		return false
	end
	session.member = true
	-- Relu après le yield : profil libéré, ou cadeau déjà noté entre-temps.
	local fresh = DataService.Get(player)
	if fresh == nil or fresh.GroupGift == true then
		return true
	end
	local given = RewardService.Grant(player, GIFT.Reward, "Group", "GroupJoin", function()
		fresh.GroupGift = true
	end)
	if given then
		notify(player, GIFT.Messages.Thanks, "Success")
	end
	return given
end

local function watch(player: Player, session: Session, delay: number)
	task.wait(delay)
	while sessions[player] == session do
		local ok, done = pcall(check, player, session)
		if not ok then
			warn(`[GroupGiftService] {player.Name} : {done}`)
		elseif done then
			return
		end
		task.wait(GIFT.RecheckSeconds)
	end
end

local function start(player: Player, delay: number): Session
	local session: Session = {}
	sessions[player] = session
	task.spawn(watch, player, session, delay)
	return session
end

local function onTestAttribute()
	local value = Workspace:GetAttribute(GIFT.TestAttribute)
	if value == nil then
		return
	end
	Workspace:SetAttribute(GIFT.TestAttribute, nil)
	local command, who = string.match(tostring(value), "^(%S+)%s+(%S+)$")
	local player: Player? = nil
	for _, candidate in Players:GetPlayers() do
		if candidate.Name == who then
			player = candidate
		end
	end
	local data = if player then DataService.Get(player) else nil
	if player == nil or data == nil then
		warn(`[GroupGiftService] test : « {tostring(value)} » : attendu « member <joueur> », « nonmember <joueur> » ou « reset <joueur> » avec un joueur présent`)
		return
	end
	if command == "reset" then
		data.GroupGift = false
		start(player, 0)
		print(`[GroupGiftService] test : cadeau du groupe de {player.Name} remis à zéro`)
	elseif command == "member" or command == "nonmember" then
		local session = sessions[player] or start(player, GIFT.RecheckSeconds)
		session.member = command == "member"
		print(`[GroupGiftService] test : {player.Name} {if command == "member" then "membre" else "pas membre"}, vérifié tout de suite`)
		task.spawn(check, player, session)
	end
end

function GroupGiftService.Init()
	if not LiveFeatures.On(SWITCH) then
		return
	end
	DataService.OnProfileLoaded(function(player: Player)
		start(player, GIFT.FirstDelay)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		sessions[player] = nil
	end)
	if IS_STUDIO then
		Workspace:GetAttributeChangedSignal(GIFT.TestAttribute):Connect(onTestAttribute)
	end
end

return GroupGiftService
