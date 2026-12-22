--!strict
-- BaseShieldService (L-981, Cantin 22/12) : bouclier de base. Tant qu'il est actif, personne ne peut braquer la boutique de
-- son propriétaire : sa porte ne se casse pas (ici), et rien ne se prend chez lui, au présentoir ni au sol (PvPService).
-- Différent du verrou (SkillTreeService, LockedUntil), qui ne change pas. Réglages et textes : Config/BaseShield.
--
-- Règles :
--   - Heures réelles : la fin est une date (secondes Unix de Workspace:GetServerTimeNow()), écrite dans le profil
--     (BaseShieldUntil) ; le temps passe aussi déconnecté, et le bouclier reprend dans n'importe quel serveur.
--   - Essai : TrialSeconds offertes une seule fois par joueur (profil : BaseShieldTrial), au premier vol subi réussi (voleur
--     vrai joueur, objet déposé) après sa protection débutant et son tuto. Le drapeau et la fin s'écrivent ensemble, sans yield :
--     jamais l'un sans l'autre dans une sauvegarde. Bouclier déjà actif : essai gardé pour un vol suivant.
--   - Achat (GrantFor) : la durée s'ajoute à la fin en cours.
--   - Activation : porte cassée refaite, comme SkillTreeService.LockFor. Ceux qui sont dedans ne peuvent plus rien prendre et
--     sortent à pied par la vitre (Shared/ShopGlassExit), verrou en plus : par ses règles à lui. Un vol déjà parti continue.
--   - Le bouclier tombe si son propriétaire casse la porte d'un autre joueur (pas celle du bot). Son premier coup sur cette
--     porte est retenu et l'avertit (WarnGap) : personne ne perd son bouclier sans avoir été prévenu.
--   - Il tombe aussi s'il prend un objet dans une boutique dont il a cassé la porte AVANT de recevoir son bouclier
--     (PvPService.BreakerSteals) ; sa première prise est retenue et l'avertit. Porte cassée par un autre : il le garde.
--   - Palier (profil et parcelle : BaseShieldTier) : le plus grand reçu depuis que le bouclier dure, effacé avec lui.
--   - La parcelle et le Player portent l'heure de fin (Config/BaseShield.UntilAttribute) ; retirée à la fin et au départ.
-- Aucune boucle : un seul task.delay par bouclier, annulé au départ, à la chute et à chaque prolongation. Interrupteur coupé (Features.BaseShield / BaseShieldDev) : aucun attribut,
-- aucun coup refusé, aucune écriture de profil sauf un temps déjà payé (GrantFor), exactement comme avant.
--
-- API :
--   BaseShieldService.IsOn() -> boolean
--   BaseShieldService.TimeLeft(player) -> number        secondes restantes, 0 sans bouclier
--   BaseShieldService.IsShielded(player) -> boolean
--   BaseShieldService.GrantFor(player, seconds) -> (boolean, string?)   reçu d'achat, sans yield ; false : rien n'est changé ;
--       true : le temps est écrit (jamais d'erreur après). L'appelant sauvegarde : le reçu et le temps partent ensemble.
--       Interrupteur coupé : le temps payé est écrit quand même, sans effet ni message tant qu'il l'est.
--   BaseShieldService.TestAllowed() -> boolean          Studio (place DEV ou non publiée) ou jeu DEV ; jamais en PROD, TEST ni LAB
--   BaseShieldService.Handle(player, text) -> (boolean, string)     commande de chat d'un admin, sur lui-même, là où TestAllowed :
--       /shield trial (l'essai, comme après un vol ; tuto et protection débutant ignorés), /shield reset (plus de bouclier, essai
--       de nouveau possible), /shield <secondes> (comme un achat). Aucune commande créée ailleurs.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local BaseShield = require(Shared.Config.BaseShield)
local GameEnv = require(Shared.Config.GameEnv)
local LiveFeatures = require(Shared.LiveFeatures)
local Net = require(Shared.Net.Net)

local DataService = require(script.Parent.DataService)
local PlotService = require(script.Parent.PlotService)
local PvPService = require(script.Parent.PvPService)
local TutorialService = require(script.Parent.TutorialService)
local WindowService = require(script.Parent.WindowService)

local MESSAGES = BaseShield.Messages

local BaseShieldService = {}
BaseShieldService.Priority = 130 -- après PvPService (120) : accroches posées par-dessus les siennes

-- Délai de fin en cours.
local timers: { [Player]: thread } = setmetatable({}, { __mode = "k" }) :: any
local noticeAt: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any
-- Dernier avertissement de `player`, sous bouclier (os.clock) : Key = WindowId de la porte frappée, ou « Steal » + WindowId.
local warned: { [Player]: { Key: string, At: number } } = setmetatable({}, { __mode = "k" }) :: any

local function serverNow(): number
	return Workspace:GetServerTimeNow()
end

local function finite(value: any): number?
	return if type(value) == "number" and value == value and math.abs(value) ~= math.huge then value else nil
end

local function notify(player: Player, message: string, kind: string)
	if player.Parent ~= nil then
		(Net.Server.Notify :: any):Fire(player, message, kind)
	end
end

function BaseShieldService.IsOn(): boolean
	return LiveFeatures.On("BaseShield")
end

local function endOf(player: Player): number?
	local data: any = DataService.Get(player)
	return if data then finite(data.BaseShieldUntil) else nil
end

function BaseShieldService.TimeLeft(player: Player): number
	if not BaseShieldService.IsOn() then
		return 0
	end
	local endAt = endOf(player)
	return if endAt then math.max(0, endAt - serverNow()) else 0
end

function BaseShieldService.IsShielded(player: Player): boolean
	return BaseShieldService.TimeLeft(player) > 0
end

local function stopTimer(player: Player)
	local timer = timers[player]
	timers[player] = nil
	if timer then
		task.cancel(timer)
	end
end

-- Retire le bouclier du profil, de la parcelle et du Player, et le dit. Sans yield.
local function clear(player: Player, data: any, message: string?, kind: string)
	data.BaseShieldUntil, data.BaseShieldTier = nil, nil
	stopTimer(player)
	warned[player] = nil
	for _, name in { BaseShield.UntilAttribute, BaseShield.WarnedAttribute, BaseShield.WarnedUntilAttribute } do
		player:SetAttribute(name, nil)
	end
	local plot = PlotService.GetPlot(player)
	if plot then
		plot:SetAttribute(BaseShield.UntilAttribute, nil)
		plot:SetAttribute(BaseShield.TierAttribute, nil)
	end
	if message then
		notify(player, message, kind)
	end
	DataService.Save(player)
end

local function watchEnd(player: Player, seconds: number)
	stopTimer(player)
	timers[player] = task.delay(seconds, function()
		timers[player] = nil -- en cours : plus rien à annuler
		local data: any = DataService.Get(player)
		if data == nil then
			return
		end
		local left = (finite(data.BaseShieldUntil) or 0) - serverNow()
		if left > 0 then
			watchEnd(player, left) -- réveillé un peu tôt : l'heure du serveur fait foi
		else
			clear(player, data, MESSAGES.Ended, "Warning")
		end
	end)
end

-- Met la parcelle et le délai de fin d'accord avec le profil : au chargement, à l'arrivée de la parcelle, à chaque ajout.
local function refresh(player: Player)
	local data: any = DataService.Get(player)
	if not BaseShieldService.IsOn() or data == nil or data.BaseShieldUntil == nil then
		return
	end
	local endAt = finite(data.BaseShieldUntil)
	local left = if endAt then endAt - serverNow() else 0
	if left <= 0 then
		clear(player, data, MESSAGES.EndedAway, "Warning")
		return
	end
	watchEnd(player, left)
	player:SetAttribute(BaseShield.UntilAttribute, endAt)
	local plot = PlotService.GetPlot(player)
	if plot == nil then
		return -- pas encore de parcelle : OnPlotAssigned
	end
	plot:SetAttribute(BaseShield.TierAttribute, finite(data.BaseShieldTier) or 1) -- avant la fin : le dôme s'allume à la bonne couleur
	-- L'attribut d'abord : à la porte refaite, PvPService voit déjà le bouclier.
	plot:SetAttribute(BaseShield.UntilAttribute, endAt)
	local windowId = WindowService.GetWindowId(plot)
	if windowId and WindowService.IsBroken(windowId) then
		WindowService.Rebuild(windowId)
	end
end

-- Ajoute `seconds` à la fin en cours et le dit (`text` : %s = temps restant). Une fois le temps écrit, une erreur ne remonte
-- plus : un achat serait refait (PendingGrants) et donné deux fois. Sans yield.
local function extend(player: Player, data: any, seconds: number, text: string)
	local before = finite(data.BaseShieldUntil) or 0
	local tier = math.max(BaseShield.TierOf(seconds), if before > serverNow() then finite(data.BaseShieldTier) or 1 else 1)
	data.BaseShieldUntil = math.max(serverNow(), before) + seconds
	data.BaseShieldTier = if tier > 1 then tier else nil
	local ok, err = pcall(function()
		refresh(player)
		if BaseShieldService.IsOn() then
			notify(player, string.format(text, BaseShield.FormatTime(BaseShieldService.TimeLeft(player))), "Success")
		end
	end)
	if not ok then
		warn(`[BaseShieldService] {player.Name} : bouclier écrit, mais {err}`)
	end
end

function BaseShieldService.GrantFor(player: Player, seconds: number): (boolean, string?)
	local duration = finite(seconds)
	if duration == nil or duration <= 0 then
		return false, "bad duration"
	end
	local data: any = DataService.Get(player)
	if data == nil then
		return false, "profile not loaded"
	end
	extend(player, data, duration, MESSAGES.Added)
	return true, nil
end

-- L'essai, une seule fois : le drapeau et la fin dans la même exécution, puis la sauvegarde.
local function giveTrial(player: Player): boolean
	local data: any = DataService.Get(player)
	if data == nil or data.BaseShieldTrial == true or BaseShieldService.IsShielded(player) then
		return false
	end
	data.BaseShieldTrial = true
	extend(player, data, BaseShield.TrialSeconds, MESSAGES.Trial)
	DataService.Save(player)
	return true
end

local function onTheftEnded(_thief: Player, victim: Player, _itemId: string, result: string, _reason: string)
	if result ~= "Stolen" or not BaseShieldService.IsOn() then
		return
	end
	if PvPService.IsBeginnerProtected(victim) or TutorialService.IsActive(victim) then
		return
	end
	giveTrial(victim)
end

-- `player`, sous bouclier, est-il déjà averti pour `key` (moins de WarnGap s) ? Sinon il l'est maintenant (`message`).
local function warnedFor(player: Player, key: string, message: string): boolean
	local now = os.clock()
	local last = warned[player]
	local known = last ~= nil and last.Key == key and now - last.At <= BaseShield.WarnGap
	warned[player] = { Key = key, At = now }
	player:SetAttribute(BaseShield.WarnedAttribute, key)
	player:SetAttribute(BaseShield.WarnedUntilAttribute, serverNow() + BaseShield.WarnGap)
	if not known then
		notify(player, message, "Warning")
	end
	return known
end

-- Point d'accroche de PvPService : `thief` prend un objet (taken) ou va le prendre dans la boutique dont il a cassé la porte.
local function breakerSteals(thief: Player, plot: Model, taken: boolean): boolean
	if not BaseShieldService.IsShielded(thief) then
		return true
	elseif taken then
		clear(thief, DataService.Get(thief), MESSAGES.Dropped, "Warning")
		return true
	end
	return warnedFor(thief, `Steal {WindowService.GetWindowId(plot)}`, MESSAGES.StealWarning)
end

-- Point d'accroche de WindowService : chaque coup sur la porte d'une boutique.
local function hitGate(player: Player, windowId: string, kind: string, model: Model): boolean
	if kind ~= "Plot" or not BaseShieldService.IsOn() then
		return true
	end
	local owner = PlotService.GetOwner(model) -- nil : parcelle libre ou bot, jamais de bouclier
	if owner == nil or owner == player then
		return true
	end
	local now = os.clock()
	local left = BaseShieldService.TimeLeft(owner)
	if left > 0 then
		if now - (noticeAt[player] or -math.huge) >= BaseShield.NoticeInterval then
			noticeAt[player] = now
			notify(player, string.format(MESSAGES.Refused, BaseShield.FormatTime(left)), "Alert")
		end
		return false
	end
	return not BaseShieldService.IsShielded(player) or warnedFor(player, windowId, MESSAGES.Warning)
end

local function onBroken(info: WindowService.BreakInfo)
	if info.Kind ~= "Plot" or not BaseShieldService.IsOn() then
		return
	end
	local breaker = info.Breaker
	local owner = PlotService.GetOwner(info.Model)
	if owner == nil or owner == breaker or not BaseShieldService.IsShielded(breaker) then
		return
	end
	clear(breaker, DataService.Get(breaker), MESSAGES.Dropped, "Warning")
end

function BaseShieldService.TestAllowed(): boolean
	if GameEnv.IsDev == true then
		return true
	end
	-- Studio : la place du jeu DEV ou une place pas publiée seulement (comme BubbleTriggerService : l'accès aux API de Studio
	-- écrit de vraies sauvegardes).
	local gameId = GameEnv.GameId
	return RunService:IsStudio() and (gameId == nil or gameId == 0 or gameId == GameEnv.DevGameId)
end

local function isAuthorised(player: Player): boolean
	local Admin = require(Shared.Config.Admin)
	local AdminService = (require :: any)(script.Parent:FindFirstChild("AdminService")) -- au premier usage : pas de boucle de require
	return AdminService.IsAdmin(player) == true and (RunService:IsStudio() or table.find(Admin.UserIds, player.UserId) ~= nil)
end

function BaseShieldService.Handle(player: Player, text: string): (boolean, string)
	if not BaseShieldService.TestAllowed() or not isAuthorised(player) then
		warn(`[BaseShieldService] commande refusée : {player.Name} ({player.UserId})`)
		return false, "Not allowed."
	elseif not BaseShieldService.IsOn() then
		return false, "Shield is off (Features.BaseShield)."
	end
	local data: any = DataService.Get(player)
	if data == nil then
		return false, "Profile not loaded."
	end
	local argument = string.lower(string.match(if type(text) == "string" then string.sub(text, 1, 100) else "", "^%S+%s+(%S+)") or "")
	if argument == "trial" then
		if giveTrial(player) then
			return true, "Free shield given."
		end
		return false, "Free shield already used, or a shield is active (/shield reset first)."
	elseif argument == "reset" then
		data.BaseShieldTrial = nil
		clear(player, data, nil, "Info")
		return true, "Shield removed, free shield available again."
	end
	local seconds = tonumber(argument)
	if seconds == nil then
		return false, "Usage: /shield trial, /shield reset or /shield <seconds>."
	end
	local ok, why = BaseShieldService.GrantFor(player, seconds)
	DataService.Save(player)
	return ok, if ok then `Shield +{BaseShield.FormatTime(seconds)}.` else `Not added ({why}).`
end

-- Comme BubbleTriggerService : l'auteur est lu dans TextSource.UserId, jamais dans le texte ; réponse par Notify.
local function createCommand()
	local ok, err = pcall(function()
		local TextChatService = game:GetService("TextChatService")
		local command = Instance.new("TextChatCommand")
		command.Name = "BaseShieldCommand"
		command.PrimaryAlias = "/shield"
		pcall(function()
			(command :: any).AutocompleteVisible = false
		end)
		command.Triggered:Connect(function(source: TextSource, text: string)
			local player = Players:GetPlayerByUserId(source.UserId)
			if player == nil then
				return
			end
			local okRun, okResult, message = pcall(BaseShieldService.Handle, player, text)
			if not okRun then
				warn(`[BaseShieldService] erreur de la commande : {okResult}`)
				notify(player, "Server error.", "Warning")
				return
			end
			notify(player, message, if okResult then "Info" else "Warning")
		end)
		command.Parent = TextChatService
	end)
	if not ok then
		warn(`[BaseShieldService] commande /shield pas créée : {err}`)
	end
end

function BaseShieldService.Init()
	WindowService.AddHitGate(hitGate)
	WindowService.OnBroken(onBroken)
	PvPService.OnTheftEnded(onTheftEnded)
	PvPService.BreakerSteals = breakerSteals
	PlotService.OnPlotAssigned(function(player: Player, _plot: Model)
		refresh(player)
	end)
	PlotService.OnPlotReleased(function(player: Player, plot: Model)
		stopTimer(player)
		plot:SetAttribute(BaseShield.UntilAttribute, nil)
		plot:SetAttribute(BaseShield.TierAttribute, nil)
	end)
	DataService.OnProfileLoaded(refresh)
	DataService.OnProfileReleasing(stopTimer) -- sans parcelle aussi
	if BaseShieldService.TestAllowed() then
		createCommand()
	end
end

return BaseShieldService
