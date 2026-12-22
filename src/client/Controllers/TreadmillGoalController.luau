--!strict
-- TreadmillGoalController (client ; L-770 partie 3 a, UI-013, Clément, validé par Cantin le 12/12 : « sur le tapis, la vitesse
-- à atteindre pour la zone suivante »). Interrupteur Features.TreadmillGoalBoard / TreadmillGoalBoardDev.
--
-- Copie le billboard modèle BB_TreadmillGoal de Clément (ReplicatedStorage/Assets/UI) sous PlayerGui, posé sur le Board du
-- panneau UpgradeSign du tapis de la boutique du joueur local (UpgradeController.GetTreadmillBoard), juste au-dessus ; le
-- bouton « ×N SPEED » de TreadmillTierButtonController est dessous. Taille et visuel : ceux du modèle, rien n'est changé.
-- Modèle absent : rien n'apparaît, un seul warn, pas de repli.
--
-- Noms écrits (anglais, aucune valeur dans l'UI de Clément) :
--   Title          « NEXT ZONE » ; toutes les zones ouvertes : « ALL ZONES OPEN »
--   Panel.Goal     « 3K SPEED » (Format.short de Zones[n].SpeedRequired, table 2 de Config/Economy comprise : Config/Zones
--                  la remplace déjà) ; toutes ouvertes : « NEW ZONE »
--   Panel.Progress.Fill.Size  X = ShownSpeed / SpeedRequired, entre 0 et 1 ; Panel.Progress caché si tout est ouvert
--   Panel.Hint     toutes ouvertes seulement : compte à rebours de Workspace.NextZoneUnix (NextZoneCountdown) ou « SOON »
--   BandNext / BandOpen (variante A, facultatifs) : un seul visible
-- Zone suivante = première zone dont SpeedRequired dépasse l'attribut ShownSpeed du joueur (StatsService).
--
-- L-905 (Clément 14/12, Features.NextZoneTreadmillOnly / …Dev ; règle : Shared/UnlockBannerRules.NextZoneMode) : allumé,
-- plus de billboard au-dessus du panneau du tapis. Le contenu de BB_TreadmillGoal (mêmes enfants, même taille en pixels,
-- rien de changé) est copié dans un cadre NextZoneGoal accroché au HUD (UI_HUD du PlayerGui, en haut au centre, HUD_TOP px
-- sous le haut de l'écran utile). Il descend du haut de l'écran (HUD_ENTER s) quand le joueur monte sur le tapis
-- (attribut TrainingMachine = "Treadmill", TrainingService), reste tant qu'il y est, remonte (HUD_LEAVE s) quand il en
-- descend. Mêmes textes que le billboard. HudController n'est pas touché ; sans UI_HUD : rien n'apparaît. Coupé : comme
-- avant, exactement.
--
-- Lot H du 16/12 (Features.SignsFix1612 / …Dev, lu à chaque passage ; Clément, L-935 point 12, L-929 point 6, L-932
-- point 3) : le panneau validé v7.4 (L-891 : Title « ZONE 2 », Panel.Hint « SPEED REQUIRED », Panel.Progress.Label
-- « 9.4K / 15K ») n'était écrit qu'à moitié : Panel.Progress.Label gardait les chiffres d'exemple (« 9.4K / 15K » à
-- 2 700 de vitesse), Title disait « NEXT ZONE », Panel.Hint était caché. Allumé, avec un modèle qui a Panel.Progress.Label
-- (sinon : comme avant) : Title « ZONE n » (n = zone suivante), Panel.Hint visible avec le texte de Clément (tout ouvert :
-- le compte à rebours, comme avant), Panel.Progress.Label « vitesse / requise » (Format.short de ShownSpeed et de
-- SpeedRequired). Sur le HUD (NextZoneTreadmillOnly), le cadre est mis à la largeur du bandeau UI_NextPurchase.Banner
-- (« aussi gros que BUY WEAPON et BUY TRAIL ») par un UIScale NextZoneScale (V0 : même largeur, hauteur à l'échelle) ;
-- sans bandeau mesurable : la taille du modèle, comme avant. Coupé : exactement comme avant.
--
-- L-977 point 2 (Cantin 22/12, Features.NextZoneAlways / …Dev, lu à chaque passage ; sans effet si NextZoneTreadmillOnly est
-- coupé) : l'objectif reste à l'écran hors du tapis aussi. Même cadre de Clément, même place ; sur le tapis à sa taille
-- d'avant, ailleurs SMALL fois plus petit. Caché (tapis compris) dès que le haut de l'écran sert à autre chose : voir
-- blocked(). Zone atteinte : « ZONE n OPEN » (BandOpen, barre pleine) pendant OPEN_TIME s de lecture, puis la zone suivante ;
-- atteinte pendant que le cadre est caché : annoncée à son retour. Tout ouvert : caché hors du tapis. Coupé : comme avant.
--
-- API :
--   TreadmillGoalController.Place(onTreadmill, blocked, ready, allOpen) -> "Hidden" | "Treadmill" | "Small"   (NextZoneAlways)
--   TreadmillGoalController.Opened(state, rank, shown, now) -> number?   rang de la zone à annoncer ouverte (nil : aucune) ;
--       rank = rang de la zone visée (nombre de zones + 1 : toutes ouvertes) ; `state` est gardé par l'appelant
--   TreadmillGoalController.Goal(speeds, shown) -> { open: boolean, speed: number?, ratio: number, index: number? }
--       speeds = SpeedRequired de chaque zone dans l'ordre ; open = aucune zone au-dessus de `shown` ; index = rang de la
--       zone suivante dans `speeds` (lot H).
--   TreadmillGoalController.Blocked() -> boolean   le haut de l'écran sert à autre chose, ou le joueur est occupé
--   TreadmillGoalController.Opening() -> boolean   « ZONE n OPEN » est à dire, ou à l'écran
--   TreadmillGoalController.Refresh()   un passage de mise à jour (bancs)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Features = require(Config:WaitForChild("Features")) :: any
local ProductIds = require(Config:WaitForChild("ProductIds")) :: any
local Zones = require(Config:WaitForChild("Zones")) :: any
local NextZone = require(Config:WaitForChild("NextZone")) :: any
local Format = require(Shared:WaitForChild("Format")) :: any
local Countdown = require(Shared:WaitForChild("NextZoneCountdown")) :: any
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find")) :: any
local Rules = require(Shared:WaitForChild("UnlockBannerRules")) -- L-905

local ASSET_NAME = "BB_TreadmillGoal"
-- L-905 (NextZoneTreadmillOnly) : cadre du HUD, V0 proposés (durées : celles du bandeau UI-018, L-891).
local HUD_SCREEN = "UI_HUD"
local HUD_NAME = "NextZoneGoal"
local HUD_TOP = 4
local HUD_ENTER = 0.35
local HUD_LEAVE = 0.25
local MACHINE_ATTRIBUTE = "TrainingMachine" -- TrainingService
local TREADMILL = "Treadmill"
local SHOWN_SPEED = "ShownSpeed"
local GAP = 0.3 -- studs entre le haut du Board et le bas du billboard
local MAX_DISTANCE = 80
local REFRESH = 0.25
local TEXT = { Next = "NEXT ZONE", AllOpen = "ALL ZONES OPEN", NewZone = "NEW ZONE", Speed = "%s SPEED", Soon = "SOON" }
-- Lot H (SignsFix1612) : panneau v7.4 (L-891).
local TEXT_V74 = { Zone = "ZONE %d", Ratio = "%s / %s" }
local PROGRESS_LABEL = "Panel.Progress.Label"
local HUD_SCALE = "NextZoneScale"
local BANNER_SCREEN = "UI_NextPurchase"
local BANNER = "Banner"
-- L-977 (NextZoneAlways), V0 : taille hors du tapis (fois la taille sur le tapis), durée de « ZONE n OPEN », changement de taille.
local SMALL = 0.7
local OPEN_TIME = 4
local RESIZE_TIME = 0.25
local TEXT_OPEN = "ZONE %d OPEN"
-- Écrans du haut de l'écran sans contrôleur à interroger (sondage, annonces façon chat et leur repli).
local TOP_SCREENS = { "UI_Wanted", "UI_Poll", "UI_Poll_F2R", "UI_AnnounceChat", "UI_AnnounceChat_Code" }

local TreadmillGoalController = {}

local localPlayer = Players.LocalPlayer
local gui: BillboardGui? = nil
local upgradeApi: any = nil
local warnedMissing = false

local function switchOn(): boolean
	return Features.TreadmillGoalBoard == true or (Features.TreadmillGoalBoardDev == true and ProductIds.IsDev == true)
end

-- Lot H : panneaux du 16/12.
local function fixOn(): boolean
	return Features.SignsFix1612 == true or (Features.SignsFix1612Dev == true and ProductIds.IsDev == true)
end

-- L-905 : objectif sur le HUD, seulement sur le tapis.
local function treadmillOnly(): boolean
	return Features.NextZoneTreadmillOnly == true or (Features.NextZoneTreadmillOnlyDev == true and ProductIds.IsDev == true)
end

-- L-977 : objectif du HUD hors du tapis aussi.
local function always(): boolean
	return Features.NextZoneAlways == true or (Features.NextZoneAlwaysDev == true and ProductIds.IsDev == true)
end

local hud: Frame? = nil
local hudShown = false
local hudTween: Tween? = nil

function TreadmillGoalController.Goal(speeds: { number }, shown: number): { open: boolean, speed: number?, ratio: number, index: number? }
	for index, required in speeds do
		if required > shown then
			return { open = false, speed = required, ratio = math.clamp(shown / required, 0, 1), index = index }
		end
	end
	return { open = true, speed = nil, ratio = 1, index = nil }
end

function TreadmillGoalController.Place(onTreadmill: boolean, blocked: boolean, ready: boolean, allOpen: boolean): string
	if blocked then
		return "Hidden"
	elseif onTreadmill then
		return "Treadmill"
	end
	return if ready and not allOpen then "Small" else "Hidden"
end

export type OpenState = { rank: number?, open: number?, untilAt: number? }

function TreadmillGoalController.Opened(state: OpenState, rank: number, shown: boolean, now: number): number?
	local last = state.rank
	state.rank = rank
	if last and rank > last then
		state.open, state.untilAt = rank - 1, nil -- plusieurs zones d'un coup : la plus haute
	elseif last and rank < last then
		state.open, state.untilAt = nil, nil -- vitesse redescendue (renaissance, trail retiré) : rien à fêter
	end
	if state.open and state.untilAt and now >= state.untilAt then
		state.open, state.untilAt = nil, nil
	end
	if state.open and shown and state.untilAt == nil then
		state.untilAt = now + OPEN_TIME
	end
	return state.open
end

local function zoneSpeeds(): { number }
	local list = {}
	for _, zone in Zones do
		table.insert(list, zone.SpeedRequired)
	end
	return list
end

local function sibling(name: string, field: string): any
	local module = script.Parent:FindFirstChild(name)
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" and type((result :: any)[field]) == "function" then result else nil
end

-- L-977 : le haut de l'écran sert à autre chose, ou le joueur est occupé (tuto, film ou crochetage d'une ouverture, braquage,
-- portage, fuite, mini-jeu du verrou, fenêtre ouverte, annonce, bandeau). Un module absent ne cache rien.
local function yes(name: string, field: string): any
	local api = sibling(name, field)
	if api == nil then
		return nil
	end
	local ok, result = pcall(api[field])
	return if ok then result else nil
end

local function helper(folder: Instance?, name: string): any
	local module = if folder then folder:FindFirstChild(name) else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end

local function blocked(): boolean
	local step = localPlayer:GetAttribute("TutorialStep")
	if type(step) == "number" and step > 0 then
		return true
	end
	if localPlayer:GetAttribute("Carrying") ~= nil or localPlayer:GetAttribute("RevealProtected") == true then
		return true
	end
	local lockTrap = helper(Config, "LockTrap")
	if lockTrap and type(lockTrap.StateAttribute) == "string" and localPlayer:GetAttribute(lockTrap.StateAttribute) ~= nil then
		return true
	end
	local ui = script.Parent:FindFirstChild("UI")
	local mask, slot = helper(ui, "HudMask"), helper(ui, "TopSlot")
	if (mask and mask.IsActive() == true) or (slot and slot.Busy() == true) then
		return true
	end
	if yes("ChaseController", "IsChased") == true or yes("HeistController", "InHeist") == true then
		return true
	end
	if yes("HudController", "IsHeistTimerShown") == true or yes("TheftAlertController", "IsShown") == true then
		return true
	end
	local zoneBanner, lockpick = yes("ZoneBannerController", "GetState"), yes("LockpickController", "GetState")
	if (type(zoneBanner) == "table" and zoneBanner.Shown == true) or (type(lockpick) == "table" and lockpick.Open == true) then
		return true
	end
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil then
		return true
	end
	for _, name in TOP_SCREENS do
		local screen = playerGui:FindFirstChild(name)
		if screen and screen:IsA("ScreenGui") and (screen :: ScreenGui).Enabled then
			return true
		end
	end
	local purchase = playerGui:FindFirstChild(BANNER_SCREEN)
	local banner = if purchase then Find.path(purchase, BANNER) else nil
	if purchase and purchase:IsA("ScreenGui") and (purchase :: ScreenGui).Enabled and banner and banner:IsA("GuiObject") and (banner :: GuiObject).Visible then
		return true
	end
	local windows = helper(Shared, "FreeGiftAutoOpen")
	return windows ~= nil and windows.OtherWindow(playerGui, nil) == true
end

-- Lot dix-minutes (22/12, Features.TutoAfterGuide) : lus par TutorialV4Controller, qui montre la consigne d'après le tuto à la même
-- place : ce qui bloque le haut de l'écran la bloque aussi, et « ZONE n OPEN » passe avant elle.
TreadmillGoalController.Blocked = blocked

local function board(): BasePart?
	upgradeApi = upgradeApi or sibling("UpgradeController", "GetTreadmillBoard")
	if upgradeApi == nil then
		return nil
	end
	local ok, found = pcall(upgradeApi.GetTreadmillBoard)
	local candidate: any = if ok then found else nil
	if typeof(candidate) == "Instance" and (candidate :: Instance):IsA("BasePart") then
		return candidate :: BasePart
	end
	return nil
end

local function ensureGui(): BillboardGui?
	local current = gui
	if current and current.Parent then
		return current
	end
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local asset = if assets then assets:FindFirstChild(ASSET_NAME, true) else nil
	if playerGui == nil or asset == nil or not asset:IsA("BillboardGui") then
		if playerGui and not warnedMissing then
			warnedMissing = true
			warn(`[TreadmillGoal] {ASSET_NAME} absent de ReplicatedStorage/Assets/UI : rien n'est affiché`)
		end
		return nil
	end
	local made = (asset :: BillboardGui):Clone()
	for _, descendant in made:GetDescendants() do
		if descendant:IsA("LuaSourceContainer") then
			descendant:Destroy() -- jamais de script dans l'UI ; par sûreté sur la copie
		end
	end
	made.ResetOnSpawn = false
	made.AlwaysOnTop = true
	made.MaxDistance = MAX_DISTANCE
	made.SizeOffset = Vector2.new(0, 0.5) -- le bas du billboard au point : au-dessus du panneau
	made.Enabled = false
	made.Parent = playerGui
	gui = made
	return made
end

local function setText(root: Instance, path: string, text: string)
	local label = Find.path(root, path)
	if label and label:IsA("TextLabel") and label.Text ~= text then
		label.Text = text
	end
end

local function setVisible(root: Instance, path: string, visible: boolean)
	local item = Find.path(root, path)
	if item and item:IsA("GuiObject") and item.Visible ~= visible then
		item.Visible = visible
	end
end

local function hide()
	local current = gui
	if current and current.Enabled then
		current.Enabled = false
	end
end

-- L-905 : le cadre du HUD, copie du contenu de BB_TreadmillGoal (taille en pixels du modèle), caché au-dessus de l'écran.
-- L-1005 point 5 (note du 22/12) : une fois la pose de Clément faite, taille par appareil et place dans la barre de Roblox.
local DEVICE_SCALE = { Phone = 1, Tablet = 1.2, Pc = 1.27, Console = 1.27 }
local function device(): string?
	local api = helper(script.Parent:FindFirstChild("UI"), "HudDevice")
	return if api and api.Ready() == true then api.Kind() else nil
end

local function hudTop(): number
	local kind = device()
	if kind == nil or kind == "Console" then
		return HUD_TOP -- 4 px, la valeur de la note sur console
	end
	return game:GetService("GuiService"):GetInsetArea(Enum.ScreenInsets.None).Min.Y + 8
end

-- Lot H : échelle du cadre (UIScale NextZoneScale), 1 sans elle.
local function hudScale(frame: Frame): number
	local scale = frame:FindFirstChild(HUD_SCALE)
	return if scale and scale:IsA("UIScale") then (scale :: UIScale).Scale else 1
end

local function hudAway(frame: Frame): UDim2
	return UDim2.new(0.5, 0, 0, math.min(hudTop(), 0) - (frame.Size.Y.Offset * hudScale(frame) + HUD_TOP + 8))
end

-- Lot H (SignsFix1612) : le cadre prend la largeur du bandeau UI_NextPurchase.Banner de Clément (mesurée, même caché) ;
-- coupé, sans bandeau ou sans taille : l'échelle est retirée (taille du modèle, comme avant).
-- L-977 : `factor` (SMALL hors du tapis, 1 sinon) multiplie cette taille ; le changement glisse si le cadre est à l'écran.
local fitGoal = 0
local function fitHud(frame: Frame, factor: number)
	local current = frame:FindFirstChild(HUD_SCALE)
	local kind = device()
	local k: number? = if kind then DEVICE_SCALE[kind] else nil
	if k == nil and fixOn() and frame.Size.X.Offset > 0 then
		local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
		local screen = if playerGui then playerGui:FindFirstChild(BANNER_SCREEN) else nil
		local banner = if screen then Find.path(screen, BANNER) else nil
		if banner and banner:IsA("GuiObject") and (banner :: GuiObject).AbsoluteSize.X > 0 then
			k = (banner :: GuiObject).AbsoluteSize.X / frame.Size.X.Offset
		end
	end
	if factor ~= 1 and kind == nil then
		k = (k or 1) * factor
	end
	if k == nil then
		if current then
			current:Destroy()
		end
		return
	end
	local scale: UIScale
	if current and current:IsA("UIScale") then
		scale = current :: UIScale
	else
		scale = Instance.new("UIScale")
		scale.Name = HUD_SCALE
		scale.Parent = frame
	end
	if always() and hudShown and frame == hud and fitGoal > 0 then
		if math.abs(fitGoal - k) > 0.001 then
			fitGoal = k
			TweenService:Create(scale, TweenInfo.new(RESIZE_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = k }):Play()
		end
		return
	end
	fitGoal = k
	if math.abs(scale.Scale - k) > 0.001 then
		scale.Scale = k
	end
end

local function ensureHud(): Frame?
	local current = hud
	if current and current.Parent then
		return current
	end
	hud, hudShown = nil, false
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local screen = if playerGui then playerGui:FindFirstChild(HUD_SCREEN) else nil
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local asset = if assets then assets:FindFirstChild(ASSET_NAME, true) else nil
	if screen == nil or not screen:IsA("ScreenGui") or asset == nil or not asset:IsA("BillboardGui") then
		if playerGui and not warnedMissing then
			warnedMissing = true
			warn(`[TreadmillGoal] {HUD_SCREEN} ou {ASSET_NAME} absent : objectif du HUD pas affiché`)
		end
		return nil
	end
	local size = (asset :: BillboardGui).Size
	local frame = Instance.new("Frame")
	frame.Name = HUD_NAME
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Size = UDim2.fromOffset(size.X.Offset, size.Y.Offset) -- taille du modèle de Clément (pixels)
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Visible = false
	frame.Position = hudAway(frame)
	for _, child in (asset :: BillboardGui):GetChildren() do
		if not child:IsA("LuaSourceContainer") then
			local copy = child:Clone()
			for _, descendant in copy:GetDescendants() do
				if descendant:IsA("LuaSourceContainer") then
					descendant:Destroy() -- jamais de script dans l'UI
				end
			end
			copy.Parent = frame
		end
	end
	frame.Parent = screen
	hud = frame
	return frame
end

local function slideHud(frame: Frame, goal: UDim2, time: number, direction: Enum.EasingDirection, after: (() -> ())?)
	local previous = hudTween
	if previous then
		previous:Cancel()
	end
	local tween = TweenService:Create(frame, TweenInfo.new(time, Enum.EasingStyle.Quad, direction), { Position = goal })
	hudTween = tween
	tween.Completed:Connect(function(state: Enum.PlaybackState)
		if state == Enum.PlaybackState.Completed and hudTween == tween and after then
			after()
		end
	end)
	tween:Play()
end

local function showHud(frame: Frame)
	if hudShown then
		return
	end
	hudShown = true
	frame.Position = hudAway(frame)
	frame.Visible = true
	slideHud(frame, UDim2.new(0.5, 0, 0, hudTop()), HUD_ENTER, Enum.EasingDirection.Out, nil)
end

local function hideHud()
	local frame = hud
	if frame == nil or not hudShown then
		return
	end
	hudShown = false
	slideHud(frame, hudAway(frame), HUD_LEAVE, Enum.EasingDirection.In, function()
		frame.Visible = false
	end)
end

-- Textes et barre de l'objectif, dans le billboard ou dans le cadre du HUD (mêmes noms).
-- Lot H : texte de Clément dans Panel.Hint (« SPEED REQUIRED »), relevé avant la première écriture du code.
local hintTexts: { [Instance]: string } = setmetatable({}, { __mode = "k" }) :: any

-- L-977 : « ZONE n OPEN », `rank` = rang de la zone qui vient de s'ouvrir.
local function writeOpen(current: Instance, rank: number)
	local zone = Zones[rank]
	local required = Format.short(zone.SpeedRequired)
	setText(current, "Title", string.format(TEXT_OPEN, zone.Index or rank))
	setVisible(current, "BandNext", false)
	setVisible(current, "BandOpen", true)
	setVisible(current, "Panel.Hint", false)
	setVisible(current, "Panel.Progress", true)
	setText(current, "Panel.Goal", string.format(TEXT.Speed, required))
	if fixOn() then
		setText(current, PROGRESS_LABEL, string.format(TEXT_V74.Ratio, required, required))
	end
	local fill = Find.path(current, "Panel.Progress.Fill")
	if fill and fill:IsA("GuiObject") then
		fill.Size = UDim2.new(1, 0, fill.Size.Y.Scale, fill.Size.Y.Offset)
	end
end

local function writeGoal(current: Instance)
	local shown = localPlayer:GetAttribute(SHOWN_SPEED)
	local speed = if type(shown) == "number" and shown == shown then shown else 0
	local goal = TreadmillGoalController.Goal(zoneSpeeds(), speed)
	local hint = Find.path(current, "Panel.Hint")
	if hint and hint:IsA("TextLabel") and hintTexts[hint] == nil then
		hintTexts[hint] = (hint :: TextLabel).Text
	end
	-- Lot H (SignsFix1612) : panneau validé v7.4 (il a Panel.Progress.Label).
	local v74 = fixOn() and Find.path(current, PROGRESS_LABEL) ~= nil
	local zone = if goal.index then Zones[goal.index] else nil
	setText(current, "Title", if goal.open then TEXT.AllOpen elseif v74 then string.format(TEXT_V74.Zone, if zone then zone.Index else goal.index or 0) else TEXT.Next)
	setVisible(current, "BandNext", not goal.open)
	setVisible(current, "BandOpen", goal.open)
	setVisible(current, "Panel.Progress", not goal.open)
	setVisible(current, "Panel.Hint", goal.open or v74)
	if v74 and not goal.open then
		setText(current, "Panel.Hint", if hint and hintTexts[hint] then hintTexts[hint] else "")
		setText(current, PROGRESS_LABEL, string.format(TEXT_V74.Ratio, Format.short(speed), Format.short(goal.speed :: number)))
	end
	if goal.open then
		setText(current, "Panel.Goal", TEXT.NewZone)
		local unix = Workspace:GetAttribute(NextZone.UnixAttribute)
		local result = Countdown.Compute(if type(unix) == "number" then unix else 0, Workspace:GetServerTimeNow(), NextZone.DaySeconds)
		setText(current, "Panel.Hint", if result.soon then TEXT.Soon else (result.countdown or TEXT.Soon))
	else
		setText(current, "Panel.Goal", string.format(TEXT.Speed, Format.short(goal.speed :: number)))
		local fill = Find.path(current, "Panel.Progress.Fill")
		if fill and fill:IsA("GuiObject") then
			local size = UDim2.new(goal.ratio, 0, fill.Size.Y.Scale, fill.Size.Y.Offset)
			if fill.Size ~= size then
				fill.Size = size
			end
		end
	end
end

-- L-977 : place et contenu du cadre du HUD, allumé partout (NextZoneAlways).
local openState: OpenState = {}
function TreadmillGoalController.Opening(): boolean
	return openState.open ~= nil
end

local function refreshAlways()
	hide()
	local shown = localPlayer:GetAttribute(SHOWN_SPEED)
	local ready = type(shown) == "number" and shown == shown
	local speeds = zoneSpeeds()
	local goal = TreadmillGoalController.Goal(speeds, if ready then shown :: number else 0)
	-- Lot dix-minutes : une seule consigne à la fois ; « ZONE n OPEN » attend que celle à l'écran parte, puis passe avant elle.
	local guide = yes("TutorialV4Controller", "AfterState")
	local busy = blocked() or guide == "Shown"
	local opened: number? = nil
	if ready then -- avant la première vitesse du serveur : rien à comparer
		opened = TreadmillGoalController.Opened(openState, goal.index or #speeds + 1, not busy, os.clock())
	end
	local onTreadmill = localPlayer:GetAttribute(MACHINE_ATTRIBUTE) == TREADMILL
	busy = busy or (guide ~= nil and opened == nil)
	local place = TreadmillGoalController.Place(onTreadmill, busy, ready, goal.open and opened == nil)
	local frame = if place ~= "Hidden" then ensureHud() else nil
	if frame == nil then
		hideHud()
		return
	end
	if opened then
		writeOpen(frame, opened)
	else
		writeGoal(frame)
	end
	fitHud(frame, if place == "Small" then SMALL else 1)
	showHud(frame)
end

local function refresh()
	local on = switchOn()
	local hudMode = on and treadmillOnly() -- L-905
	if hudMode and always() then
		refreshAlways()
		return
	end
	local adornee = if on and not hudMode then board() else nil
	local mode = Rules.NextZoneMode(on, hudMode, localPlayer:GetAttribute(MACHINE_ATTRIBUTE), adornee ~= nil)
	if mode ~= "Hud" then
		hideHud()
	end
	if mode == "Hud" then
		hide() -- plus de billboard au-dessus du panneau du tapis
		local frame = ensureHud()
		if frame then
			writeGoal(frame)
			fitHud(frame, 1) -- lot H
			showHud(frame)
		end
		return
	end
	if mode ~= "Billboard" or adornee == nil then
		hide()
		return
	end
	local current = ensureGui()
	if current == nil then
		return
	end
	writeGoal(current)
	local halfY =(math.abs(adornee.CFrame.RightVector.Y) * adornee.Size.X + math.abs(adornee.CFrame.UpVector.Y) * adornee.Size.Y + math.abs(adornee.CFrame.LookVector.Y) * adornee.Size.Z) / 2
	local offset = Vector3.new(0, halfY + GAP, 0)
	if current.Adornee ~= adornee then
		current.Adornee = adornee
	end
	if current.StudsOffsetWorldSpace ~= offset then
		current.StudsOffsetWorldSpace = offset
	end
	if not current.Enabled then
		current.Enabled = true
	end
end

-- Un passage de mise à jour (bancs).
TreadmillGoalController.Refresh = refresh

function TreadmillGoalController.Start()
	task.spawn(function()
		while true do
			local ok, err = pcall(refresh :: any)
			if not ok then
				warn(`[TreadmillGoal] {err}`)
				task.wait(5)
			end
			task.wait(REFRESH)
		end
	end)
end

return TreadmillGoalController
