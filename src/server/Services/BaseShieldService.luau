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
--   - Activation : porte cassée refaite, comme SkillTreeService.LockFor ; les intrus sont sortis par PvPService. Un vol déjà
--     parti avec l'objet continue.
--   - Le bouclier tombe si son propriétaire casse la porte d'un autre joueur (pas celle du bot). Son premier coup sur cette
--     porte est retenu et l'avertit (WarnGap) : personne ne perd son bouclier sans avoir été prévenu.
--   - La parcelle porte l'heure de fin (Config/BaseShield.UntilAttribute) ; retirée à la fin et au départ du joueur.
-- Aucune boucle : un seul task.delay par bouclier. Interrupteur coupé (Features.BaseShield / BaseShieldDev) : aucun attribut,
-- aucun coup refusé, aucune écriture de profil, exactement comme avant.
--
-- API :
--   BaseShieldService.IsOn() -> boolean
--   BaseShieldService.TimeLeft(player) -> number        secondes restantes, 0 sans bouclier
--   BaseShieldService.IsShielded(player) -> boolean
--   BaseShieldService.GrantFor(player, seconds) -> (boolean, string?)   reçu d'achat, sans yield ; false : rien n'est changé
--   BaseShieldService.TestAllowed() -> boolean          Studio (place DEV ou non publiée) ou jeu DEV ; jamais en PROD, TEST ni LAB
--   BaseShieldService.Test(player, action, seconds?) -> (boolean, string)
--       commandes admin : « Trial » (l'essai, comme après un vol, tuto et protection débutant ignorés), « Reset » (plus de
--       bouclier, essai de nouveau possible), « Add » (seconds de bouclier). L'appelant vérifie que c'est un admin.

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

-- Jeton du délai de fin en cours : un bouclier prolongé, tombé ou remis à zéro rend le délai d'avant sans effet.
local timers: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any
local noticeAt: { [Player]: number } = setmetatable({}, { __mode = "k" }) :: any
-- Dernier coup de `player`, sous bouclier, sur la porte d'un autre joueur (os.clock) : il est prévenu pour celle-là.
local warned: { [Player]: { WindowId: string, At: number } } = setmetatable({}, { __mode = "k" }) :: any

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

-- Retire le bouclier du profil et de la parcelle, et le dit. Sans yield.
local function clear(player: Player, data: any, message: string?, kind: string)
	data.BaseShieldUntil = nil
	timers[player] = (timers[player] or 0) + 1
	warned[player] = nil
	local plot = PlotService.GetPlot(player)
	if plot then
		plot:SetAttribute(BaseShield.UntilAttribute, nil)
	end
	if message then
		notify(player, message, kind)
	end
	DataService.Save(player)
end

local function watchEnd(player: Player, token: number, seconds: number)
	task.delay(seconds, function()
		local data: any = DataService.Get(player)
		if timers[player] ~= token or data == nil then
			return
		end
		local left = (finite(data.BaseShieldUntil) or 0) - serverNow()
		if left > 0 then
			watchEnd(player, token, left) -- réveillé un peu tôt : l'heure du serveur fait foi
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
	local token = (timers[player] or 0) + 1
	timers[player] = token
	watchEnd(player, token, left)
	local plot = PlotService.GetPlot(player)
	if plot == nil then
		return -- pas encore de parcelle : OnPlotAssigned
	end
	-- L'attribut d'abord : PvPService sort les intrus en voyant la porte refaite d'une boutique sous bouclier.
	plot:SetAttribute(BaseShield.UntilAttribute, endAt)
	local windowId = WindowService.GetWindowId(plot)
	if windowId and WindowService.IsBroken(windowId) then
		WindowService.Rebuild(windowId)
	end
end

local function extend(player: Player, data: any, seconds: number)
	local now = serverNow()
	data.BaseShieldUntil = math.max(now, finite(data.BaseShieldUntil) or 0) + seconds
	refresh(player)
end

function BaseShieldService.GrantFor(player: Player, seconds: number): (boolean, string?)
	if not BaseShieldService.IsOn() then
		return false, "shield disabled"
	end
	local duration = finite(seconds)
	if duration == nil or duration <= 0 then
		return false, "bad duration"
	end
	local data: any = DataService.Get(player)
	if data == nil then
		return false, "profile not loaded"
	end
	extend(player, data, duration)
	notify(player, string.format(MESSAGES.Added, BaseShield.FormatTime(BaseShieldService.TimeLeft(player))), "Success")
	DataService.Save(player)
	return true, nil
end

-- L'essai, une seule fois : le drapeau et la fin dans la même exécution, puis la sauvegarde.
local function giveTrial(player: Player): boolean
	local data: any = DataService.Get(player)
	if data == nil or data.BaseShieldTrial == true or BaseShieldService.IsShielded(player) then
		return false
	end
	data.BaseShieldTrial = true
	extend(player, data, BaseShield.TrialSeconds)
	notify(player, string.format(MESSAGES.Trial, BaseShield.FormatTime(BaseShield.TrialSeconds)), "Success")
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
	if BaseShieldService.IsShielded(player) then
		local last = warned[player]
		local known = last ~= nil and last.WindowId == windowId and now - last.At <= BaseShield.WarnGap
		warned[player] = { WindowId = windowId, At = now }
		if not known then
			notify(player, MESSAGES.Warning, "Warning")
			return false
		end
	end
	return true
end

local function onBroken(info: WindowService.BreakInfo)
	if info.Kind ~= "Plot" or not BaseShieldService.IsOn() then
		return
	end
	local breaker = info.Breaker
	local owner = PlotService.GetOwner(info.Model)
	if breaker == nil or owner == nil or owner == breaker or not BaseShieldService.IsShielded(breaker) then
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

function BaseShieldService.Test(player: Player, action: string, seconds: number?): (boolean, string)
	if not BaseShieldService.TestAllowed() then
		return false, "DEV only."
	elseif not BaseShieldService.IsOn() then
		return false, "Shield is off (Features.BaseShield)."
	end
	local data: any = DataService.Get(player)
	if data == nil then
		return false, "Profile not loaded."
	elseif action == "Trial" then
		if giveTrial(player) then
			return true, `{player.Name}: free shield given`
		end
		return false, "Free shield already used, or a shield is active (Reset first)."
	elseif action == "Reset" then
		data.BaseShieldTrial = nil
		clear(player, data, nil, "Info")
		return true, `{player.Name}: shield removed, free shield available again`
	elseif action == "Add" then
		local ok, why = BaseShieldService.GrantFor(player, seconds or 0)
		return ok, if ok then `{player.Name}: shield +{seconds} s` else `Not added ({why}).`
	end
	return false, "Unknown shield action (Trial, Reset, Add)."
end

function BaseShieldService.Init()
	WindowService.AddHitGate(hitGate)
	WindowService.OnBroken(onBroken)
	PvPService.OnTheftEnded(onTheftEnded)
	PlotService.OnPlotAssigned(function(player: Player, _plot: Model)
		refresh(player)
	end)
	PlotService.OnPlotReleased(function(player: Player, plot: Model)
		timers[player] = (timers[player] or 0) + 1
		plot:SetAttribute(BaseShield.UntilAttribute, nil)
	end)
	DataService.OnProfileLoaded(refresh)
end

return BaseShieldService
