--!strict
-- TreadmillAdController (L-911, Clément le 15/12 ; client) : la carte de la pub récompensée du tapis, UI_TreadmillAd_F2R de
-- Clément (posée dans le DEV v2578, Enabled = false : le code l'allume ; UI_TreadmillAd si elle est renommée). Interrupteur :
-- Features.TreadmillAd (TreadmillAdDev dans le jeu DEV), lu au démarrage (Monetization.TreadmillAd.Live) ; serveur :
-- AdRewardService.
--
-- La carte n'est montrée que :
--   - interrupteur allumé et produit créé dans ce jeu (Monetization.TreadmillAd.Id ≠ 0), achats pas coupés ;
--   - le joueur en séance sur son tapis (attribut TrainingMachine = « Treadmill » du Player, posé par TrainingService) ;
--   - et une pub disponible : AdService:GetAdAvailabilityNowAsync(Enum.AdFormat.RewardedVideo) relu à chaque montée sur le
--     tapis, après chaque pub et à la fin du boost (une réponse ne vaut que pour une pub) ; pendant le boost (attribut
--     AdSpeedX2EndsAt du Player, heure serveur), la carte reste montrée sur le tapis avec Timer (« 0:24 ») et AdButton caché.
-- AdButton : envoie TreadmillAdRequest (le serveur vérifie tout et montre la pub) ; caché jusqu'à la réponse. CloseButton :
-- carte fermée jusqu'à la prochaine montée sur le tapis. Hors tactile (UserInputService.PreferredInput), AdCard passe dans
-- F2R_RailPC avec ses attributs PcPosition et PcSize (demande de Clément) ; sinon il reste dans F2R_RailAnchor, tel quel.
-- Sans l'écran, ou coupé : rien (aucun repli, l'écran est à Clément).
-- Touché dans l'écran : Enabled (par HudMask.SetShown, 17/12), Visible de AdButton et Timer, Text de Timer ; hors tactile :
-- Parent, Position et Size de AdCard.

-- Cantin 22/12 (Features.OneOfferAtATime, Controllers/UI/OfferGate) : la carte prend son tour dans la file commune, en dernier,
-- et s'efface quand une autre sollicitation s'ouvre ; elle revient à son tour tant que le joueur est sur le tapis. Pendant le
-- boost (Timer), elle n'est plus une offre : montrée tout de suite, hors de la file. Coupé : comme avant.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local Monetization = require(Shared:WaitForChild("Config"):WaitForChild("Monetization"))

local TreadmillAdController = {}

local SCREENS = { "UI_TreadmillAd", "UI_TreadmillAd_F2R" }
local MACHINE_ATTRIBUTE = "TrainingMachine"
local AD = Monetization.TreadmillAd
local localPlayer = Players.LocalPlayer

local net: any = nil
local available = false -- dernière réponse d'AdService : une pub peut être montrée
local checking = false
local waiting = false -- demande envoyée, réponse pas encore reçue
local closed = false -- CloseButton depuis la dernière montée sur le tapis
local ticking = false
local bound: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function live(): boolean
	return AD.Live == true and type(AD.Id) == "number" and AD.Id > 0 and not Monetization.PurchasesDisabled
end

local function onTreadmill(): boolean
	return localPlayer:GetAttribute(MACHINE_ATTRIBUTE) == "Treadmill"
end

local function boostLeft(): number
	local endsAt = localPlayer:GetAttribute(AD.Attribute)
	return if type(endsAt) == "number" then endsAt - Workspace:GetServerTimeNow() else 0
end

local function screen(): ScreenGui?
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil then
		return nil
	end
	for _, name in SCREENS do
		local gui = playerGui:FindFirstChild(name)
		if gui and gui:IsA("ScreenGui") then
			return gui
		end
	end
	return nil
end

local function isTouch(): boolean
	local ok, touch = pcall(function(): boolean
		local preferred = (UserInputService :: any).PreferredInput
		if preferred ~= nil then
			return preferred == (Enum :: any).PreferredInput.Touch
		end
		return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	end)
	return ok and touch == true
end

-- Controllers/UI/<name> (Motion, HudMask), nil sans lui (faux arbres des bancs).
local function uiModule(name: string): any
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild(name) else nil
	if module and module:IsA("ModuleScript") then
		local ok, result = pcall(require, module)
		if ok and type(result) == "table" then
			return result
		end
	end
	return nil
end

local function motion(): any
	return uiModule("Motion")
end

local OFFER_KEY = "TreadmillAd" -- Shared/AutoOffer.Order
local turnWatch = false

-- File commune : est-ce le tour de la carte ? Sinon, redemandé chaque seconde tant qu'elle pourrait se montrer.
local function hasTurn(wanted: boolean): boolean
	local gate = uiModule("OfferGate")
	if gate == nil or not gate.On() then
		return true
	end
	if not wanted then
		gate.Hide(OFFER_KEY)
		return false
	end
	local mine = gate.Mine(OFFER_KEY)
	if not mine and not gate.Busy() and gate.Turn(OFFER_KEY) then
		gate.Show(OFFER_KEY)
		mine = true
	end
	return mine
end

-- Cantin (17/12, carte vue hors du tapis juste après le tuto) : l'écran est caché par le masque du HUD (tuto, fenêtre,
-- poursuite), qui garde son Enabled d'avant et le remet au retrait. Éteindre un écran déjà éteint par le masque ne se voit
-- pas : il rendait « allumé » hors du tapis. L'écran s'écrit donc par HudMask.SetShown (masqué : seule l'intention est
-- gardée, rendue à la fin) et se lit par HudMask.IsShown ; sans HudMask, Enabled directement, comme avant.
local function setShown(gui: ScreenGui, on: boolean)
	local mask = uiModule("HudMask")
	if mask and type(mask.SetShown) == "function" then
		(mask.SetShown :: any)(gui, on)
	elseif gui.Enabled ~= on then
		gui.Enabled = on
	end
end

local function isShown(gui: ScreenGui): boolean
	local mask = uiModule("HudMask")
	if mask and type(mask.IsShown) == "function" then
		return (mask.IsShown :: any)(gui) == true
	end
	return gui.Enabled
end

-- a290 (L-270) : signal de clic de Controllers/UI/Motion.Activated, comme les autres écrans ; sans Motion, l'Activated de Roblox.
local function clicked(button: GuiButton): RBXScriptSignal
	local m = motion()
	if m and type(m.Activated) == "function" then
		return (m.Activated :: any)(button)
	end
	return button.Activated
end

-- Hors tactile : AdCard dans F2R_RailPC, à PcPosition et PcSize (attributs posés par Clément). Une fois par écran.
local function placeForPc(gui: ScreenGui)
	if isTouch() then
		return
	end
	local card = Find.path(gui, "AdCard")
	local rail = Find.path(gui, "F2R_RailPC")
	if card == nil or rail == nil or not card:IsA("GuiObject") or card.Parent == rail then
		return
	end
	local position = card:GetAttribute("PcPosition")
	local size = card:GetAttribute("PcSize")
	card.Parent = rail
	if typeof(position) == "UDim2" then
		card.Position = position
	end
	if typeof(size) == "UDim2" then
		card.Size = size
	end
end

local refresh: () -> () -- plus bas

-- Comme CloseButton (ButtonB : Config/Gamepad.Cards).
function TreadmillAdController.Close()
	closed = true
	refresh()
end

-- Pub disponible maintenant ? (une réponse ne vaut que pour une pub ; yield, dans sa propre tâche)
local function checkAvailability()
	if checking or not live() or not onTreadmill() then
		return
	end
	checking = true
	task.spawn(function()
		local ok, result = pcall(function(): any
			return (game:GetService("AdService") :: any):GetAdAvailabilityNowAsync((Enum :: any).AdFormat.RewardedVideo)
		end)
		checking = false
		available = ok and result ~= nil and (result :: any).AdAvailabilityResult == (Enum :: any).AdAvailabilityResult.IsAvailable
		refresh()
	end)
end

local function bind(gui: ScreenGui)
	if bound[gui] then
		return
	end
	bound[gui] = true
	placeForPc(gui)
	local button = Find.path(gui, "AdButton")
	if button and button:IsA("GuiButton") then
		clicked(button):Connect(function()
			if waiting or not available or net == nil or not onTreadmill() or boostLeft() > 0 then
				return
			end
			waiting = true
			available = false -- une réponse d'AdService ne vaut que pour une pub
			net.Client.TreadmillAdRequest:Fire()
			refresh()
		end)
	end
	local close = Find.path(gui, "CloseButton")
	if close and close:IsA("GuiButton") then
		clicked(close):Connect(TreadmillAdController.Close)
	end
end

refresh = function()
	local gui = screen()
	if gui == nil then
		hasTurn(false) -- écran parti : la place de la carte est rendue
		return
	end
	bind(gui)
	local left = boostLeft()
	local boosting = left > 0
	local offering = live() and onTreadmill() and not closed and not boosting and available and not waiting
	local show = (live() and onTreadmill() and not closed and boosting) or (hasTurn(offering) and offering)
	local gate = uiModule("OfferGate")
	if offering and not turnWatch and gate ~= nil and gate.On() then
		turnWatch = true
		task.delay(1, function()
			turnWatch = false
			refresh() -- son tour, ou sa place prise par une autre
		end)
	end
	local card = Find.path(gui, "AdCard")
	local m = if show and not isShown(gui) then motion() else nil
	setShown(gui, show)
	if m and type(m.Pop) == "function" and card and card:IsA("GuiObject") then
		-- Cantin (16/12) : petit « pop » quand la carte apparaît (le saut d'icône du bandeau Unlock, depuis plus petit).
		(m.Pop :: any)(card, 0.6, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out))
	end
	local button = Find.path(gui, "AdButton")
	if button and button:IsA("GuiObject") then
		button.Visible = not boosting
	end
	local timer = Find.path(gui, "Timer")
	if timer and timer:IsA("GuiObject") then
		timer.Visible = boosting
		if boosting and timer:IsA("TextLabel") then
			local whole = math.max(0, math.ceil(left))
			timer.Text = string.format("%d:%02d", whole // 60, whole % 60)
		end
	end
	if show and boosting and not ticking then
		-- Minuteur : une fois par seconde, seulement pendant un boost montré.
		ticking = true
		task.spawn(function()
			while boostLeft() > 0 and isShown(gui) do -- masqué : Timer tenu à jour pour le retrait du masque
				task.wait(1)
				refresh()
			end
			ticking = false
		end)
	end
end

function TreadmillAdController.Start()
	if not live() then
		return
	end
	local ok, result = pcall(function(): any
		local loaded = (require :: any)(Shared:WaitForChild("Net"):WaitForChild("Net"))
		return if loaded.Client.TreadmillAdRequest ~= nil then loaded else nil
	end)
	if not ok or type(result) ~= "table" then
		return
	end
	net = result
	net.Client.TreadmillAdResult:Connect(function(_result: string)
		waiting = false
		checkAvailability() -- pub vue ou non : nouvelle réponse d'AdService pour la suivante
		refresh()
	end)
	localPlayer:GetAttributeChangedSignal(MACHINE_ATTRIBUTE):Connect(function()
		if onTreadmill() then
			closed = false
			checkAvailability()
		else
			available = false
		end
		refresh()
	end)
	localPlayer:GetAttributeChangedSignal(AD.Attribute):Connect(function()
		if boostLeft() <= 0 then
			checkAvailability() -- boost fini : une autre pub peut être proposée
		end
		refresh()
	end)
	-- Écran remis à la réapparition (ResetOnSpawn) : l'état en cours y est remis.
	local playerGui = localPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(function(child: Instance)
		if table.find(SCREENS, child.Name) then
			refresh()
		end
	end)
	if onTreadmill() then
		checkAvailability()
	end
	refresh()
end

return TreadmillAdController
