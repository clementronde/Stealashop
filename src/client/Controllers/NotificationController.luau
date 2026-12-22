--!strict
-- NotificationController (MAJ 7, vague GC6, a410, client) : le côté joueur des notifications Roblox hors du jeu
-- (Config/Notifications ; envoi : NotificationService). Coupé par Features.ExperienceNotifications.
--   - consentement : après Notifications.PromptDelay s de jeu, une fois par session, si Roblox le permet
--     (ExperienceNotificationService:CanPromptOptInAsync), la fenêtre de Roblox s'ouvre (PromptOptIn ; texte fixe de
--     Roblox, aucune UI de Clément). Refuser ne change rien au jeu ;
--   - premier plan : la fenêtre du jeu quitte ou retrouve le premier plan (UserInputService.WindowFocusReleased,
--     WindowFocused) : remote ReportFocus(false / true), pour que le vol d'un objet de sa boutique lui soit signalé
--     hors du jeu.
--   - Cantin 22/12 (Features.NotificationAskAtGift) : la demande vient au cadeau de fin de tuto, une seule fois par profil
--     (attribut Notifications.AskAttribute posé par NotificationService), à son tour dans la file commune (Controllers/UI/
--     OfferGate, en premier) ; plus jamais à PromptDelay. Coupé : comme avant.
-- API (client) : aucune.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Features = require(Config:WaitForChild("Features"))
local Notifications = require(Config:WaitForChild("Notifications"))

local IS_STUDIO = RunService:IsStudio()

local NotificationController = {}

local function log(message: string)
	if IS_STUDIO then
		print(`[Notifications] {message}`)
	end
end

-- Cantin 22/12 : file commune et interrupteurs, nil sans elle (bancs à liste de modules fixe).
local OFFER_KEY = "Notifications" -- Shared/AutoOffer.Order
local offerGate: any = (function(): any
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("OfferGate") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

-- Vrai si la fenêtre de Roblox s'est ouverte.
local function prompt(before: (() -> ())?): boolean
	local ok, service = pcall(function(): any
		return game:GetService("ExperienceNotificationService" :: any)
	end)
	if not ok or service == nil then
		log("ExperienceNotificationService indisponible : pas de demande de consentement")
		return false
	end
	local checked, can = pcall(function(): any
		return (service :: any):CanPromptOptInAsync()
	end)
	if not checked then
		log(`CanPromptOptInAsync : {can}`)
		return false
	end
	if can ~= true then
		log("demande de consentement pas permise (déjà inscrit, moins de 13 ans ou déjà vue)")
		return false
	end
	if before then
		before() -- noté avant la fenêtre : jamais deux fois
	end
	local shown, err = pcall(function()
		(service :: any):PromptOptIn()
	end)
	if not shown then
		log(`PromptOptIn : {err}`)
	end
	return shown
end

-- La demande au moment du cadeau : son tour réservé dès AskSoon, puis une seule demande quand rien d'autre ne se joue.
local function askAtGift()
	local player = Players.LocalPlayer
	local asked = false
	local function closed()
		offerGate.Hide(OFFER_KEY)
	end
	local function step()
		local state = player:GetAttribute(Notifications.AskAttribute)
		offerGate.Want(OFFER_KEY, state ~= nil and not asked)
		if state ~= Notifications.AskNow or asked then
			return
		end
		asked = true
		task.spawn(function()
			offerGate.Want(OFFER_KEY, true)
			task.wait(Notifications.AskAfter)
			while offerGate.Busy() or not offerGate.Turn(OFFER_KEY) do
				task.wait(0.5)
			end
			local connection: RBXScriptConnection? = nil
			pcall(function()
				connection = (game:GetService("ExperienceNotificationService" :: any) :: any).OptInPromptClosed:Connect(closed)
			end)
			local noted = function()
				pcall(function()
					(require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any).Client.NotificationPrompted:Fire()
				end)
			end
			if prompt(noted) then -- refusée d'avance par Roblox (déjà inscrit, moins de 13 ans) : rien à l'écran, son tour est rendu
				offerGate.Show(OFFER_KEY)
				task.wait(Notifications.AskTimeout)
				closed()
			else
				offerGate.Want(OFFER_KEY, false)
			end
			if connection then
				connection:Disconnect()
			end
		end)
	end
	player:GetAttributeChangedSignal(Notifications.AskAttribute):Connect(step)
	step()
end

function NotificationController.Start()
	if Features.ExperienceNotifications ~= true then
		return
	end
	task.spawn(function()
		local ok, net = pcall(function(): any
			return require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
		end)
		if not ok then
			log(`Net introuvable : premier plan pas signalé ({net})`)
			return
		end
		local function report(focused: boolean)
			pcall(function()
				net.Client.ReportFocus:Fire(focused)
			end)
		end
		UserInputService.WindowFocusReleased:Connect(function()
			report(false)
		end)
		UserInputService.WindowFocused:Connect(function()
			report(true)
		end)
	end)
	if offerGate ~= nil and offerGate.Switch("NotificationAskAtGift") then
		askAtGift()
		return
	end
	task.delay(Notifications.PromptDelay, function()
		if Players.LocalPlayer.Parent == Players then
			prompt()
		end
	end)
end

return NotificationController
