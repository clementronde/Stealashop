--!strict
-- LockTrapController (client ; Cantin, 17/12 ; Features.LockTrapGame / LockTrapGameDev ; réglages et textes : Config/LockTrap).
-- Compteur du mini-jeu du verrou. Le serveur décide tout (LockTrapService) : il pose sur le joueur local les attributs
-- LockTrap.StateAttribute (« Trapped », « Escape », « Hunt », « Escaping ») et LockTrap.EndsAtAttribute (heure serveur). Ce
-- contrôleur n'envoie rien et ne décide rien : il écrit la phrase et les secondes restantes.
--   Hunt (propriétaire)   « You have 15 s to hit the thieves in your shop! »   décompte en direct
--   Trapped (enfermé)     « Locked in! Escape in 15 s »                        décompte en direct
--   Escape (enfermé)      « Smash through a window to escape! »
--   Escaping (propriét.)  « They're escaping! »
--   Chase (propriétaire)  « Jump through a window to chase them! »  (Cantin 21/12, OwnerWindowExit : le serveur pose l'état)
-- Cantin 21/12 (Features.LockChase / …Dev, relu à chaque passage ; Config/LockTrap.Chase) : textes de l'intrus qui parlent de la
-- vitre, secondes en grand dans le repli, et HUD allégé (UI/HudMask, masque inverse : seulement les écrans listés) pendant le
-- décompte et HideAfter s après, puis tout est rendu. Coupé : rien de tout cela.
-- Où : l'écran de Clément s'il existe (PlayerGui/UI_LockTrap, TextLabel Message, TextLabel Timer facultatif ; le code n'écrit
-- que Enabled et ces deux textes), sinon une ligne de texte de repli (ScreenGui LockTrapV0, signalée par FallbackSignal),
-- sous l'emplacement des annonces du haut : elle ne passe pas par la file des annonces (UI/TopSlot) et ne la recouvre pas.
-- Sans état (ou interrupteur coupé : le serveur ne pose rien) : écran éteint, repli retiré.
--
-- L-1036 (Features.LockDuelIntro / …Dev) : l'écran de duel d'abord (LockDuelController), puis le compteur ; les secondes ne
-- dépassent jamais les 15 du piège (l'écran peut finir avant l'heure du serveur, effets réduits).
-- L-1050 (Clément 25/12, Features.RobbedCards ; accroches AlertPlate et SecondPlace, posées par TheftAlertController) : avec le
-- nouvel écran de l'alerte de vol, le propriétaire lit « 12s » dans UI_TheftAlert.Banner.TimerPlate.Timer (plaque montrée pendant
-- Hunt seulement), jamais ici. La ligne des autres états se met en haut, à la place 2, et descend sous ce qui y est déjà
-- (UI/TopSpace : sa propre boutique braquée, un événement). Sans cet écran, ou coupé : les accroches répondent nil, rien ne change.
--
-- API (client ; banc, barre de commande) :
--   LockTrapController.Covered() -> boolean                            point d'accroche : l'écran de duel passe d'abord (non par défaut)
--   LockTrapController.AlertPlate() -> GuiObject?                      point d'accroche : plaque du décompte dans l'alerte (nil par défaut)
--   LockTrapController.SecondPlace() -> number?                        point d'accroche : px de l'écran entier, haut de la place 2 (nil)
--   LockTrapController.Text(state, endsAt, now) -> (string?, string)   phrase (nil : rien à montrer) et texte de Timer
--   LockTrapController.Step()                                          un passage
--   LockTrapController.GetState() -> { Text: string?, Timer: string, Source: string }   Source : "UI_LockTrap", "V0" ou ""

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local LockTrap = require(Shared:WaitForChild("Config"):WaitForChild("LockTrap"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
-- F-048 : repli signalé en DEV (Shared/FallbackSignal) ; module absent (faux arbres des bancs) : rien.
local FallbackSignal: any = (function(): any
	local module = Shared:FindFirstChild("FallbackSignal")
	return if module then (require :: any)(module) else { On = function() return false end, Report = function() end, Withdraw = function() end }
end)()

local REFRESH = 0.2 -- s entre deux passages (les secondes affichées changent une fois par seconde)
local REFRESH_PLACE = 0.05 -- s, L-1050 (RobbedCards) : une ligne à l'écran, qui cède la place aux cartes qui arrivent
local STATES = LockTrap.States
local TEXTS = LockTrap.Texts
local CHASE = LockTrap.Chase
local MASK_KEY = "LockTrap"

local localPlayer = Players.LocalPlayer

local LockTrapController = {}

local fallbackLabel: TextLabel? = nil
local shownText: string? = nil
local shownTimer = ""
local shownSource = ""
local maskUntil = -math.huge -- heure serveur : fin du HUD allégé
local masked = false

-- L-1036 : remplacé par LockDuelController.
function LockTrapController.Covered(): boolean
	return false
end

-- L-1050 : remplacés par TheftAlertController.
function LockTrapController.AlertPlate(): GuiObject?
	return nil
end

function LockTrapController.SecondPlace(): number?
	return nil
end

function LockTrapController.Text(state: any, endsAt: any, now: number): (string?, string)
	local left = if type(endsAt) == "number" then math.max(math.ceil(endsAt - now), 0) else 0
	if LiveFeatures.On("LockDuelIntro") then
		left = math.min(left, LockTrap.Duration)
	end
	if LiveFeatures.On("LockChase") then
		if state == STATES.Trapped then
			return string.format(CHASE.Trapped, left), string.format(TEXTS.Timer, left)
		elseif state == STATES.Escape then
			return CHASE.Escape, ""
		end
	end
	if state == STATES.Hunt then
		return string.format(TEXTS.Hunt, left), string.format(TEXTS.Timer, left)
	elseif state == STATES.Trapped then
		return string.format(TEXTS.Trapped, left), string.format(TEXTS.Timer, left)
	elseif state == STATES.Escape then
		return TEXTS.Escape, ""
	elseif state == STATES.Escaping then
		return TEXTS.Escaping, ""
	elseif state == STATES.Chase then
		return TEXTS.Chase, ""
	end
	return nil, ""
end

-- HUD allégé (LockChase) : `state` est l'état du joueur local à l'heure serveur `now`.
local function mask(state: any, now: number)
	if state == STATES.Trapped or state == STATES.Hunt then
		maskUntil = now + CHASE.HideAfter
	end
	local want = state ~= nil and now < maskUntil and LiveFeatures.On("LockChase")
	if want == masked then
		return
	end
	masked = want
	-- Chargé au premier besoin : interrupteur coupé, HudMask n'est jamais touché par ce contrôleur.
	local HudMask = (require :: any)(script.Parent:WaitForChild("UI"):WaitForChild("HudMask"))
	if want then
		HudMask.Push(MASK_KEY, { HideScreens = CHASE.HideScreens, HideParts = { [CHASE.HudScreen] = CHASE.HideHud } })
	else
		HudMask.Pop(MASK_KEY)
	end
end

-- Repli de LockChase : les secondes en grand sous la phrase (retiré sans décompte).
local function bigTimer(message: TextLabel, timer: string)
	local gui = message.Parent :: Instance
	local label = gui:FindFirstChild(LockTrap.TimerName) :: TextLabel?
	if timer == "" or not LiveFeatures.On("LockChase") then
		if label ~= nil then
			label:Destroy()
		end
		return
	end
	if label == nil then
		local made = message:Clone()
		made.Name = LockTrap.TimerName
		made.Position = UDim2.fromScale(0.5, CHASE.TimerY)
		made.Size = UDim2.fromScale(LockTrap.FallbackWidth, CHASE.TimerHeight)
		made.Parent = gui
		label = made
	end
	if (label :: TextLabel).Text ~= timer then
		(label :: TextLabel).Text = timer
	end
end

local function removeFallback()
	local label = fallbackLabel
	fallbackLabel = nil
	local gui = if label then label.Parent else nil
	if gui then
		gui:Destroy()
	end
end

local function fallback(playerGui: Instance): TextLabel
	local label = fallbackLabel
	if label ~= nil and label.Parent ~= nil and (label.Parent :: Instance).Parent == playerGui then
		return label
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = LockTrap.FallbackScreen
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	local made = Instance.new("TextLabel")
	made.Name = LockTrap.MessageName
	made.AnchorPoint = Vector2.new(0.5, 0.5)
	made.Position = UDim2.fromScale(0.5, LockTrap.FallbackY)
	made.Size = UDim2.fromScale(LockTrap.FallbackWidth, LockTrap.FallbackHeight)
	made.BackgroundTransparency = 1
	made.TextScaled = true
	made.Font = Enum.Font.GothamBlack
	made.TextColor3 = Color3.new(1, 1, 1)
	made.TextStrokeTransparency = 0.3
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 12
	ratio.Parent = made
	made.Parent = gui
	gui.Parent = playerGui
	fallbackLabel = made
	return made
end

-- L-1050 (RobbedCards) : le décompte du propriétaire dans la plaque de l'alerte ; éteinte dans tout autre état.
local function paintPlate(plate: GuiObject, state: any, endsAt: any, now: number)
	local label = plate:FindFirstChild(LockTrap.TimerName, true)
	if state == STATES.Hunt and label and label:IsA("TextLabel") then
		local _, timer = LockTrapController.Text(state, endsAt, now)
		if label.Text ~= timer then
			label.Text = timer
		end
	end
	if plate.Visible ~= (state == STATES.Hunt) then
		plate.Visible = state == STATES.Hunt
	end
end

local homes: { [GuiObject]: UDim2? } = setmetatable({}, { __mode = "k" }) :: any -- place d'origine des lignes déplacées

-- L-1050 (RobbedCards, point 7) : `line` jamais sur une autre carte du haut (UI/TopSpace) ; `top` : partie de cette hauteur (px de
-- l'écran entier), sinon de sa place d'origine, comme tant qu'elle n'est pas mesurée (Clément l'a posée sous les cartes). Rend son
-- déplacement.
local function place(line: GuiObject, top: number?): UDim2
	local home: UDim2 = homes[line] or line.Position
	homes[line] = home
	local want = home
	if top and line.AbsoluteSize.Y > 0 then
		local origin: number = (line.Parent :: any).AbsolutePosition.Y
		want = UDim2.new(home.X.Scale, home.X.Offset, 0, top - origin + line.AnchorPoint.Y * line.AbsoluteSize.Y)
	end
	want = (require :: any)(script.Parent:WaitForChild("UI"):WaitForChild("TopSpace")).Below(line, want)
	if line.Position ~= want then
		line.Position = want
	end
	return want - home
end

function LockTrapController.Step()
	local playerGui = if localPlayer then localPlayer:FindFirstChildOfClass("PlayerGui") else nil
	if localPlayer == nil or playerGui == nil then
		return
	end
	local state, now = localPlayer:GetAttribute(LockTrap.StateAttribute), Workspace:GetServerTimeNow()
	local endsAt, plate = localPlayer:GetAttribute(LockTrap.EndsAtAttribute), LockTrapController.AlertPlate()
	if plate then
		paintPlate(plate, state, endsAt, now)
	end
	local covered = LockTrapController.Covered() or (plate ~= nil and state == STATES.Hunt)
	local text, timer = LockTrapController.Text(if covered then nil else state, endsAt, now)
	mask(state, now)
	local screen = playerGui:FindFirstChild(LockTrap.Screen)
	local message = if screen and screen:IsA("ScreenGui") then screen:FindFirstChild(LockTrap.MessageName, true) else nil
	local label: TextLabel? = if message and message:IsA("TextLabel") then message else nil
	shownText, shownTimer = text, timer
	if label ~= nil and screen ~= nil then
		-- Écran de Clément : Enabled et les deux textes, rien d'autre.
		if fallbackLabel ~= nil then
			removeFallback()
			FallbackSignal.Withdraw("LockTrap", `PlayerGui.{LockTrap.Screen}`)
		end
		shownSource = if text then LockTrap.Screen else ""
		local gui = screen :: ScreenGui
		if gui.Enabled ~= (text ~= nil) then
			gui.Enabled = text ~= nil
		end
		if text ~= nil then
			if label.Text ~= text then
				label.Text = text
			end
			local timerLabel = gui:FindFirstChild(LockTrap.TimerName, true)
			if timerLabel and timerLabel:IsA("TextLabel") and timerLabel.Text ~= timer then
				timerLabel.Text = timer
			end
			local banner = gui:FindFirstChild("Banner")
			if plate and banner and banner:IsA("GuiObject") then
				place(banner, LockTrapController.SecondPlace())
			end
		end
		return
	end
	if text == nil then
		shownSource = ""
		removeFallback()
		return
	end
	FallbackSignal.Report(
		"LockTrap",
		if screen then `écran incomplet : {LockTrap.MessageName} (TextLabel) manquant (ou pas un ScreenGui)` else "écran absent",
		`PlayerGui.{LockTrap.Screen}`
	)
	shownSource = "V0"
	local made = fallback(playerGui)
	if made.Text ~= text then
		made.Text = text
	end
	bigTimer(made, timer)
	if plate then
		local moved = place(made)
		local big = (made.Parent :: Instance):FindFirstChild(LockTrap.TimerName) :: TextLabel?
		if big then
			big.Position = UDim2.fromScale(0.5, CHASE.TimerY) + moved
		end
	end
end

function LockTrapController.GetState(): { Text: string?, Timer: string, Source: string }
	return { Text = shownText, Timer = shownTimer, Source = shownSource }
end

function LockTrapController.Start()
	while true do
		local ok, err = pcall(function()
			LockTrapController.Step()
		end)
		if not ok then
			warn(`[LockTrapController] {err}`)
		end
		task.wait(if shownText ~= nil and LockTrapController.AlertPlate() ~= nil then REFRESH_PLACE else REFRESH)
	end
end

return LockTrapController
