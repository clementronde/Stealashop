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
-- L-1036 (Clément 26/12, version A ; accord de Cantin 26/12 ; Features.LockChase) : écran « carte à droite », reconnu à son cadre
-- UI_LockTrap.Counter. Le voleur et le propriétaire y lisent les mêmes secondes, puis le texte de fin (attributs EscapeText et
-- EscapingText de Message) ; le propriétaire y voit aussi les têtes des voleurs (WantedController.Heads). Le cadre n'est jamais
-- déplacé. Il prend la place de RightRail : il reste le temps du HUD allégé (décompte et HideAfter s après), pas plus.
-- Pendant ce temps, l'alerte de vol et les affiches WANTED du propriétaire sont masquées (sirène, surbrillance des voleurs et batte ne
-- changent pas) ; elles reviennent, et la carte s'en va, dès qu'un voleur est dehors avec un objet (StolenOutside), ou à la fin. Les
-- annonces attendent la fin du décompte (Counting, lu par UI/TopSlot). Sans Counter, ou coupé : tout ce qui précède, inchangé.
--
-- L-1057 (Clément 26/12, Features.MomentSounds) : l'alarme Heist_Alarm au début du décompte, chez l'enfermé et chez le propriétaire
-- seulement, arrêtée avec le décompte (son en boucle permis, 10 s au plus). Avec l'écran de duel (LockDuelIntro) : ses propres sons.
--
-- API (client ; banc, barre de commande) :
--   LockTrapController.Covered() -> boolean                            point d'accroche : l'écran de duel passe d'abord (non par défaut)
--   LockTrapController.AlertPlate() -> GuiObject?                      point d'accroche : plaque du décompte dans l'alerte (nil par défaut)
--   LockTrapController.SecondPlace() -> number?                        point d'accroche : px de l'écran entier, haut de la place 2 (nil)
--   LockTrapController.StolenOutside() -> boolean                      point d'accroche : un voleur est dehors avec un objet (non)
--   LockTrapController.Counter() -> GuiObject?                         L-1036 : la carte à droite ; nil : écran d'avant, ou coupé
--   LockTrapController.Counting() -> boolean                           L-1036 : décompte en cours, sur la carte à droite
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

-- L-1057 (Shared/MomentSounds) ; absent (arbre d'un banc) : nil.
local moments: any = (function(): any
	local module = Shared:FindFirstChild("MomentSounds")
	return if module then (require :: any)(module) else nil
end)()

-- L-1057 : l'alarme de la boutique, qui se tait quand celle du verrou sonne. Absent (arbre d'un banc) : nil.
local shopAlarm: any = (function(): any
	local module = script.Parent:FindFirstChild("ShopAlarmController")
	return if module then (require :: any)(module) else nil
end)()

local REFRESH = 0.2 -- s entre deux passages (les secondes affichées changent une fois par seconde)
local REFRESH_PLACE = 0.05 -- s, L-1050 (RobbedCards) : une ligne à l'écran, qui cède la place aux cartes qui arrivent
local STATES = LockTrap.States
local TEXTS = LockTrap.Texts
local CHASE = LockTrap.Chase
local COUNTER = CHASE.Counter
local MASK_KEY = "LockTrap"
local ALERT_MASK_KEY = "LockTrapAlert" -- L-1036 : l'alerte de vol et les affiches du propriétaire

local localPlayer = Players.LocalPlayer

local LockTrapController = {}

local fallbackLabel: TextLabel? = nil
local shownText: string? = nil
local shownTimer = ""
local shownSource = ""
local maskUntil = -math.huge -- heure serveur : fin du HUD allégé
local masked = false
local alertMasked = false
local released = false -- L-1036 : un voleur est parti avec un objet : l'alerte est rendue jusqu'à la fin de cet état
local lastState: any = nil
local ALARM = "Heist_Alarm"
local alarm: Sound? = nil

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

function LockTrapController.StolenOutside(): boolean
	return false
end

function LockTrapController.Counter(): GuiObject?
	local playerGui = if localPlayer then localPlayer:FindFirstChildOfClass("PlayerGui") else nil
	local screen = if playerGui then playerGui:FindFirstChild(LockTrap.Screen) else nil
	local counter = if screen and screen:IsA("ScreenGui") then screen:FindFirstChild(COUNTER.Name) else nil
	return if counter and counter:IsA("GuiObject") and LiveFeatures.On("LockChase") then counter else nil
end

function LockTrapController.Counting(): boolean
	local state = if localPlayer then localPlayer:GetAttribute(LockTrap.StateAttribute) else nil
	return (state == STATES.Trapped or state == STATES.Hunt) and LockTrapController.Counter() ~= nil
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

-- HUD allégé (LockChase) : `state` est l'état du joueur local à l'heure serveur `now`. `counter` : carte à droite, qui reste aussi
-- HideAfter s quand l'état arrive sans décompte (verrou relancé sur un intrus déjà libre de sortir).
local function mask(state: any, now: number, counter: boolean)
	if state == STATES.Trapped or state == STATES.Hunt or (counter and state ~= nil and lastState == nil) then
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

-- L-1057 : appelée avant que lastState ne change.
local function soundAlarm(state: any)
	local counting = state == STATES.Trapped or state == STATES.Hunt
	if counting == (lastState == STATES.Trapped or lastState == STATES.Hunt) then
		return
	end
	local playing = alarm
	alarm = nil
	if playing then
		playing:Destroy()
	end
	if counting and moments and not LiveFeatures.On("LockDuelIntro") then
		alarm = moments.Play(ALARM)
		if alarm and shopAlarm then
			shopAlarm.Silence()
		end
	end
end

local function isOwner(state: any): boolean
	return state == STATES.Hunt or state == STATES.Escaping or state == STATES.Chase
end

-- L-1036 : l'alerte de vol et les affiches WANTED cachées (`want`) ou rendues. Also : UI_TheftAlert n'obéit qu'aux masques qui le
-- nomment (HeistFeel.NeverMask).
local function maskAlert(want: boolean)
	if want == alertMasked then
		return
	end
	alertMasked = want
	local HudMask = (require :: any)(script.Parent:WaitForChild("UI"):WaitForChild("HudMask"))
	if want then
		HudMask.Push(ALERT_MASK_KEY, { HideScreens = COUNTER.HideAlert, Also = COUNTER.HideAlert })
	else
		HudMask.Pop(ALERT_MASK_KEY)
	end
end

local function show(counter: GuiObject, name: string, on: boolean): GuiObject?
	local object = counter:FindFirstChild(name, true)
	if object and object:IsA("GuiObject") then
		if object.Visible ~= on then
			object.Visible = on
		end
		return object
	end
	return nil
end

-- L-1036 : la carte à droite. Rend le texte de fin (vide pendant le décompte).
local function paintCounter(counter: GuiObject, state: any, timer: string): string
	local owner = isOwner(state)
	local timerLabel, message = counter:FindFirstChild(LockTrap.TimerName, true), counter:FindFirstChild(LockTrap.MessageName, true)
	if timerLabel and timerLabel:IsA("TextLabel") then
		if timerLabel.Text ~= timer then
			timerLabel.Text = timer
		end
		local at = timerLabel:GetAttribute(if owner then "OwnerPosition" else "ThiefPosition")
		if typeof(at) == "UDim2" and timerLabel.Position ~= at then
			timerLabel.Position = at
		end
	end
	local text = ""
	if message and message:IsA("TextLabel") then
		if timer == "" then
			local own = message:GetAttribute(if owner then "EscapingText" else "EscapeText")
			text = if type(own) == "string" then own else (if owner then TEXTS.Escaping else CHASE.Escape)
		end
		if message.Text ~= text then
			message.Text = text
		end
	end
	show(counter, "Green", state == STATES.Escape)
	show(counter, "Red", state == STATES.Escaping or state == STATES.Chase)
	show(counter, "LockIcon", state == STATES.Trapped)
	local thieves = show(counter, "Thieves", owner)
	local wanted = script.Parent:FindFirstChild("WantedController")
	if thieves and owner and wanted then
		(require :: any)(wanted).Heads(thieves)
	end
	return text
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
	local counter = LockTrapController.Counter()
	mask(state, now, counter ~= nil)
	soundAlarm(state)
	lastState = state
	if not isOwner(state) or state == STATES.Hunt then
		released = false
	elseif LockTrapController.StolenOutside() then
		released = true
	end
	local aside = counter ~= nil and masked and not released
	maskAlert(aside and isOwner(state))
	local covered = LockTrapController.Covered()
		or (if counter then not aside else plate ~= nil and state == STATES.Hunt)
	local text, timer = LockTrapController.Text(if covered then nil else state, endsAt, now)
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
		if counter then
			if text ~= nil then
				shownText = paintCounter(counter, state, timer)
			end
			return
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
