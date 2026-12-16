--!strict
-- ShopLikeService (Clément 14/12, précisé par Cantin ; Features.ShopLikes / ShopLikesDev ; valeurs : Config/ShopLikes) :
-- like d'une boutique de joueur, près de son grand socle « BEST ITEM » (RarestDisplay). On like la boutique, jamais l'objet
-- montré. Le nombre de likes reçus s'écrit dans le TextLabel LikeCount du socle (facultatif, posé par Clément).
--
-- Remote LikeShop(plotIndex) (invite de ShopLikeController, côté client) ; le serveur vérifie, dans l'ordre :
--   interrupteur allumé, profil du joueur chargé, parcelle connue, propriétaire = un joueur présent au profil chargé (une
--   parcelle libre ou celle du bot : refusé), AntiCheatService.Verify (déplacement sanctionné : refusé), personnage à
--   MaxDistance studs au plus du point du like (Config/ShopLikes.Anchor : LikePrompt du socle, sinon le socle ; parcelle sans
--   socle : refusé), pas sa propre boutique, pas déjà liké, mémoire pas pleine (MaxLiked). Accepté, dans la même exécution, sans yield : LikedShops[empreinte du UserId du propriétaire] = true
--   chez celui qui like, ShopLikes + 1 chez le propriétaire ; texte LikeCount réécrit ; Notify aux deux ; ShopLiked(UserId)
--   renvoyé à celui qui like (son client cache l'invite de cette boutique).
--
-- Sauvegarde (Types/Profile, deux champs facultatifs, sans changement de version, absents du gabarit : un profil d'avant se
-- charge tel quel, et rien n'est écrit tant que personne ne like) :
--   ShopLikes : likes reçus par la boutique du joueur (entier ≥ 0 ; absent = 0) ;
--   LikedShops : [empreinte(UserId) de 16 caractères hexadécimaux] = true, boutiques likées par le joueur (absent = aucune).
--   Jamais un UserId en clair : une demande d'effacement (RTBF) d'un propriétaire n'aurait pas pu le retirer des profils des
--   autres. Une ancienne clé non hachée (essais du DEV) est simplement inconnue : pas de migration.
-- La mémoire de qui a liké est chez celui qui like (une entrée par boutique qu'il a likée lui-même, bornée à MaxLiked), pas
-- chez le propriétaire : une boutique très likée ne grossit jamais, seul son compteur monte. Deux profils écrits : un arrêt
-- brutal entre leurs sauvegardes peut perdre un like ou en permettre un 2e de la même personne, jamais plus (aucun gain).
--
-- État pour le client : ShopLiked(UserId) envoyé à un joueur pour chaque propriétaire présent qu'il a déjà liké, au
-- chargement de son profil et à l'arrivée de la boutique de ce propriétaire.
-- Interrupteur coupé au démarrage : rien de branché (pris au prochain serveur) ; coupé en jeu : plus aucun like accepté.
--
-- Boutique du bot (Cantin 17/12, L-929 point 10 ; Features.ShopLikesBot / ShopLikesBotDev, lu à l'Init) : seul en jeu, un
-- joueur n'a autour de lui que des parcelles libres et celle du bot (OwnerUserId = 0) : aucune invite ouverte, rien à liker.
-- Allumé, la boutique du bot (PlotService.IsBotPlot) se like aussi, mêmes contrôles (anti-triche, distance) : un like par
-- joueur tant que ce bot reste, compte gardé en mémoire du serveur seulement (le bot n'a pas de profil ; aucun profil écrit,
-- ni chez le bot ni chez celui qui like), écrit dans son LikeCount (« 0 » à son arrivée, vidé à son départ) ; message
-- « You liked <BotName>'s shop! » ; ShopLiked(0) = la boutique du bot. Bot parti ou remplacé : compte et mémoire remis à zéro.
-- Coupé : la boutique du bot refusée, comme avant.
--
-- Tester dans Studio (barre de commande serveur) :
--   workspace:SetAttribute("ShopLikesTest", "reset <joueur>")   retire les likes donnés par ce joueur (pas les compteurs)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Format = require(Shared.Format)
local LiveFeatures = require(Shared.LiveFeatures)
local Net = require(Shared.Net.Net)
local ShopLikes = require(Shared.Config.ShopLikes)

local AntiCheatService = require(script.Parent.AntiCheatService)
local DataService = require(script.Parent.DataService)
local PlotService = require(script.Parent.PlotService)

local SWITCH = "ShopLikes"
local BOT_SWITCH = "ShopLikesBot" -- Cantin 17/12, L-929 point 10
local BOT_ATTRIBUTE = "BotName" -- PlotService : nom du bot sur sa parcelle, nil sans bot
local BOT_OWNER = 0 -- ShopLiked(0) : la boutique du bot
local TEST_ATTRIBUTE = "ShopLikesTest"
local MESSAGES = ShopLikes.Messages

-- Boutique du bot (BOT_SWITCH, lu à l'Init) : compte et joueurs qui l'ont likée, par parcelle, pour le bot présent.
local botOn = false
local botLikes: { [Model]: number } = {}
local botLikers: { [Model]: { [number]: boolean } } = {}

local ShopLikeService = {}
ShopLikeService.Priority = 120 -- après DataService (1), PlotService (10) et AntiCheatService (20)

local function notify(player: Player, message: string, kind: string)
	local ok, err = pcall(function()
		Net.Server.Notify:Fire(player, message, kind)
	end)
	if not ok then
		warn(`[ShopLikeService] Notify vers {player.Name} : {err}`)
	end
end

local function sendLiked(player: Player, ownerId: number)
	local ok, err = pcall(function()
		Net.Server.ShopLiked:Fire(player, ownerId)
	end)
	if not ok then
		warn(`[ShopLikeService] ShopLiked vers {player.Name} : {err}`)
	end
end

-- Likes reçus d'un profil (absent, pas un nombre, NaN, négatif : 0 ; entier).
local function countOf(data: any): number
	local count = data.ShopLikes
	if type(count) ~= "number" or count ~= count or count <= 0 or count == math.huge then
		return 0
	end
	return math.floor(count)
end

-- Boutiques likées d'un profil (table ou nil ; une valeur abîmée compte comme aucune).
local function likedOf(data: any): { [string]: boolean }?
	local liked = data.LikedShops
	return if type(liked) == "table" then liked else nil
end

-- Empreinte d'un UserId : 16 caractères hexadécimaux (2 FNV-1a 32 bits, l'une lue à l'envers) de SALT .. UserId. Fonction
-- pure et stable. Le sel reste ici, côté serveur : Config/ShopLikes est répliqué au client, il n'y serait pas secret.
local FINGERPRINT_SALT = "shoplikes-v1-7f3a9c52e1b8"

local function lane(text: string, basis: number, reverse: boolean): number
	local h = basis
	local first, last, step = 1, #text, 1
	if reverse then
		first, last, step = #text, 1, -1
	end
	for i = first, last, step do
		h = bit32.bxor(h, string.byte(text, i))
		-- h * 16777619 mod 2^32, sans dépasser 2^53 : 16777619 = 2^24 + 403.
		h = (h * 403 + bit32.lshift(h, 24)) % 4294967296
	end
	return h
end

local function fingerprint(ownerId: number): string
	local text = FINGERPRINT_SALT .. tostring(ownerId)
	return string.format("%08x%08x", lane(text, 2166136261, false), lane(text, 3735928559, true))
end

local function hasLiked(data: any, ownerId: number): boolean
	local liked = likedOf(data)
	return liked ~= nil and liked[fingerprint(ownerId)] == true
end

-- Texte du compte dans le LikeCount du socle de `plot` (absent : rien). nil = vidé (parcelle libre).
local function writeCount(plot: Model, count: number?)
	local socle = ShopLikes.FindSocle(plot)
	local label = if socle then socle:FindFirstChild(ShopLikes.CountLabel, true) else nil
	if label == nil or not label:IsA("TextLabel") then
		return
	end
	local text = if count then Format.short(count) else ""
	if label.Text ~= text then
		label.Text = text
	end
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	if character == nil then
		return nil
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root
	end
	return character.PrimaryPart
end

-- true si le personnage de `player` est à MaxDistance studs au plus du point du like de `plot`.
local function closeEnough(player: Player, plot: Model): boolean
	local anchor = ShopLikes.Anchor(plot)
	local point = if anchor then ShopLikes.Position(anchor) else nil
	local root = rootOf(player)
	if point == nil or root == nil then
		return false
	end
	return (root.Position - point).Magnitude <= ShopLikes.MaxDistance
end

-- Like de la boutique du bot (BOT_SWITCH) : en mémoire du serveur seulement, un par joueur tant que ce bot reste.
local function likeBot(player: Player, plot: Model)
	if not AntiCheatService.Verify(player) or not closeEnough(player, plot) then
		return
	end
	local likers = botLikers[plot]
	if likers == nil then
		likers = {}
		botLikers[plot] = likers
	end
	local set = likers :: { [number]: boolean }
	if set[player.UserId] then
		notify(player, MESSAGES.Already, "Info")
		sendLiked(player, BOT_OWNER)
		return
	end
	set[player.UserId] = true
	local total = (botLikes[plot] or 0) + 1
	botLikes[plot] = total
	writeCount(plot, total)
	local name = plot:GetAttribute(BOT_ATTRIBUTE)
	notify(player, string.format(MESSAGES.Liked, if type(name) == "string" then name else "Bot"), "Success")
	sendLiked(player, BOT_OWNER)
end

-- Bot arrivé, parti ou remplacé sur `plot` : compte et mémoire remis à zéro ; « 0 » écrit à son arrivée, vidé à son départ
-- (sauf si un joueur a déjà reçu la parcelle : son compte, écrit par onPlotAssigned, reste).
local function onBotChanged(plot: Model)
	botLikes[plot] = nil
	botLikers[plot] = nil
	if PlotService.GetOwner(plot) ~= nil then
		return
	end
	writeCount(plot, if PlotService.IsBotPlot(plot) then 0 else nil)
end

local function onLikeShop(player: Player, plotIndex: number)
	if not LiveFeatures.On(SWITCH) then
		return
	end
	local data = DataService.Get(player)
	if data == nil then
		return
	end
	local plot = PlotService.GetPlotByIndex(plotIndex)
	if plot == nil then
		return
	end
	local owner = PlotService.GetOwner(plot)
	if owner == nil then
		if botOn and PlotService.IsBotPlot(plot) then
			likeBot(player, plot) -- Cantin 17/12, L-929 point 10
		end
		return -- parcelle libre, ou bot (interrupteur coupé)
	end
	local ownerData = DataService.Get(owner)
	if ownerData == nil then
		return
	end
	-- Anti-triche tout de suite (audit 14/12) : un personnage téléporté près du socle juste avant l'appel est vu ici, pas au
	-- contrôle suivant ; sanctionné (ramené en arrière) : refusé.
	if not AntiCheatService.Verify(player) or not closeEnough(player, plot) then
		return
	end
	if owner == player then
		notify(player, MESSAGES.Own, "Warning")
		return
	end
	local ownerId = owner.UserId
	if hasLiked(data, ownerId) then
		notify(player, MESSAGES.Already, "Info")
		sendLiked(player, ownerId)
		return
	end
	local liked = likedOf(data)
	local count = 0
	if liked then
		for _ in liked do
			count += 1
		end
	end
	if count >= ShopLikes.MaxLiked then
		notify(player, MESSAGES.Full, "Warning")
		return
	end
	-- Écriture des deux profils, sans yield.
	if liked == nil then
		liked = {}
		data.LikedShops = liked
	end
	(liked :: { [string]: boolean })[fingerprint(ownerId)] = true
	local total = countOf(ownerData) + 1
	ownerData.ShopLikes = total
	writeCount(plot, total)
	notify(player, string.format(MESSAGES.Liked, owner.DisplayName), "Success")
	notify(owner, string.format(MESSAGES.Received, player.DisplayName), "Success")
	sendLiked(player, ownerId)
end

-- Boutique de `owner` arrivée sur `plot` : son compte affiché, et ShopLiked aux joueurs présents qui l'ont déjà likée.
local function onPlotAssigned(owner: Player, plot: Model)
	local ownerData = DataService.Get(owner)
	if ownerData == nil then
		return
	end
	writeCount(plot, countOf(ownerData))
	for _, other in Players:GetPlayers() do
		local data = if other ~= owner then DataService.Get(other) else nil
		if data and hasLiked(data, owner.UserId) then
			sendLiked(other, owner.UserId)
		end
	end
end

-- Profil de `player` chargé : ShopLiked pour chaque propriétaire présent qu'il a déjà liké.
local function onProfileLoaded(player: Player)
	if botOn then
		for plot, likers in botLikers do
			if likers[player.UserId] and PlotService.IsBotPlot(plot) then
				sendLiked(player, BOT_OWNER) -- revenu pendant le séjour du même bot
			end
		end
	end
	local data = DataService.Get(player)
	if data == nil or likedOf(data) == nil then
		return
	end
	for _, plot in PlotService.GetPlots() do
		local owner = PlotService.GetOwner(plot)
		if owner and owner ~= player and hasLiked(data, owner.UserId) then
			sendLiked(player, owner.UserId)
		end
	end
end

local function onTestAttribute()
	local value = Workspace:GetAttribute(TEST_ATTRIBUTE)
	if value == nil then
		return
	end
	Workspace:SetAttribute(TEST_ATTRIBUTE, nil)
	local command, who = string.match(tostring(value), "^(%S+)%s+(%S+)$")
	local player = if who then Players:FindFirstChild(who) else nil
	local data = if player and player:IsA("Player") then DataService.Get(player) else nil
	if command ~= "reset" or data == nil then
		warn(`[ShopLikeService] test : « {tostring(value)} » : attendu « reset <joueur> » avec un joueur présent`)
		return
	end
	data.LikedShops = nil
	for _, likers in botLikers do
		likers[(player :: any).UserId] = nil -- boutique du bot (ShopLikesBot)
	end
	print(`[ShopLikeService] test : likes donnés par {who} retirés (compteurs des boutiques inchangés)`)
end

function ShopLikeService.Init()
	if not LiveFeatures.On(SWITCH) then
		return
	end
	Net.Server.LikeShop:Connect(onLikeShop)
	PlotService.OnPlotAssigned(onPlotAssigned)
	PlotService.OnPlotReleased(function(_owner: Player, plot: Model)
		writeCount(plot, nil)
	end)
	DataService.OnProfileLoaded(onProfileLoaded)
	botOn = LiveFeatures.On(BOT_SWITCH)
	if botOn then
		for _, plot in PlotService.GetPlots() do
			plot:GetAttributeChangedSignal(BOT_ATTRIBUTE):Connect(function()
				onBotChanged(plot)
			end)
			if PlotService.IsBotPlot(plot) then
				onBotChanged(plot)
			end
		end
	end
	if RunService:IsStudio() then
		Workspace:GetAttributeChangedSignal(TEST_ATTRIBUTE):Connect(onTestAttribute)
	end
end

return ShopLikeService
