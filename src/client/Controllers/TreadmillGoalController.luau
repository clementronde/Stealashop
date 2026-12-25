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
-- L-1016 (Clément 23/12, barre v8 ; docs/claude/notes/2026-12-23_valide_matin/barre_de_zone_v8.md), modèle qui a Panel.Current :
--   - Features.NextZoneBarV8 / …Dev : Panel.Current « 1.2K / » devant « 3K SPEED », la ligne réduite si elle déborde
--     (GoalRow.RowScale) ; Panel.Progress.PlayerHead (portrait du joueur, entre ses attributs MinX et MaxX) glisse avec la barre ;
--     Monuments.Zone<n> de la zone visée ; arrivée : Title « ZONE n », BandOpen, tête au bout ; échelle PC_SCALE_V8 sur PC.
--   - Features.NextZoneOffMatHidden / …Dev : hors du tapis, le cadre ne montre plus que l'arrivée (sans effet si NextZoneAlways
--     est coupé). Coupés ou ancien modèle : comme avant.
--
-- L-1005 (Clément 24/12, Features.ZoneGoalV9 / …Dev ; docs/claude/notes/2026-12-24_barre_zone_code.md), modèle à l'attribut Design =
-- "v9", avec NextZoneAlways et NextZoneBarV8 : toute la carte se remplit, aux couleurs de la zone (Theme de Monuments.Zone<n>), et
-- les « + » de Speed volent vers elle (UI/ZoneGoalFx). Son nombre et son remplissage montent à leur arrivée, avec le compteur Speed.
-- Zone atteinte : BandOpen.OpenFull « ZONE n UNLOCKED! » ; tout ouvert : « NEW ZONE: 2d 04h 12m » ou « NEW ZONE SOON ». Le cadre
-- grossit depuis son centre (AnchorPoint au milieu). Coupé ou modèle d'avant : `fx` reste nil, rien ne change.
--
-- API :
--   TreadmillGoalController.Credit(amount)               TreadmillRhythmController : gain accordé par le serveur (L-1005)
--   TreadmillGoalController.TakeGain(amount) -> boolean  un gain du rythme vole vers la barre ; false : à montrer comme avant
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
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))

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
-- L-1016 (NextZoneBarV8) : échelle sur PC de l'image validée ; glissement de la tête et de la barre (V0 : le temps d'un passage) ;
-- portrait raté : nouvel essai après FACE_RETRY s, deux fois plus à chaque échec, FACE_RETRY_MAX au plus.
local PC_SCALE_V8 = 1.57
local GLIDE = REFRESH
local FACE_RETRY, FACE_RETRY_MAX = 5, 60
-- L-1005 (ZoneGoalV9) : textes de la note de Clément.
local TEXT_V9 = { Unlocked = "ZONE %d UNLOCKED!", NewZone = "NEW ZONE: %s", Soon = "NEW ZONE SOON" }
local THEME, THEMED = "Theme", { "Panel.Progress.Fill.Art", "BandOpen.OpenBar.OpenArt" }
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

-- L-1016 : `root` (billboard ou cadre du HUD) est une barre v8 à remplir.
local function isV8(root: Instance): boolean
	return LiveFeatures.On("NextZoneBarV8") and Find.path(root, "Panel.Current") ~= nil
end

-- L-1057 (Features.MomentSounds, UI/MomentCues) : Tier_Up quand une zone s'ouvre à l'entraînement. Absent (bancs à liste de modules fixe) : comme avant.
local cues: any = (function(): any
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("MomentCues") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
local tierSaid: number? = nil -- rang de la zone déjà dite

local hud: Frame? = nil
local hudV8 = false -- NextZoneBarV8 quand le cadre a été copié : changé en route, le cadre est recopié du modèle
local hudShown = false
local hudTween: Tween? = nil
local hudRest = UDim2.new(0.5, 0, 0, HUD_TOP) -- sa place à l'écran, la dernière prise
-- L-1005 (ZoneGoalV9) : fx = ce qui bouge dans la barre version 2 (UI/ZoneGoalFx), nil sans elle ; need = vitesse de la zone visée, nil
-- quand le bandeau dit autre chose ; partied = rang de la zone déjà fêtée.
local fx: any = nil
local hudV9 = false
local need: number? = nil
local partied: number? = nil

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
	-- L-1045 (Features.TopBannerOrder) : la barre vient en dernier ; toute autre carte à sa place (le fourgon s'il est rallumé) la cache.
	local space = helper(ui, "TopSpace")
	if space and hud and space.OrderOn() and space.Taken(hud, hudRest, if fx then fx.Factor() else nil) ~= nil then
		return true
	end
	if yes("ChaseController", "IsChased") == true or yes("HeistController", "InHeist") == true then
		return true
	end
	if yes("HudController", "IsHeistTimerShown") == true or yes("TheftAlertController", "IsShown") == true then
		return true
	end
	local arrived = if LiveFeatures.On("TopNoOverlap") then yes("UiFeelController", "GetEscapeState") else nil -- ITEM SECURED (24/12)
	if type(arrived) == "table" and arrived.Active == true then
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
	local full = game:GetService("GuiService"):GetInsetArea(Enum.ScreenInsets.None)
	if kind == "Console" then
		-- 4 px, la valeur de la note sur console ; sans barre de Roblox au-dessus, la marge télé (L-980).
		local api = helper(script.Parent:FindFirstChild("UI"), "HudDevice")
		local margin: number = if api and api.TvMargin then (api :: any).TvMargin().Y else 0
		return math.max(HUD_TOP, full.Min.Y + margin)
	elseif kind == nil then
		return HUD_TOP
	end
	return full.Min.Y + 8
end

local fitGoal = 0 -- échelle visée par fitHud

-- Lot H : échelle du cadre (UIScale NextZoneScale), 1 sans elle.
local function hudScale(frame: Frame): number
	local scale = frame:FindFirstChild(HUD_SCALE)
	return if scale and scale:IsA("UIScale") then (scale :: UIScale).Scale else 1
end

local function hudAway(frame: Frame): UDim2
	if fx then -- ancré au milieu
		return UDim2.new(0.5, 0, 0, math.min(hudTop(), 0) - frame.Size.Y.Offset * fitGoal / 2 - HUD_TOP - 8)
	end
	return UDim2.new(0.5, 0, 0, math.min(hudTop(), 0) - (frame.Size.Y.Offset * hudScale(frame) + HUD_TOP + 8))
end

-- Lot H (SignsFix1612) : le cadre prend la largeur du bandeau UI_NextPurchase.Banner de Clément (mesurée, même caché) ;
-- coupé, sans bandeau ou sans taille : l'échelle est retirée (taille du modèle, comme avant).
-- L-977 : `factor` (SMALL hors du tapis, 1 sinon) multiplie cette taille ; le changement glisse si le cadre est à l'écran.
local function fitHud(frame: Frame, factor: number)
	local current = frame:FindFirstChild(HUD_SCALE)
	local kind = device()
	local pcScale: number = if fx then fx.Spec.PcScale else PC_SCALE_V8
	local k: number? = if kind == "Pc" and isV8(frame) then pcScale elseif kind then DEVICE_SCALE[kind] else nil
	if k == nil and fixOn() and frame.Size.X.Offset > 0 then
		local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
		local screen = if playerGui then playerGui:FindFirstChild(BANNER_SCREEN) else nil
		local banner = if screen then Find.path(screen, BANNER) else nil
		if banner and banner:IsA("GuiObject") and (banner :: GuiObject).AbsoluteSize.X > 0 then
			k = (banner :: GuiObject).AbsoluteSize.X / frame.Size.X.Offset
			if isV8(frame) then
				k = math.min(k :: number, pcScale) -- pose L-1005 pas faite : jamais plus que l'image validée
			end
		end
	end
	if factor ~= 1 and kind == nil then
		k = (k or 1) * factor
	end
	if fx then
		fitGoal = k or 1
		fx.SetBase(fitGoal)
		return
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

-- L-1005 : la barre version 2, si le modèle posé est le sien ; nil sinon.
local function shownSpeed(): number
	local shown = localPlayer:GetAttribute(SHOWN_SPEED)
	return if type(shown) == "number" and shown == shown then shown else 0
end

local function calm(): boolean
	local appear = helper(script.Parent:FindFirstChild("UI"), "Appear")
	return appear ~= nil and appear.Reduced() == true
end

local function writeValue(frame: Frame, value: number)
	local fill = Find.path(frame, "Panel.Progress.Fill")
	if need == nil then
		return -- « UNLOCKED! » ou « NEW ZONE »
	elseif fill and fill:IsA("GuiObject") then
		fill.Size = UDim2.new(math.clamp(value / need, 0, 1), 0, fill.Size.Y.Scale, fill.Size.Y.Offset)
	end
	setText(frame, "Panel.Current", Format.short(value) .. " /")
end

local function startFx(frame: Frame, screen: ScreenGui, asset: Instance): any
	local module = helper(script.Parent:FindFirstChild("UI"), "ZoneGoalFx")
	if module == nil or asset:GetAttribute("Design") ~= module.Spec.Design or not isV8(frame) then
		return nil
	end
	local fill = Find.path(frame, "Panel.Progress.Fill")
	local counter, gains = sibling("HudController", "HoldSpeed"), sibling("GainController", "PlayerPoint")
	local shatter = sibling("ShatterController", "IsLowEnd")
	return module.new({
		Frame = frame,
		Screen = screen,
		Speed = shownSpeed,
		Need = function(): number?
			return need
		end,
		Edge = function(): Vector2?
			if fill == nil or not fill:IsA("GuiObject") then
				return nil
			end
			return fill.AbsolutePosition + Vector2.new(fill.AbsoluteSize.X, fill.AbsoluteSize.Y / 2) - screen.AbsolutePosition
		end,
		Start = function(): Vector2?
			return if gains then gains.PlayerPoint() else nil
		end,
		Write = function(value: number)
			writeValue(frame, value)
		end,
		Hold = function(base: number): () -> ()
			return if counter then counter.HoldSpeed(base) else function() end
		end,
		Full = function()
			(TreadmillGoalController :: any).Refresh()
		end,
		Rest = function(amount: number)
			if gains then
				gains.RhythmPop(`+{Format.short(amount)}`, 0)
			end
		end,
		Calm = calm,
		Weak = function(): boolean
			return shatter ~= nil and shatter.IsLowEnd() == true
		end,
	})
end

local function ensureHud(): Frame?
	local current, v8 = hud, LiveFeatures.On("NextZoneBarV8")
	local v9 = v8 and always() and LiveFeatures.On("ZoneGoalV9")
	if current and current.Parent and hudV8 == v8 and hudV9 == v9 then
		return current
	elseif current then
		current:Destroy()
	end
	if fx then
		fx.Destroy()
		fx, need = nil, nil
	end
	hud, hudShown, hudV8, hudV9 = nil, false, v8, v9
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
	fx = if v9 then startFx(frame, screen, asset) else nil
	if fx then
		frame.AnchorPoint = Vector2.new(0.5, 0.5) -- elle grossit depuis son centre
	end
	return frame
end

local function slideHud(frame: Frame, goal: UDim2, time: number, direction: Enum.EasingDirection, after: (() -> ())?)
	local previous = hudTween
	if previous then
		previous:Cancel()
	end
	if direction == Enum.EasingDirection.Out then
		hudRest = goal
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

-- L-1030 : hauteur la plus petite sous la rangée des événements (attribut posé par EventTop/Under), nil sans elle.
local hudLow: number? = nil

local function showHud(frame: Frame)
	local value = localPlayer:GetAttribute("EventTopHudY")
	local low = if type(value) == "number" then value else nil
	if hudShown and low == hudLow then
		return
	end
	hudLow = low
	if not hudShown then
		hudShown = true
		frame.Position = hudAway(frame)
		frame.Visible = true
	end
	slideHud(frame, UDim2.new(0.5, 0, 0, math.max(hudTop(), low or -math.huge)), HUD_ENTER, Enum.EasingDirection.Out, nil)
end

local function hideHud()
	local frame = hud
	if frame == nil or not hudShown then
		return
	end
	hudShown = false
	if fx then
		fx.Cancel()
	end
	slideHud(frame, hudAway(frame), HUD_LEAVE, Enum.EasingDirection.In, function()
		frame.Visible = false
	end)
end

-- L-1045 : ce qui arrive en haut passe devant ; la barre s'en va tout de suite, sans remonter dessous, et redescend après.
local function onTopChange()
	local frame = hud
	if frame == nil or not frame.Visible or not blocked() then
		return
	end
	if hudTween then
		hudTween:Cancel()
		hudTween = nil
	end
	hudShown = false
	if fx then
		fx.Cancel()
	end
	frame.Visible = false
end

-- Textes et barre de l'objectif, dans le billboard ou dans le cadre du HUD (mêmes noms).
-- Lot H : texte de Clément dans Panel.Hint (« SPEED REQUIRED »), relevé avant la première écriture du code.
local hintTexts: { [Instance]: string } = setmetatable({}, { __mode = "k" }) :: any

-- L-1016 : portrait du joueur, demandé quand la barre se montre, gardé pour la partie ; nil tant qu'il n'est pas là.
local face: string? = nil
local faceLoading, faceNext, faceWait = false, 0, FACE_RETRY
local function playerFace(): string?
	if face == nil and not faceLoading and os.clock() >= faceNext then
		faceLoading = true
		task.spawn(function()
			local ok, image, ready = pcall(function(): (string, boolean)
				return Players:GetUserThumbnailAsync(localPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
			end)
			faceLoading = false
			if ok and ready == true and type(image) == "string" and image ~= "" then
				face = image
			else
				faceNext = os.clock() + faceWait
				faceWait = math.min(faceWait * 2, FACE_RETRY_MAX)
			end
		end)
	end
	return face
end

-- Barre remplie à `ratio` ; barre v8 : la tête la suit, et les deux glissent si le cadre est déjà à l'écran.
local function setBar(current: Instance, ratio: number, v8: boolean)
	local function move(object: GuiObject, property: string, goal: UDim2)
		if (object :: any)[property] == goal then
			return
		elseif v8 and hudShown and current == hud then
			TweenService:Create(object, TweenInfo.new(GLIDE, Enum.EasingStyle.Linear), { [property] = goal } :: any):Play()
		else
			(object :: any)[property] = goal
		end
	end
	local fill = Find.path(current, "Panel.Progress.Fill")
	if fill and fill:IsA("GuiObject") then
		move(fill, "Size", UDim2.new(ratio, 0, fill.Size.Y.Scale, fill.Size.Y.Offset))
	end
	local head = if v8 then Find.path(current, "Panel.Progress.PlayerHead") else nil
	if head and head:IsA("ImageLabel") then
		local low, high = head:GetAttribute("MinX"), head:GetAttribute("MaxX")
		local x = math.clamp(ratio, if type(low) == "number" then low else 0, if type(high) == "number" then high else 1)
		move(head, "Position", UDim2.new(x, 0, head.Position.Y.Scale, head.Position.Y.Offset))
		local image = playerFace()
		if image and head.Image ~= image then
			head.Image = image
		end
		setVisible(current, "Panel.Progress.PlayerHead", image ~= nil)
	end
end

-- Barre v8 : `speed` = vitesse du joueur devant la vitesse demandée, nil quand « OPEN! » couvre la barre ; `zone` = numéro de la
-- zone du monument, nil : aucun.
local function writeV8(current: Instance, speed: number?, zone: number?)
	if speed then
		setText(current, "Panel.Current", Format.short(speed) .. " /")
	end
	setVisible(current, "Panel.Current", speed ~= nil)
	setVisible(current, "Panel.Goal", speed ~= nil) -- sous « OPEN! » ; UI_HUD classe les ZIndex de tout l'écran, pas du modèle
	local monuments = Find.path(current, "Monuments")
	for _, monument in if monuments then monuments:GetChildren() else {} do
		if monument:IsA("GuiObject") then
			local visible = zone ~= nil and monument.Name == `Zone{zone}`
			if monument.Visible ~= visible then
				monument.Visible = visible
			end
		end
	end
end

-- Barre v8 à l'écran : la ligne « 899Qa / 900Qa SPEED » réduite à la largeur de GoalRow, mesurée à l'échelle 1 (note de Clément).
local function fitRow(current: Instance)
	local row = if isV8(current) then Find.path(current, "Panel.GoalRow") else nil
	local scale, list = Find.path(current, "Panel.GoalRow.RowScale"), if row then row:FindFirstChildOfClass("UIListLayout") else nil
	local parent = if row then row.Parent else nil
	if row == nil or not row:IsA("GuiObject") or scale == nil or not scale:IsA("UIScale") or list == nil or parent == nil or not parent:IsA("GuiObject") then
		return
	end
	if scale.Scale ~= 1 then
		scale.Scale = 1
	end
	local width, content = parent.AbsoluteSize.X * row.Size.X.Scale + row.Size.X.Offset, list.AbsoluteContentSize.X
	if width > 0 and content > width then
		scale.Scale = width / content
	end
end

-- L-1005 : couleurs de la zone `zone` ; `full` : le grand texte de BandOpen, seul, à la place du titre (nil : la barre qui se remplit).
local function writeV9(current: Instance, zone: number, full: string?)
	local alone = full ~= nil and Find.path(current, "BandOpen.OpenFull") ~= nil
	if full then
		setText(current, "BandOpen.OpenFull", full)
	end
	setVisible(current, "BandOpen.OpenFull", alone)
	setVisible(current, "BandOpen.OpenLabel", not alone)
	setVisible(current, "Title", not alone)
	local monument = Find.path(current, `Monuments.Zone{zone}`)
	local theme = if monument then monument:GetAttribute(THEME) else nil
	if typeof(theme) ~= "ColorSequence" then
		return
	end
	for _, path in THEMED do
		local art = Find.path(current, path)
		local gradient = if art then art:FindFirstChildOfClass("UIGradient") else nil
		if gradient and gradient.Color ~= theme then
			gradient.Color = theme
		end
	end
end

-- L-977 : « ZONE n OPEN », `rank` = rang de la zone qui vient de s'ouvrir.
local function writeOpen(current: Instance, rank: number)
	local zone = Zones[rank]
	local required = Format.short(zone.SpeedRequired)
	local v8 = isV8(current)
	setText(current, "Title", string.format(if v8 then TEXT_V74.Zone else TEXT_OPEN, zone.Index or rank))
	setVisible(current, "BandNext", false)
	setVisible(current, "BandOpen", true)
	setVisible(current, "Panel.Hint", false)
	setVisible(current, "Panel.Progress", true)
	setText(current, "Panel.Goal", string.format(TEXT.Speed, required))
	if fixOn() then
		setText(current, PROGRESS_LABEL, string.format(TEXT_V74.Ratio, required, required))
	end
	setBar(current, 1, v8 and fx == nil)
	if v8 then
		writeV8(current, nil, zone.Index or rank)
	end
	if fx then
		need = nil
		writeV9(current, zone.Index or rank, string.format(TEXT_V9.Unlocked, zone.Index or rank))
	end
end

local function writeGoal(current: Instance)
	local bar = if current == hud then fx else nil -- L-1005
	local speed = if bar then bar.View() else shownSpeed()
	local goal = TreadmillGoalController.Goal(zoneSpeeds(), speed)
	local hint = Find.path(current, "Panel.Hint")
	if hint and hint:IsA("TextLabel") and hintTexts[hint] == nil then
		hintTexts[hint] = (hint :: TextLabel).Text
	end
	-- Lot H (SignsFix1612) : panneau validé v7.4 (il a Panel.Progress.Label).
	local v74 = fixOn() and Find.path(current, PROGRESS_LABEL) ~= nil
	local zone = if goal.index then Zones[goal.index] else nil
	local v8 = isV8(current)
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
		if bar then
			need = nil
			setVisible(current, "Panel.Hint", false)
			writeV9(current, Zones[#Zones].Index, if result.countdown then string.format(TEXT_V9.NewZone, result.countdown) else TEXT_V9.Soon)
		end
	elseif bar then
		need = goal.speed
		setText(current, "Panel.Goal", Format.short(goal.speed :: number))
		speed = bar.Look(hudShown)
		writeValue(current :: Frame, speed)
		writeV9(current, if zone then zone.Index else goal.index or 0, nil)
	else
		setText(current, "Panel.Goal", string.format(TEXT.Speed, Format.short(goal.speed :: number)))
		setBar(current, goal.ratio, v8)
	end
	if v8 then
		writeV8(current, if goal.open then nil else speed, if zone then zone.Index else nil)
	end
end

-- L-1005 : barre version 2 à sa place et à l'écran ; `opened` : la zone à fêter, une seule fois.
local function showV9(frame: Frame, opened: number?)
	local low = localPlayer:GetAttribute("EventTopHudY")
	local top = math.max(hudTop(), if type(low) == "number" then low else -math.huge)
	local rest = UDim2.new(0.5, 0, 0, top + frame.Size.Y.Offset * fitGoal / 2)
	if not hudShown or rest ~= hudRest then
		if hudTween then
			hudTween:Cancel()
			hudTween = nil
		end
		hudRest = rest
		frame.Position = rest
	end
	if not hudShown then
		hudShown = true
		frame.Visible = true
		fx.Enter()
	end
	if opened ~= partied then
		partied = opened
		if opened then
			if fx.Busy() then
				fx.Cancel() -- vitesse venue d'ailleurs : ce qui volait s'efface
			end
			fx.Party()
		else
			fx.Enter() -- la zone d'après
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
	local goal = TreadmillGoalController.Goal(speeds, if not ready then 0 elseif fx then fx.View() else shown :: number)
	local rank = goal.index or #speeds + 1
	local onTreadmill = localPlayer:GetAttribute(MACHINE_ATTRIBUTE) == TREADMILL
	-- L-1016 (NextZoneOffMatHidden) : hors du tapis, seulement une arrivée à dire ; sinon caché, sans rien d'autre à lire.
	-- 24/12 : même sans consignes d'après le tuto (TutoAfterGuide) : Cantin ne veut plus qu'on conseille la zone 2 hors du tapis
	-- (« tu leur laisses faire leur vie »), et Clément veut cette barre sur le tapis seulement.
	local offMat = not onTreadmill and LiveFeatures.On("NextZoneOffMatHidden")
	local waited = fx ~= nil and hudShown and fx.Busy() -- L-1005 : descendu, les « + » en vol arrivent d'abord
	if offMat and not waited and (not ready or TreadmillGoalController.Opened(openState, rank, false, os.clock()) == nil) then
		partied = nil
		hideHud()
		return
	end
	-- Lot dix-minutes : une seule consigne à la fois ; « ZONE n OPEN » attend que celle à l'écran parte, puis passe avant elle.
	local guide = yes("TutorialV4Controller", "AfterState")
	local busy = blocked() or guide == "Shown"
	local opened: number? = nil
	if ready then -- avant la première vitesse du serveur : rien à comparer
		opened = TreadmillGoalController.Opened(openState, rank, not busy, os.clock())
	end
	if opened == nil then
		tierSaid = nil
	end
	busy = busy or (guide ~= nil and opened == nil)
	local place = TreadmillGoalController.Place(onTreadmill, busy, ready, goal.open and opened == nil)
	local frame = if place ~= "Hidden" then ensureHud() else nil
	if frame == nil then
		partied = if opened then partied else nil
		hideHud()
		return
	end
	if opened then
		if opened ~= tierSaid and onTreadmill and cues then
			cues.Play("Tier_Up") -- avec « ZONE n UNLOCKED! »
		end
		tierSaid = opened
		writeOpen(frame, opened)
	else
		writeGoal(frame)
	end
	fitHud(frame, if place == "Small" and not waited then SMALL else 1)
	if fx then
		showV9(frame, opened)
	else
		showHud(frame)
	end
	fitRow(frame)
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
			fitRow(frame)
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
	fitRow(current)
end

-- Un passage de mise à jour (bancs, et ZoneGoalFx quand la barre est pleine).
TreadmillGoalController.Refresh = refresh

-- L-1005 (ZoneGoalV9) : les gains du rythme du tapis (TreadmillRhythmController). Ils volent vers la barre tant qu'elle se remplit à
-- l'écran et que le joueur court ; sinon, ou effets réduits, ils se montrent comme avant.
local function takes(): boolean
	local frame = hud
	return fx ~= nil and frame ~= nil and frame.Parent ~= nil and hudShown and need ~= nil and openState.open == nil
		and localPlayer:GetAttribute(MACHINE_ATTRIBUTE) == TREADMILL and not calm()
end

function TreadmillGoalController.Credit(amount: number)
	if takes() then
		fx.Credit(amount)
	end
end

function TreadmillGoalController.TakeGain(amount: number): boolean
	if fx == nil then
		return false
	elseif takes() and fx.Take(amount) then
		return true
	end
	fx.Skip(amount)
	return false
end

function TreadmillGoalController.Start()
	local space = helper(script.Parent:FindFirstChild("UI"), "TopSpace")
	if space then
		task.spawn(space.OnChange, function() -- L-1045 ; après celui qui l'allume : sa place et son état sont écrits
			task.defer(onTopChange)
		end)
	end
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
