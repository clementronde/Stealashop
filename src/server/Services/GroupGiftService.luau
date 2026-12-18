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
--
-- Cantin (12/12, Features.GroupGiftClaim / GroupGiftClaimDev, lu ici au démarrage avec GroupJoinGift : pris au prochain
-- serveur) : Free Gift par CLAIM. Allumé, tout le don automatique ci-dessus est coupé (rien n'est plus donné sans CLAIM) :
--   - remote ClaimGroupGift (ClaimButton de UI_Rewards.GiftPage, RewardsController) : profil chargé, GroupJoinGift encore
--     allumé, cadeau pas déjà pris (GroupGift ; l'ancien don automatique déjà reçu compte comme pris : V0), tuto fini ; le
--     groupe est relu TOUT DE SUITE (readMember, même lecture que le don automatique ; une réclamation à la fois par
--     joueur) ; membre : GroupGift = true et ×Claim.Factor de chance pendant Claim.Seconds s de jeu, dans la même exécution
--     (sans yield, profil relu après la lecture) ; sinon un message (Claim.Messages) et rien de noté ;
--   - la chance : attributs du Player OpenLuck.GiftAttribute (facteur) et GiftEndsAtAttribute (heure serveur de fin), lus
--     par Shared/OpenLuck (part Gift, multiplie tout) ; le reste en secondes gardé dans le profil (GroupGiftLuckLeft),
--     réécrit chaque seconde et à la libération du profil, repris au chargement : décompte en ligne seulement (V0) ;
--   - pour la page : attributs Claim.ClaimedAttribute (cadeau pris) et Claim.MemberAttribute (dernière lecture du groupe :
--     FirstDelay s après le chargement puis toutes les RecheckSeconds s tant qu'il n'est ni pris ni membre). Pas de
--     message d'invitation automatique.
-- Tests Studio, même attribut : « member <joueur> » / « nonmember <joueur> » : réponse forcée pour la session (groupe pas
-- lu), CLAIM à toucher ensuite ; « reset <joueur> » : GroupGift = false, chance du cadeau retirée (GroupGiftLuckLeft = 0).
-- L-860 (Features.GroupGiftItem / GroupGiftItemDev, lu par Config/Rewards au chargement : GroupGiftItemOn) : le CLAIM d'un
-- membre donne l'objet fixe Rewards.GroupGiftItem par RewardService.Grant (Kind « Item », comme L-788) au lieu de la chance ;
-- GroupGift = true dans la même exécution que le don ; inventaire plein : rien de noté (Messages.ItemsFull), CLAIM encore
-- possible. Une chance déjà prise avant continue de décompter. Coupé : ×Claim.Factor de chance, comme avant.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Admin = require(Shared.Config.Admin)
local Rewards = require(Shared.Config.Rewards)
local LiveFeatures = require(Shared.LiveFeatures)
local Net = require(Shared.Net.Net)
local OpenLuck = require(Shared.OpenLuck) -- 12/12 : noms des attributs de la chance du cadeau

local DataService = require(script.Parent.DataService)
local RewardService = require(script.Parent.RewardService)

local GIFT = Rewards.GroupGift
local SWITCH = "GroupJoinGift"
local CLAIM_SWITCH = "GroupGiftClaim" -- 12/12
-- Audit 13/12 (Features.GroupGiftClaimCache / GroupGiftClaimCacheDev) : un CLAIM refusé (pas membre) garde sa réponse
-- DENIED_KEEP s ; les clics suivants reçoivent le même message sans relire le groupe. Coupé : une lecture par clic.
local CACHE_SWITCH = "GroupGiftClaimCache"
local DENIED_KEEP = 10
local CLAIM = GIFT.Claim
local IS_STUDIO = RunService:IsStudio()

local GroupGiftService = {}
GroupGiftService.Priority = 230 -- après RewardService (220), dont il appelle Grant (en jeu seulement)

type Session = {
	member: boolean?, -- membre vu (true, plus de relecture du groupe) ; Studio : forcé par « member » / « nonmember »
	invited: boolean?, -- Messages.Invite déjà envoyé dans cette session
	busy: boolean?, -- lecture du groupe en cours (yield)
	claiming: boolean?, -- 12/12 : réclamation en cours (lecture du groupe)
	forced: boolean?, -- 12/12, Studio : réponse « member » / « nonmember » imposée pour la session
	deniedAt: number?, -- audit 13/12 : os.clock() du dernier CLAIM refusé (pas membre) ; nil sinon
}

local sessions: { [Player]: Session } = {}
local noGroupWarned = false
local claimMode = false -- 12/12 : GroupGiftClaim allumé au démarrage (avec GroupJoinGift)
local lucks: { [Player]: number } = {} -- 12/12 : heure serveur de fin de la chance du cadeau en cours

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

------------------------------------------------------------------------------
-- 12/12 (Features.GroupGiftClaim) : Free Gift par CLAIM, ×2 de chance personnelle
------------------------------------------------------------------------------

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function setAttribute(player: Player, name: string, value: any)
	if player.Parent == Players and player:GetAttribute(name) ~= value then
		player:SetAttribute(name, value)
	end
end

-- Attributs de la chance du cadeau (nil : aucune).
local function publishLuck(player: Player, endsAt: number?)
	setAttribute(player, OpenLuck.GiftAttribute, if endsAt then CLAIM.Factor else nil)
	setAttribute(player, OpenLuck.GiftEndsAtAttribute, endsAt)
end

-- Secondes restantes lisibles d'un profil (absent, NaN, négatif : 0 ; jamais plus que Claim.Seconds).
local function luckLeftOf(data: any): number
	local left = data.GroupGiftLuckLeft
	if type(left) ~= "number" or left ~= left or left <= 0 then
		return 0
	end
	return math.min(left, CLAIM.Seconds)
end

local function startLuck(player: Player, seconds: number)
	local endsAt = now() + seconds
	lucks[player] = endsAt
	publishLuck(player, endsAt)
end

-- Reste de la chance de `player` écrit dans son profil ; finie : attributs retirés. Sans yield.
local function syncLuck(player: Player)
	local endsAt = lucks[player]
	if endsAt == nil then
		return
	end
	local left = math.max(0, endsAt - now())
	local data = DataService.Get(player)
	if data then
		(data :: any).GroupGiftLuckLeft = left
	end
	if left <= 0 then
		lucks[player] = nil
		publishLuck(player, nil)
	end
end

-- État de la page (cadeau pris) ; la chance se publie à part.
local function publishClaimed(player: Player, data: any)
	setAttribute(player, CLAIM.ClaimedAttribute, data.GroupGift == true)
end

-- Membre (true / false), réponse forcée en Studio comprise ; nil : illisible ou joueur parti. Yield.
local function memberNow(player: Player, session: Session): boolean?
	if session.forced ~= nil then
		return session.forced
	end
	return readMember(player)
end

-- Lecture du groupe pour la page (GiftPage : CLAIM grisé ou pas) : FirstDelay s après le chargement, puis toutes les
-- RecheckSeconds s tant que le cadeau n'est pas pris et que le joueur n'est pas vu membre. Ne donne rien.
local function watchMember(player: Player, session: Session)
	task.wait(GIFT.FirstDelay)
	while sessions[player] == session do
		local data = DataService.Get(player)
		if data == nil or data.GroupGift == true or player:GetAttribute(CLAIM.MemberAttribute) == true then
			return
		end
		if not session.busy and not session.claiming and LiveFeatures.On(SWITCH) then
			session.busy = true
			local ok, member = pcall(memberNow :: any, player, session)
			session.busy = false
			if sessions[player] ~= session then
				return
			end
			if not ok then
				warn(`[GroupGiftService] {player.Name} : {member}`)
			elseif member ~= nil then
				setAttribute(player, CLAIM.MemberAttribute, member)
			end
		end
		task.wait(GIFT.RecheckSeconds)
	end
end

local function onClaimLoaded(player: Player)
	local data = DataService.Get(player)
	if data == nil then
		return
	end
	publishClaimed(player, data)
	local left = luckLeftOf(data)
	-- Validation finale de Cantin (18/12 nuit : « supprime l'ancien effet résiduel du cadeau de groupe ») : le cadeau ne donne
	-- plus qu'un objet (Rewards.GroupGiftItemOn) ; avec la Luck P3 (Features.LuckP3 / LuckP3Dev, lu ici), le reste d'un ancien
	-- ×2 de 30 min n'est plus relancé à la connexion : il est remis à 0 dans le profil, aucun attribut GiftLuck n'est posé (ni
	-- chance fantôme, ni pastille). Le cadeau pris (GroupGift), les autres récompenses et les achats ne sont pas touchés.
	-- Luck P3 coupé (PROD tant que Cantin n'a pas dit oui) : comme avant. Avec la règle allumée, la purge joue que le cadeau
	-- donne l'objet ou non (GroupGiftItem) : le cadeau n'apporte jamais de Luck sous la Luck additive.
	if left > 0 and not LiveFeatures.On("LuckP3") then
		startLuck(player, left)
	else
		(data :: any).GroupGiftLuckLeft = 0
	end
	local session: Session = {}
	sessions[player] = session
	task.spawn(watchMember, player, session)
end

local function onClaim(player: Player)
	local data = DataService.Get(player)
	local session = sessions[player]
	if data == nil or session == nil then
		return
	end
	if not LiveFeatures.On(SWITCH) then
		notify(player, CLAIM.Messages.Unavailable, "Warning")
		return
	end
	if data.GroupGift == true then
		publishClaimed(player, data)
		notify(player, CLAIM.Messages.Already, "Info")
		return
	end
	if not tutorialDone(data) then
		notify(player, CLAIM.Messages.TutorialFirst, "Info")
		return
	end
	if session.claiming then
		return
	end
	if session.deniedAt ~= nil and os.clock() - session.deniedAt < DENIED_KEEP and LiveFeatures.On(CACHE_SWITCH) then
		notify(player, CLAIM.Messages.NotMember, "Info")
		return
	end
	session.claiming = true
	local ok, member = pcall(memberNow :: any, player, session)
	session.claiming = false
	if sessions[player] ~= session then
		return
	end
	if not ok then
		warn(`[GroupGiftService] réclamation de {player.Name} : {member}`)
		member = nil
	end
	if member == nil then
		notify(player, CLAIM.Messages.Unreadable, "Warning")
		return
	end
	setAttribute(player, CLAIM.MemberAttribute, member)
	session.deniedAt = if member == false then os.clock() else nil
	if member == false then
		notify(player, CLAIM.Messages.NotMember, "Info")
		return
	end
	-- Relu après le yield : profil libéré, ou cadeau déjà pris entre-temps.
	local fresh = DataService.Get(player)
	if fresh == nil or fresh.GroupGift == true then
		return
	end
	if Rewards.GroupGiftItemOn then
		-- L-860 (Features.GroupGiftItem) : l'objet fixe, par le chemin des récompenses (RewardService.Grant, Kind « Item »,
		-- comme L-788) ; GroupGift = true dans la même exécution que le don. Refusé (inventaire plein) : rien de noté, la
		-- raison au joueur (Messages.ItemsFull), CLAIM encore possible. Donné : le message de l'objet (Messages.Item).
		local reward: Rewards.Reward = { Kind = "Item", ItemId = Rewards.GroupGiftItem.ItemId }
		local given = RewardService.Grant(player, reward, "Group", "GroupGiftItem", function()
			fresh.GroupGift = true
		end)
		if given then
			publishClaimed(player, fresh)
			notify(player, Rewards.GroupGiftItem.Thanks, "Success") -- Cantin 14/12 : phrase de remerciement en plus
			print(`[GroupGiftService] {player.Name} : cadeau du groupe pris, objet {reward.ItemId}`)
		end
		return
	end
	fresh.GroupGift = true
	if LiveFeatures.On("LuckP3") then
		-- Luck additive (Cantin 18/12 nuit : « le cadeau de groupe n'apporte aucune Luck ») : même si le cadeau ne donnait pas
		-- l'objet (GroupGiftItem coupé), le CLAIM ne donne plus de ×2 : cadeau noté pris, aucune chance, message sans « ×2 Luck ».
		(fresh :: any).GroupGiftLuckLeft = 0
		publishClaimed(player, fresh)
		notify(player, CLAIM.Hints.Done, "Success")
		print(`[GroupGiftService] {player.Name} : cadeau du groupe pris, sans chance (Luck additive)`)
		return
	end
	(fresh :: any).GroupGiftLuckLeft = CLAIM.Seconds
	startLuck(player, CLAIM.Seconds)
	publishClaimed(player, fresh)
	notify(player, CLAIM.Messages.Claimed, "Success")
	print(`[GroupGiftService] {player.Name} : cadeau du groupe pris, chance ×{CLAIM.Factor} pendant {CLAIM.Seconds} s de jeu`)
end

local function onClaimTest(command: string, player: Player, data: any)
	local session = sessions[player]
	if command == "reset" then
		data.GroupGift = false
		data.GroupGiftLuckLeft = 0
		lucks[player] = nil
		publishLuck(player, nil)
		publishClaimed(player, data)
		setAttribute(player, CLAIM.MemberAttribute, nil)
		if session then
			session.forced = nil
		end
		print(`[GroupGiftService] test : cadeau du groupe de {player.Name} remis à zéro (chance retirée)`)
	elseif session and (command == "member" or command == "nonmember") then
		session.forced = command == "member"
		setAttribute(player, CLAIM.MemberAttribute, session.forced)
		print(`[GroupGiftService] test : {player.Name} {if session.forced then "membre" else "pas membre"} pour la session : toucher CLAIM`)
	end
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
	if claimMode then -- 12/12 : Free Gift par CLAIM
		onClaimTest(command :: string, player, data)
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
	claimMode = LiveFeatures.On(CLAIM_SWITCH)
	if claimMode then
		-- 12/12 : Free Gift par CLAIM ; plus aucun don automatique.
		Net.Server.ClaimGroupGift:Connect(onClaim)
		DataService.OnProfileLoaded(onClaimLoaded)
		DataService.OnProfileReleasing(function(player: Player)
			syncLuck(player)
			lucks[player] = nil
		end)
		Players.PlayerRemoving:Connect(function(player: Player)
			sessions[player] = nil
			syncLuck(player) -- reste écrit avant la libération du profil, si elle vient après
			lucks[player] = nil
		end)
		local elapsed = 0
		RunService.Heartbeat:Connect(function(dt: number)
			elapsed += dt
			if elapsed < 1 then
				return
			end
			elapsed = 0
			for player in table.clone(lucks) do
				local ok, err = pcall(syncLuck :: any, player)
				if not ok then
					warn(`[GroupGiftService] chance du cadeau de {player.Name} : {err}`)
				end
			end
		end)
	else
		DataService.OnProfileLoaded(function(player: Player)
			start(player, GIFT.FirstDelay)
		end)
		Players.PlayerRemoving:Connect(function(player: Player)
			sessions[player] = nil
		end)
	end
	if IS_STUDIO then
		Workspace:GetAttributeChangedSignal(GIFT.TestAttribute):Connect(onTestAttribute)
	end
end

return GroupGiftService
