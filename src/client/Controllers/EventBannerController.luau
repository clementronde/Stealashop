--!strict
-- EventBannerController (client ; vague 51, a167, MAJ 0) : la bannière d'événement live UI_EventBanner de Clément
-- (facultative au contrat, Contract/UI ; noms proposés : Title, Timer, Effect). L'état vient des attributs du
-- Workspace posés par EventService (Config/LiveEvents : LiveEvent = Id du format, LiveEventEndsAt = fin, heure du
-- serveur) : rien n'est envoyé au serveur, rien n'est décidé ici.
--
-- Pendant un événement : écran allumé (Enabled), Title = DisplayName du format, Effect = son effet en une ligne,
-- Timer = temps restant (LiveEvents.FormatTimer : « 29:59 », « 1:05:00 »), refait chaque seconde. Hors événement
-- (ou Id inconnu du client) : écran éteint. Seuls Enabled et les trois textes sont touchés : ni taille, ni
-- position, ni style de Clément (la bannière est en bas ou au milieu de l'écran, jamais en haut).
-- a285 (21/11, L-240 point 3) : la chance du serveur en cours (attributs ServerLuck et ServerLuckEndsAt du Workspace,
-- MonetizationService) se montre dans la même bannière quand aucun événement live n'y est (l'événement passe
-- devant), seulement avec Monetization.ServerLuck.Enabled (SERVER_LUCK) : Title = « SERVER LUCK ×2 », Effect =
-- « Rarer boxes for everyone » (ServerLuck.Banner), Timer = temps restant. Un élément absent : son texte n'est pas
-- écrit, sans erreur ; écran absent : rien.
-- a425 (24/11, L-318 Q2) : le fourgon blindé de la casse du siècle (attributs du Workspace de Config/ArmoredVan,
-- StateAttribute « Soon » ou « Road » et EndsAtAttribute, posés par ArmoredVanService) passe après l'événement live et
-- avant la chance du serveur : Title et Effect de ArmoredVan.Banner[état], Timer = temps jusqu'au départ (Soon) ou
-- jusqu'à sa fuite (Road). Config/ArmoredVan absente (bancs) : rien de plus.
-- 11/12 (admin abuse, Features.AdminAbuse ; Config/AdminAbuse) : le boost lancé sur tous les serveurs (attributs du
-- Workspace AdminAbuseBoost, AdminAbuseFactor, AdminAbuseEndsAt, posés par AdminAbuseService) se montre dans l'écran
-- facultatif de Clément UI_AdminAbuseBanner (Title « ADMIN ABUSE », Boost « ×3 LUCK », Effect, Timer), allumé à part ;
-- sans lui, dans UI_EventBanner, devant tout le reste (l'événement live revient à la fin du boost). Config/AdminAbuse
-- absente (faux arbre de banc) : rien de plus.
--
-- API (client) :
--   EventBannerController.GetState() -> { Id: string?, Shown: boolean, Timer: string? }
--       Id = Id du format live, « ServerLuck » pour la chance du serveur, ou « AdminAbuse » (bannière partagée).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LiveEvents = require(Shared:WaitForChild("Config"):WaitForChild("LiveEvents"))
local Monetization = require(Shared:WaitForChild("Config"):WaitForChild("Monetization"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))

export type BannerState = {
	Id: string?,
	Shown: boolean,
	Timer: string?,
}

type Content = { Id: string, Title: string, Effect: string, Remaining: number, Boost: string? }

local SCREEN_NAME: string = LiveEvents.BannerScreen
local REFRESH = 1 -- s entre deux chronos
local LUCK = Monetization.ServerLuck
local LUCK_ID = "ServerLuck"
local VAN_ID = "ArmoredVan" -- a425

-- a425 : Config/ArmoredVan, protégée (absente d'un faux arbre de banc : pas de fourgon dans la bannière).
type VanBanner = { StateAttribute: string, EndsAtAttribute: string, Banner: { [string]: { Title: string, Effect: string } } }
-- L-598 (Clément, 02/12) : le fourgon n'est dans la bannière que si Features.ArmoredVanBanner (partout) ou
-- ArmoredVanBannerDev (jeu DEV, Config/ProductIds.IsDev) est allumé (éteints). Config/Features absente (faux arbre de
-- banc) : comportement d'avant, fourgon montré.
local function vanBannerOn(config: Instance): boolean
	local featuresModule = config:FindFirstChild("Features")
	if featuresModule == nil then
		return true
	end
	local ok, features = pcall(require, featuresModule :: any)
	if not ok or type(features) ~= "table" then
		return false
	end
	if (features :: any).ArmoredVanBanner == true then
		return true
	end
	if (features :: any).ArmoredVanBannerDev ~= true then
		return false
	end
	local ids = config:FindFirstChild("ProductIds")
	if ids == nil then
		return false
	end
	local okIds, result = pcall(require, ids :: any)
	return okIds and type(result) == "table" and (result :: any).IsDev == true
end

local function loadVan(): VanBanner?
	local ok, value = pcall(function(): any
		local config = Shared:FindFirstChild("Config")
		if config == nil or config:FindFirstChild("ArmoredVan") == nil or not vanBannerOn(config) then
			return nil
		end
		return require(Shared:WaitForChild("Config"):WaitForChild("ArmoredVan")) :: any
	end)
	if ok and type(value) == "table" and type(value.Banner) == "table" and type(value.StateAttribute) == "string" then
		return value
	end
	return nil
end
local VAN: VanBanner? = loadVan()

-- 11/12 : Config/AdminAbuse, protégée (absente d'un faux arbre de banc : pas d'admin abuse dans la bannière).
local ABUSE: any = (function(): any
	local ok, value = pcall(function(): any
		local config = Shared:FindFirstChild("Config")
		local module = if config then config:FindFirstChild("AdminAbuse") else nil
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(value) == "table" and type(value.ById) == "table" then value else nil
end)()
local ABUSE_ID = "AdminAbuse"

local EventBannerController = {}

local shownId: string? = nil
local timerText: string? = nil
local shown = false
local loop: thread? = nil

local function screen(): ScreenGui?
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gui = if playerGui then playerGui:FindFirstChild(SCREEN_NAME) else nil
	return if gui and gui:IsA("ScreenGui") then gui else nil
end

local function setText(gui: Instance, path: string, text: string)
	local found = Find.path(gui, path)
	if found and found:IsA("TextLabel") then
		found.Text = text
	end
end

local function untilAttribute(name: string): number
	local endsAt = Workspace:GetAttribute(name)
	return if type(endsAt) == "number" then endsAt - Workspace:GetServerTimeNow() else 0
end

-- « ×2 », « ×1.5 ».
local function factorLabel(factor: number): string
	return if factor == math.floor(factor) then string.format("×%d", factor) else string.format("×%.1f", factor)
end

-- 11/12 : le boost d'admin abuse en cours (attributs d'AdminAbuseService) ; nil = aucun.
local function abuseContent(): Content?
	local abuse = ABUSE
	if abuse == nil then
		return nil
	end
	local id = Workspace:GetAttribute(abuse.BoostAttribute)
	local boost = if type(id) == "string" then abuse.ById[id] else nil
	local factor = Workspace:GetAttribute(abuse.FactorAttribute)
	local left = untilAttribute(abuse.EndsAtAttribute)
	if boost == nil or type(factor) ~= "number" or factor ~= factor or left <= 0 then
		return nil
	end
	local text = abuse.FactorText(factor)
	return {
		Id = ABUSE_ID,
		Title = tostring(abuse.BannerTitle),
		Effect = string.format(boost.Line, text),
		Remaining = left,
		Boost = string.format(boost.Short, text),
	}
end

local function abuseScreen(): ScreenGui?
	local abuse = ABUSE
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gui = if abuse and playerGui then playerGui:FindFirstChild(abuse.BannerScreen) else nil
	return if gui and gui:IsA("ScreenGui") then gui else nil
end

-- Ce que la bannière montre : l'admin abuse (sans écran à lui), l'événement live, sinon la chance du serveur ; nil = rien.
local function currentContent(): Content?
	if abuseScreen() == nil then
		local abuse = abuseContent()
		if abuse then
			return abuse
		end
	end
	local id = Workspace:GetAttribute(LiveEvents.IdAttribute)
	local format = if type(id) == "string" then LiveEvents.ById[id] else nil
	if format then
		return { Id = format.Id, Title = format.DisplayName, Effect = format.Effect, Remaining = untilAttribute(LiveEvents.EndsAtAttribute) }
	end
	local van = VAN -- a425 : le fourgon blindé, annoncé ou en route
	if van then
		local state = Workspace:GetAttribute(van.StateAttribute)
		local text = if type(state) == "string" then van.Banner[state] else nil
		local left = untilAttribute(van.EndsAtAttribute)
		if text and left > 0 then
			return { Id = VAN_ID, Title = text.Title, Effect = text.Effect, Remaining = left }
		end
	end
	if not LUCK.Enabled then
		return nil
	end
	-- 01/12 (L-583) : la chance du serveur ne compte pas pour un compte restreint ou dont la règle est encore inconnue
	-- (OpenLuck.ServerLuckFor) : pas de bannière qui la promet.
	if Players.LocalPlayer:GetAttribute("PaidRandomItems") ~= "allowed" then
		return nil
	end
	local factor = Workspace:GetAttribute(LUCK.Attribute)
	local left = untilAttribute(LUCK.EndsAtAttribute)
	if type(factor) ~= "number" or factor ~= factor or factor <= 1 or left <= 0 then
		return nil
	end
	return {
		Id = LUCK_ID,
		Title = string.format(LUCK.Banner.Title, factorLabel(factor)),
		Effect = LUCK.Banner.Effect,
		Remaining = left,
	}
end

-- 11/12 : UI_AdminAbuseBanner de Clément (Title, Boost, Timer, Effect) ; vrai tant qu'il montre un boost.
local function refreshAbuse(): boolean
	local gui = abuseScreen()
	if gui == nil then
		return false
	end
	local content = abuseContent()
	if content == nil then
		gui.Enabled = false
		return false
	end
	setText(gui, "Title", content.Title)
	setText(gui, "Boost", content.Boost or "")
	setText(gui, "Effect", content.Effect)
	setText(gui, "Timer", LiveEvents.FormatTimer(content.Remaining))
	gui.Enabled = true
	return true
end

-- Écran à jour (allumé, textes) ; renvoie vrai tant qu'il y a quelque chose à montrer.
local function refresh(): boolean
	local abuseShown = refreshAbuse()
	local content = currentContent()
	local gui = screen()
	if content == nil then
		shownId, timerText, shown = nil, nil, false
		if gui then
			gui.Enabled = false
		end
		return abuseShown
	end
	shownId = content.Id
	timerText = LiveEvents.FormatTimer(content.Remaining)
	shown = gui ~= nil
	if gui then
		setText(gui, "Title", content.Title)
		setText(gui, "Effect", content.Effect)
		setText(gui, "Timer", timerText :: string)
		gui.Enabled = true
	end
	return true
end

local function onChanged()
	if not refresh() or loop ~= nil then
		return
	end
	loop = task.spawn(function()
		while refresh() do
			task.wait(REFRESH)
		end
		loop = nil
	end)
end

function EventBannerController.GetState(): BannerState
	return { Id = shownId, Shown = shown, Timer = timerText }
end

-- Retour testeur n°3 (05/12, Features.EventBannerResync / …Dev) : HudMask remet à la fin d'une poursuite la valeur
-- d'avant (allumée) d'un écran que ce contrôleur a éteint pendant le masque, avec l'ancien texte et un chrono figé.
-- Écran rallumé par un autre code : on revoit tout de suite ce qu'il y a à montrer (rien : il se recoupe).
local function resyncOn(): boolean
	local ok, on = pcall(function(): boolean
		local config = Shared:FindFirstChild("Config")
		if config == nil or config:FindFirstChild("Features") == nil or config:FindFirstChild("ProductIds") == nil then
			return false -- faux arbre d'un banc : comme avant
		end
		local features: any = require(Shared:WaitForChild("Config"):WaitForChild("Features")) :: any
		local ids: any = require(Shared:WaitForChild("Config"):WaitForChild("ProductIds")) :: any
		return features.EventBannerResync == true or (features.EventBannerResyncDev == true and ids.IsDev == true)
	end)
	return ok and on == true
end
local function watchScreen(gui: Instance)
	if gui.Name ~= SCREEN_NAME or not gui:IsA("ScreenGui") then
		return
	end
	local screenGui = gui :: ScreenGui
	screenGui:GetPropertyChangedSignal("Enabled"):Connect(function()
		if screenGui.Enabled and resyncOn() then
			onChanged()
		end
	end)
end

function EventBannerController.Start()
	pcall(function() -- protégé : un faux PlayerGui de banc n'a pas toujours ces signaux
		local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if playerGui then
			for _, child in playerGui:GetChildren() do
				watchScreen(child)
			end
			playerGui.ChildAdded:Connect(watchScreen) -- copie neuve de l'écran (ResetOnSpawn)
		end
	end)
	Workspace:GetAttributeChangedSignal(LiveEvents.IdAttribute):Connect(onChanged)
	Workspace:GetAttributeChangedSignal(LiveEvents.EndsAtAttribute):Connect(onChanged)
	if VAN then
		Workspace:GetAttributeChangedSignal((VAN :: VanBanner).StateAttribute):Connect(onChanged)
		Workspace:GetAttributeChangedSignal((VAN :: VanBanner).EndsAtAttribute):Connect(onChanged)
	end
	if LUCK.Enabled then
		Workspace:GetAttributeChangedSignal(LUCK.Attribute):Connect(onChanged)
		Workspace:GetAttributeChangedSignal(LUCK.EndsAtAttribute):Connect(onChanged)
	end
	local abuse = ABUSE
	if abuse then -- 11/12 : admin abuse
		Workspace:GetAttributeChangedSignal(abuse.BoostAttribute):Connect(onChanged)
		Workspace:GetAttributeChangedSignal(abuse.FactorAttribute):Connect(onChanged)
		Workspace:GetAttributeChangedSignal(abuse.EndsAtAttribute):Connect(onChanged)
	end
	onChanged()
end

return EventBannerController
