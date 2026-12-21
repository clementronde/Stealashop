--!strict
-- LockpickController (L-604, Features.Lockpick / LockpickDev ; client) : crochetage du cadenas d'un objet posé sous antivol.
-- Règle : Shared/Lockpick ; valeurs : Config/Lockpick ; le serveur (LockpickService) tire les zones et juge chaque appui.
--
-- Rôle :
--   - sur chaque objet À SOI posé au sol (tag de code FloorItem, attributs OwnerUserId, ItemUid, UnlockAt d'UnboxService)
--     dont l'antivol court : une invite « Pick Lock » (touche Config/Lockpick.PromptKey ; au doigt, l'invite se touche) →
--     LockpickStart(itemUid). Retirée à la fin de l'antivol, interrupteur coupé ou pendant une partie.
--   - LockpickRound("Step", …) : écran UI_Lockpick de Clément (facultatif ; absent ou incomplet, une version grise
--     construite ici aux mêmes noms) : Dial.Needle tourne (Shared/Lockpick.AngleAt, heure serveur), Dial.Zone est tournée
--     sur le centre de la zone, StepLabel « 1/3 ». Appui : E, ButtonX (manette) ou PressButton (au moins 44 px de haut)
--     → LockpickPress(étape, heure serveur), une seule fois par étape. Pendant la partie, les invites du jeu sont coupées
--     (ProximityPromptService.Enabled) pour que E ne déclenche rien d'autre ; rendues à la fermeture.
--   - "Picked" / "Fail" : ResultLabel (sinon une notification) pendant Config/Lockpick.ResultHold s, puis l'écran se ferme.
-- Aucune règle de jeu ici : le serveur décide.
--
-- L-604, suite (décision de Clément du 07/12 ; Features.LockpickOnOpen / LockpickOnOpenDev ; Config/Lockpick.OnOpen) : le
-- crochetage se joue PENDANT l'ouverture d'un colis de rayon de magasin PNJ. Allumé :
--   - plus aucune invite « Pick Lock » sur les objets sous antivol (le serveur les refuse aussi, LockpickService) ;
--   - la même roue et les mêmes remotes servent à la série de tests de l'ouverture (serveur : Reveal/OpenPick) :
--     LockpickRound("Step", …) à chaque test (StepLabel « 2/4 » ; ResultLabel = le bonus gagné, « +1.5 LUCK », envoyé par
--     le serveur), "Picked" (dernier test réussi) ou "Fail" (test raté ou trop lent : la série s'arrête) ; le résultat
--     reste OnOpen.ResultHold s, par-dessus la cinématique qui continue. Sons existants : OnOpen.HitSound à chaque test
--     réussi, OnOpen.FailSound à l'échec ;
--   - l'écran reste visible sous les masques du HUD (cinématique, poursuite) : HudMask.SetSpare tant qu'il est ouvert ;
--   - version grise du code seulement : roue, bouton et textes posés en bas de l'écran (le colis et le compteur « ×N
--     LUCK » de la scène restent visibles au milieu) et arc de la zone redessiné à la largeur du test (OnOpen.WindowDegrees
--     peut être une liste). L'écran de Clément garde sa mise en page et son arc (largeur fixe).
--   - L-912 (Cantin 15/12) : l'aiguille change de sens à chaque test réussi (Shared/Lockpick.Dir, OnOpen.Reverse), un
--     tour sans appui fait échouer le test (OnOpen.MaxTurns = 1, jugé par le serveur), la zone rétrécit (OnOpen.
--     WindowDegrees en liste ; sur l'écran de Clément, un test plus étroit que son image de 46° est tracé par le code,
--     drawArc) ; ResultLabel dit le gain à l'échelle de la zone (« +1.5M LUCK », texte du serveur, juste visuel).
--     Cas limite : LockpickOnOpenDev coupé en direct PENDANT une série : la roue lit les réglages de l'antivol (toujours
--     horaire) alors que le serveur finit la série avec Reverse ; les tests pairs restants se dessinent à l'envers.
--     Rien n'est donné à tort (le serveur juge) ; on ne coupe pas l'interrupteur au milieu d'une série.
-- Le compteur « ×N LUCK » qui monte à chaque test réussi est celui de la scène (RevealController, remote RevealPick).
-- Lot A, passe A0 (L-935 point 1, Clément 16/12 ; Features.UnboxV22Fixes, Shared/Lockpick.FixesOn) : LockpickRound("Retry",
-- …) = test raté ou trop lent, la série continue (Reveal/OpenPick) : « Missed! » ou « Too slow! » en rouge, son et
-- secousse du raté d'aujourd'hui, puis le test suivant comme un "Step" (la roue reste ouverte) ; teinte de la série selon
-- les réussites d'affilée. Coupé : "Retry" n'est jamais envoyé, tout exactement comme avant.
--
-- Cantin 21/12 (Features.LockpickSnap ; « on appuie sur E et l'aiguille continue de partir ») : l'aiguille ne s'arrêtait qu'à la
-- réponse du serveur, l'heure envoyée n'était pas celle de l'image vue, et au doigt l'appui partait au relâché. Allumé :
--   - à l'appui, l'aiguille reste à l'angle de la dernière image dessinée, et c'est l'heure de cette image qui part ;
--   - au doigt et à la souris, l'appui compte dès qu'on touche le bouton (InputBegan) ;
--   - un test démarre chez le joueur quand il le reçoit, à l'angle où l'aiguille est figée (Shared/Lockpick.StartOf, ShiftOf) ;
--     son heure est décalée d'autant, le serveur la borne ;
--   - sans appui, l'aiguille s'arrête à la limite du test ; un appui à moins de PressGuard s du départ est ignoré.

local CollectionService = game:GetService("CollectionService")
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Settings = require(Config:WaitForChild("Lockpick"))
local Unbox = require(Config:WaitForChild("Unbox"))
local Rule = require(Shared:WaitForChild("Lockpick"))
local Motion = require(script.Parent:WaitForChild("UI"):WaitForChild("Motion")) -- boutons des écrans (règle a290)
local HudMask = require(script.Parent:WaitForChild("UI"):WaitForChild("HudMask")) -- L-604, suite : la roue reste sous les masques
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
-- F-048 : repli signalé en DEV, rattachement tardif (Shared/FallbackSignal) ; module absent (faux arbres des bancs) : rien.
local FallbackSignal: any = (function(): any
	local module = Shared:FindFirstChild("FallbackSignal")
	return if module then (require :: any)(module) else { On = function() return false end, Report = function() end, Withdraw = function() end }
end)()

-- Notification locale (NotifyController.Show), chargée si elle est là.
local NotifyApi: any = (function(): any
	local module = script.Parent:FindFirstChild("NotifyController")
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" and type((result :: any).Show) == "function" then result else nil
end)()

-- L-745 / L-749 (Features.LockpickSkin) : habillage de l'écran de Clément (UI/LockpickSkin), chargé s'il est là.
local Skin: any = (function(): any
	local folder = script.Parent:FindFirstChild("UI")
	local module = if folder then folder:FindFirstChild("LockpickSkin") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

-- L-953 suite QTE (Clément 17/12, V29-QTE/Raccord.md ; Features.UnboxV29Qte / UnboxV29QteDev, avec UnboxV29) : CadranPC de
-- Clément (ShelfOpen/V29/CadranPC, importé tel quel) : au clavier, pendant le crochetage de l'ouverture, la roue de son
-- écran est plus petite et à droite (PRESS E compris) ; au tactile, à la manette et à la fermeture, sa géométrie d'avant.
-- Absent (arbre d'un banc) : nil, rien ne change.
local CadranPC: any = (function(): any
	local folder = script.Parent:FindFirstChild("ShelfOpen")
	local sub = if folder then folder:FindFirstChild("V29") else nil
	local module = if sub then sub:FindFirstChild("CadranPC") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "function" then result else nil
end)()

local FEATURE = "Lockpick"
local OPEN_FEATURE = "LockpickOnOpen" -- L-604, suite : crochetage pendant l'ouverture d'un colis (Config/Lockpick.OnOpen)
local OPEN = Settings.OnOpen
local SPARE_KEY = "Lockpick" -- HudMask.SetSpare : l'écran de la roue reste visible sous les masques du HUD
local ZONE_DOT_FORMAT = "Dot_%02d" -- points de l'arc de la version grise
local ZONE_DOTS = 7
local FLOOR_ITEM_TAG = "FloorItem"
local OWNER_ATTRIBUTE = "OwnerUserId"
local ITEM_UID_ATTRIBUTE = "ItemUid"
local UNLOCK_AT_ATTRIBUTE = "UnlockAt"
local PROMPT_NAME = "LockpickPrompt"
local PROMPT_POINT = "PromptPoint" -- UnboxController : point de la boîte d'un gros objet (Shared/HugeItems)
local SCREEN_NAME = "UI_Lockpick"
local FALLBACK_NAME = "UI_LockpickFallback" -- écran de Clément présent mais incomplet
local ACTION = "LockpickPress"
local CODE_FALLBACK_ATTRIBUTE = "CodeFallback" -- posé sur la version grise construite ici
local TICK = 0.25
-- V0 proposé (L-604) : textes et couleurs de la version grise.
local HIT_TEXT = "NICE!"
local GOOD_COLOR = Color3.fromHex("5cff4a")
local BAD_COLOR = Color3.fromHex("ff4a4a")
local PRESS_TEXT_KEYS = "PRESS E"
local PRESS_TEXT_TOUCH = "TAP!"
local MIN_BUTTON_SIZE = Vector2.new(140, 56) -- au moins 44 px de haut sur téléphone
-- L-912 (Cantin 15/12) : arc de la zone tracé par le code sur l'écran de Clément quand le test est plus étroit que son
-- image (drawArc) : morceaux posés sur le milieu de son anneau (0,70 à 1,00 du rayon de Dial : 0,425 de sa taille).
local ARC_NAME = "CodeArc"
local ARC_SEGMENTS = 14
local ARC_RADIUS = 0.425
local ARC_THICKNESS = 0.12

type Round = {
	step: number,
	steps: number,
	origin: number,
	turn: number,
	pressed: boolean,
	seen: Seen?, -- 21/12 (LockpickSnap) : ce que le joueur voit de ce test ; nil : interrupteur coupé
}

type Seen = {
	startAt: number, -- heure serveur du départ de l'aiguille
	deadline: number,
	shift: number, -- s de retard de l'affichage chez ce joueur
	guard: number,
	shown: number?, -- heure (décalée) de la dernière image dessinée ; nil : aucune
}

type View = {
	screen: ScreenGui,
	needle: GuiObject,
	zone: GuiObject,
	button: GuiButton,
	stepLabel: TextLabel?,
	resultLabel: TextLabel?,
	connections: { RBXScriptConnection },
	touchWired: boolean?, -- 21/12 (LockpickSnap) : InputBegan du bouton branché
}

local LockpickController = {}

local localPlayer = Players.LocalPlayer
local net: any = nil
local prompts: { [Model]: ProximityPrompt } = {}
local view: View? = nil
local round: Round? = nil
local needleOrigin, needleTurn = 0, 0
local needleDir = 1 -- L-912 : sens de l'aiguille du test en cours (Shared/Lockpick.Dir : 1 horaire, −1 inverse)
local hiddenArt: { [GuiObject]: boolean } = {} -- L-912 : images de Dial.Zone cachées par drawArc, et leur Visible d'avant
local open = false
local generation = 0
local promptsWereEnabled: boolean? = nil
local renderConnection: RBXScriptConnection? = nil
local streak = 0 -- A0 (L-935, KeepGoing) : réussites d'affilée de la série (un test perdu la remet à 0 ; teinte dorée de la série)
local cadranRestore: (() -> ())? = nil -- L-953 suite QTE : rend la géométrie posée par CadranPC (nil : rien de posé)

-- L-604, suite : le crochetage de l'ouverture du colis est allumé (lu à chaque fois : LiveFeatures.Hot).
local function openFeatureOn(): boolean
	local ok, value = pcall(LiveFeatures.On, OPEN_FEATURE)
	return ok and value == true
end

-- L-745 / L-749 : habillage de l'écran allumé (Features.LockpickSkin, lu à chaque test).
local function skinOn(): boolean
	if Skin == nil then
		return false
	end
	local ok, value = pcall(Skin.On)
	return ok and value == true
end

-- L-953 suite QTE : candidat V29-QTE allumé (UnboxV29 et UnboxV29Qte, lus à chaque ouverture de la roue).
local function qteOn(): boolean
	local okFilm, film = pcall(LiveFeatures.On, "UnboxV29")
	local okQte, qte = pcall(LiveFeatures.On, "UnboxV29Qte")
	return okFilm and film == true and okQte and qte == true
end

-- Crochetage de l'objet sous antivol (invites « Pick Lock ») : coupé quand celui de l'ouverture du colis est allumé.
local function featureOn(): boolean
	local ok, value = pcall(LiveFeatures.On, FEATURE)
	return ok and value == true and not openFeatureOn()
end

local function promptService(): any
	local ok, service = pcall(function(): any
		return game:GetService("ProximityPromptService")
	end)
	return if ok then service else nil
end

-- Écran -------------------------------------------------------------------------------------------------------------

local function newFrame(name: string, parent: Instance): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BorderSizePixel = 0
	frame.Parent = parent
	return frame
end

local function roundCorners(frame: GuiObject)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = frame
end

-- Version grise (L-604), aux noms du contrat (Contract/UI : UI_Lockpick), en attendant celle de Clément.
local function buildFallback(name: string): ScreenGui
	local screen = Instance.new("ScreenGui")
	screen.Name = name
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.DisplayOrder = 30
	screen.Enabled = false
	screen:SetAttribute(CODE_FALLBACK_ATTRIBUTE, true)

	local dial = newFrame("Dial", screen)
	dial.AnchorPoint = Vector2.new(0.5, 0.5)
	dial.Position = UDim2.fromScale(0.5, 0.5)
	dial.Size = UDim2.fromScale(0.3, 0.3)
	dial.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
	dial.BackgroundTransparency = 0.15
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 1
	ratio.Parent = dial
	roundCorners(dial)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Color = Color3.fromRGB(190, 190, 190)
	stroke.Parent = dial

	-- Zone : un arc de points, dessiné vers le haut (le code tourne Zone).
	local zone = newFrame("Zone", dial)
	zone.Size = UDim2.fromScale(1, 1)
	zone.BackgroundTransparency = 1
	zone.ZIndex = 2
	local count = 7
	for i = 0, count - 1 do
		local theta = math.rad(-Settings.WindowDegrees / 2 + i * Settings.WindowDegrees / (count - 1))
		local dot = newFrame(string.format("Dot_%02d", i + 1), zone)
		dot.AnchorPoint = Vector2.new(0.5, 0.5)
		dot.Position = UDim2.fromScale(0.5 + 0.42 * math.sin(theta), 0.5 - 0.42 * math.cos(theta))
		dot.Size = UDim2.fromScale(0.1, 0.1)
		dot.BackgroundColor3 = Color3.fromRGB(210, 210, 210)
		dot.ZIndex = 2
		roundCorners(dot)
	end

	-- Aiguille : une barre du centre vers le haut (le code tourne Needle).
	local needle = newFrame("Needle", dial)
	needle.Size = UDim2.fromScale(1, 1)
	needle.BackgroundTransparency = 1
	needle.ZIndex = 3
	local bar = newFrame("Bar", needle)
	bar.AnchorPoint = Vector2.new(0.5, 1)
	bar.Position = UDim2.fromScale(0.5, 0.5)
	bar.Size = UDim2.fromScale(0.035, 0.47)
	bar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	bar.ZIndex = 3
	local hub = newFrame("Hub", dial)
	hub.AnchorPoint = Vector2.new(0.5, 0.5)
	hub.Position = UDim2.fromScale(0.5, 0.5)
	hub.Size = UDim2.fromScale(0.12, 0.12)
	hub.BackgroundColor3 = Color3.fromRGB(150, 150, 150)
	hub.ZIndex = 4
	roundCorners(hub)

	local function label(labelName: string, y: number): TextLabel
		local text = Instance.new("TextLabel")
		text.Name = labelName
		text.AnchorPoint = Vector2.new(0.5, 1)
		text.Position = UDim2.fromScale(0.5, y)
		text.Size = UDim2.fromScale(0.4, 0.05)
		text.BackgroundTransparency = 1
		text.TextScaled = true
		text.Font = Enum.Font.GothamBold
		text.TextColor3 = Color3.fromRGB(255, 255, 255)
		text.TextStrokeTransparency = 0.4
		text.Text = ""
		text.Parent = screen
		return text
	end
	label("StepLabel", 0.33)
	label("ResultLabel", 0.27)

	local button = Instance.new("TextButton")
	button.Name = "PressButton"
	button.AnchorPoint = Vector2.new(0.5, 0)
	button.Position = UDim2.fromScale(0.5, 0.68)
	button.Size = UDim2.fromScale(0.18, 0.09)
	button.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.TextScaled = true
	button.Font = Enum.Font.GothamBold
	button.AutoButtonColor = true
	button.Text = PRESS_TEXT_KEYS
	local size = Instance.new("UISizeConstraint")
	size.MinSize = MIN_BUTTON_SIZE
	size.Parent = button
	roundCorners(button)
	button.Parent = screen
	return screen
end

local function asLabel(instance: Instance?): TextLabel?
	return if instance and instance:IsA("TextLabel") then instance else nil
end

-- Version grise : les points de l'arc de la zone, posés sur ±`half` degrés autour du haut (le code tourne Zone). L-604,
-- suite : la largeur vient du serveur à chaque test (LockpickRound.half) ; à 23° : les places de buildFallback.
local function drawZone(zone: Instance, half: number)
	for i = 0, ZONE_DOTS - 1 do
		local dot = zone:FindFirstChild(string.format(ZONE_DOT_FORMAT, i + 1))
		if dot and dot:IsA("GuiObject") then
			local theta = math.rad(-half + i * 2 * half / (ZONE_DOTS - 1))
			dot.Position = UDim2.fromScale(0.5 + 0.42 * math.sin(theta), 0.5 - 0.42 * math.cos(theta))
		end
	end
end

-- L-912 (Cantin 15/12 : « plus on passe de lock, plus les boutons verts ils se rétrécissent ») : sur l'écran de Clément,
-- dont l'arc est une image de Settings.WindowDegrees (46°), un test d'une autre largeur est tracé par le code :
-- ARC_SEGMENTS morceaux posés en arc sur ±`half` degrés dans Dial.Zone (ils tournent avec elle), aux couleurs de
-- Dial.Zone.Fill (son UIGradient recopié, teinte de LockpickSkin comprise) ; ses images (Glow, Border, Fill) sont cachées
-- le temps de ce test. La zone jugée est celle tracée, plus la grâce (jamais tracée). Test de 46° : ses images, comme avant.
local function restoreArt(zone: Instance?)
	for art, visible in hiddenArt do
		art.Visible = visible
	end
	table.clear(hiddenArt)
	local arc = if zone then zone:FindFirstChild(ARC_NAME) else nil
	if arc then
		arc:Destroy()
	end
end

local function drawArc(zone: GuiObject, half: number)
	restoreArt(zone)
	if math.abs(half * 2 - Settings.WindowDegrees) < 0.5 then
		return
	end
	for _, child in zone:GetChildren() do
		if child:IsA("GuiObject") then
			hiddenArt[child] = child.Visible
			child.Visible = false
		end
	end
	local fill = zone:FindFirstChild("Fill")
	local gradient = if fill then fill:FindFirstChildOfClass("UIGradient") else nil
	local color = if fill and fill:IsA("ImageLabel") then fill.ImageColor3 else GOOD_COLOR
	local arc = Instance.new("Frame")
	arc.Name = ARC_NAME
	arc.Size = UDim2.fromScale(1, 1)
	arc.BackgroundTransparency = 1
	arc.ZIndex = zone.ZIndex
	local step = 2 * half / ARC_SEGMENTS
	local length = 2 * math.pi * ARC_RADIUS * step / 360 * 1.1 -- 10 % de recouvrement : pas de jour entre deux morceaux
	for i = 1, ARC_SEGMENTS do
		local theta = -half + (i - 0.5) * step
		local piece = Instance.new("Frame")
		piece.Name = string.format("Seg_%02d", i)
		piece.AnchorPoint = Vector2.new(0.5, 0.5)
		piece.Position = UDim2.fromScale(0.5 + ARC_RADIUS * math.sin(math.rad(theta)), 0.5 - ARC_RADIUS * math.cos(math.rad(theta)))
		piece.Size = UDim2.fromScale(length, ARC_THICKNESS)
		piece.Rotation = theta
		piece.BorderSizePixel = 0
		piece.BackgroundColor3 = if gradient then Color3.new(1, 1, 1) else color
		piece.ZIndex = if fill and fill:IsA("GuiObject") then fill.ZIndex else zone.ZIndex
		if gradient then
			gradient:Clone().Parent = piece
		end
		piece.Parent = arc
	end
	arc.Parent = zone
end

-- L-912 : l'arc tracé par le code reprend la couleur de Dial.Zone.Fill après une teinte de LockpickSkin (raté, série).
local function tintArc(zone: Instance)
	local arc = zone:FindFirstChild(ARC_NAME)
	local fill = zone:FindFirstChild("Fill")
	local gradient = if fill then fill:FindFirstChildOfClass("UIGradient") else nil
	if arc == nil or gradient == nil then
		return
	end
	for _, piece in arc:GetChildren() do
		local own = piece:FindFirstChildOfClass("UIGradient")
		if own then
			own.Color = gradient.Color
		end
	end
end

-- Version grise, L-604, suite : pendant l'ouverture d'un colis (`lower`), la roue va en bas de l'écran (le colis et le
-- compteur « ×N LUCK » de la scène restent visibles au milieu), le bouton à sa droite (écran large) ou dessous (écran
-- haut : téléphone en portrait), les deux textes au-dessus d'elle ; sinon la mise en page de buildFallback, au centre.
local function layoutFallback(screen: ScreenGui, lower: boolean)
	local dial = screen:FindFirstChild("Dial")
	local button = screen:FindFirstChild("PressButton")
	local step = screen:FindFirstChild("StepLabel")
	local result = screen:FindFirstChild("ResultLabel")
	if dial == nil or button == nil or step == nil or result == nil then
		return
	end
	if not (dial:IsA("GuiObject") and button:IsA("GuiObject") and step:IsA("GuiObject") and result:IsA("GuiObject")) then
		return
	end
	if not lower then
		dial.Position = UDim2.fromScale(0.5, 0.5)
		dial.Size = UDim2.fromScale(0.3, 0.3)
		step.Position = UDim2.fromScale(0.5, 0.33)
		result.Position = UDim2.fromScale(0.5, 0.27)
		button.AnchorPoint = Vector2.new(0.5, 0)
		button.Position = UDim2.fromScale(0.5, 0.68)
		return
	end
	local camera = Workspace.CurrentCamera
	local size = if camera then camera.ViewportSize else Vector2.new(16, 9)
	dial.Size = UDim2.fromScale(0.26, 0.26)
	if size.X >= size.Y then
		dial.Position = UDim2.fromScale(0.5, 0.74)
		step.Position = UDim2.fromScale(0.5, 0.6)
		result.Position = UDim2.fromScale(0.5, 0.55)
		button.AnchorPoint = Vector2.new(0, 0.5)
		button.Position = UDim2.fromScale(0.5 + 0.13 * size.Y / math.max(size.X, 1) + 0.03, 0.74)
	else
		dial.Position = UDim2.fromScale(0.5, 0.66)
		step.Position = UDim2.fromScale(0.5, 0.58)
		result.Position = UDim2.fromScale(0.5, 0.53)
		button.AnchorPoint = Vector2.new(0.5, 0)
		button.Position = UDim2.fromScale(0.5, 0.76)
	end
end

-- L-604, suite : l'écran de la roue reste entier sous les masques du HUD (cinématique d'ouverture, poursuite) tant
-- qu'il est ouvert (HudMask.SetSpare : tous ses éléments de premier rang, donc tout l'écran) ; nil : plus rien.
local function spare(screen: ScreenGui?)
	pcall(function()
		if screen == nil then
			HudMask.SetSpare(SPARE_KEY, nil)
			return
		end
		local names: { string } = {}
		for _, child in screen:GetChildren() do
			if child:IsA("GuiObject") then
				table.insert(names, child.Name)
			end
		end
		HudMask.SetSpare(SPARE_KEY, { [screen.Name] = names })
	end)
end

local incompleteWarned = false

-- L'écran de Clément s'il a ses éléments obligatoires, sinon la version grise.
local function resolveView(): View?
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil then
		return nil
	end
	local function viewOf(screen: Instance): View?
		if not screen:IsA("ScreenGui") then
			return nil
		end
		local needle = Find.path(screen, "Dial.Needle")
		local zone = Find.path(screen, "Dial.Zone")
		local button = Find.path(screen, "PressButton")
		if needle == nil or not needle:IsA("GuiObject") or zone == nil or not zone:IsA("GuiObject") then
			return nil
		end
		if button == nil or not button:IsA("GuiButton") then
			return nil
		end
		return {
			screen = screen,
			needle = needle,
			zone = zone,
			button = button,
			stepLabel = asLabel(Find.path(screen, "StepLabel")),
			resultLabel = asLabel(Find.path(screen, "ResultLabel")),
			connections = {},
		}
	end
	local found = playerGui:FindFirstChild(SCREEN_NAME)
	-- F-048 (Features.FallbackSignal) : l'écran de Clément arrivé après une version grise nommée UI_Lockpick est trouvé
	-- (jamais la version grise à sa place) ; complet, les versions grises sont retirées (leurs connexions sont déjà coupées
	-- par close()) et le repli se dit retiré. Coupé : la recherche d'avant.
	local signalOn = FallbackSignal.On()
	if signalOn then
		found = nil
		for _, child in playerGui:GetChildren() do
			if child.Name == SCREEN_NAME and child:GetAttribute(CODE_FALLBACK_ATTRIBUTE) ~= true then
				found = child
				break
			end
		end
	end
	local resolved = if found then viewOf(found) else nil
	if resolved and signalOn then
		for _, child in playerGui:GetChildren() do
			if (child.Name == SCREEN_NAME or child.Name == FALLBACK_NAME) and child:GetAttribute(CODE_FALLBACK_ATTRIBUTE) == true then
				child:Destroy()
				FallbackSignal.Withdraw("Lockpick", `PlayerGui.{SCREEN_NAME}`)
			end
		end
	end
	if resolved == nil then
		if signalOn then
			local cause = "écran absent"
			if found and not found:IsA("ScreenGui") then
				cause = `classe inattendue ({found.ClassName} au lieu de ScreenGui)`
			elseif found then
				local missing: { string } = {}
				for _, path in { "Dial.Needle", "Dial.Zone", "PressButton" } do
					local element = Find.path(found, path)
					local class = if path == "PressButton" then "GuiButton" else "GuiObject"
					if element == nil then
						table.insert(missing, `{path} manquant`)
					elseif not element:IsA(class) then
						table.insert(missing, `{path} est un {element.ClassName}, attendu {class}`)
					end
				end
				cause = `écran incomplet : {table.concat(missing, ", ")}`
			end
			FallbackSignal.Report("Lockpick", cause, `PlayerGui.{SCREEN_NAME}`)
		end
		if found and not incompleteWarned then
			incompleteWarned = true
			warn("[LockpickController] UI_Lockpick incomplet (Dial.Needle, Dial.Zone, PressButton) : version grise du code")
		end
		local fallbackName = if found then FALLBACK_NAME else SCREEN_NAME
		local fallback = playerGui:FindFirstChild(fallbackName)
		if fallback == nil then
			fallback = buildFallback(fallbackName)
			fallback.Parent = playerGui
		end
		resolved = viewOf(fallback :: Instance)
	end
	return resolved
end

-- Partie ------------------------------------------------------------------------------------------------------------

local function isPointer(input: any): boolean
	local ok, kind = pcall(function(): any
		return input.UserInputType
	end)
	return ok and kind ~= nil and (kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1)
end

local function press()
	local current = round
	if current == nil or current.pressed or net == nil then
		return
	end
	local pressedAt = Workspace:GetServerTimeNow()
	local seen = current.seen
	if seen then
		-- 21/12 (LockpickSnap) : l'heure de l'image que le joueur voyait.
		local shown = seen.shown
		if shown == nil or shown < seen.startAt + seen.guard then
			return
		end
		pressedAt = shown
	end
	if openFeatureOn() and pressedAt <= current.origin then
		-- L-604, suite : pendant l'ouverture d'un colis, la roue apparaît alors que le joueur vient de tenir E sur le
		-- colis. Un appui avant le départ de l'aiguille (LeadIn) n'est pas envoyé : le serveur le compterait raté
		-- (Shared/Lockpick.Press) et la série finirait sans rien ; le joueur peut encore appuyer ensuite.
		return
	end
	current.pressed = true
	-- Cantin 18/12 (mesure LockpickSeries) : l'appareil préféré du joueur avec l'appui (1 tactile, 2 clavier et souris,
	-- 3 manette) ; sans la propriété PreferredInput : rien (le serveur note « Unknown »).
	local okDevice, device = pcall(function(): number?
		local preferred = UserInputService.PreferredInput
		return if preferred == Enum.PreferredInput.Touch then 1 elseif preferred == Enum.PreferredInput.KeyboardAndMouse then 2 elseif preferred == Enum.PreferredInput.Gamepad then 3 else nil
	end)
	net.Client.LockpickPress:Fire(current.step, pressedAt, if okDevice then device else nil)
end

-- Clic complet du bouton (Motion.Activated). 21/12 (LockpickSnap) : au doigt et à la souris, InputBegan a déjà compté
-- (wireTouch) ; le relâché ne vaut rien.
local function clicked(input: any?)
	if round and round.seen and input ~= nil and isPointer(input) then
		return
	end
	press()
end

local function showResult(text: string, color: Color3?)
	local current = view
	local label = if current then current.resultLabel else nil
	if label and skinOn() then
		-- L-749 : texte recopié dans ResultLabelShadow ; GradientGood ou GradientBad au lieu de TextColor3 (qui assombrit
		-- le dégradé) ; entrée animée à chaque nouveau texte. Sans les deux dégradés : TextColor3, comme avant.
		local changed = label.Text ~= text
		Skin.SetText(label, text)
		if color and not Skin.ResultTone(label, color ~= BAD_COLOR) then
			label.TextColor3 = color
		end
		if changed and text ~= "" then
			Skin.PopIn(label)
		end
	elseif label then
		label.Text = text
		if color then
			label.TextColor3 = color
		end
	elseif text ~= "" and text ~= HIT_TEXT and NotifyApi then
		pcall(NotifyApi.Show, text, if color == GOOD_COLOR then "Success" else "Warning")
	end
end

local function close()
	if not open then
		return
	end
	open = false
	round = nil
	local restore = cadranRestore
	cadranRestore = nil
	if restore then
		pcall(restore) -- L-953 suite QTE : géométrie de l'écran de Clément rendue avant de libérer la vue
	end
	ContextActionService:UnbindAction(ACTION)
	if renderConnection then
		renderConnection:Disconnect()
		renderConnection = nil
	end
	local current = view
	view = nil
	if current then
		for _, connection in current.connections do
			connection:Disconnect()
		end
		if Skin then
			pcall(Skin.Tint, Find.path(current.screen, "Dial"), nil) -- L-749 : les couleurs de Clément remises
			pcall(Skin.Restore, { current.resultLabel, current.stepLabel }) -- et l'opacité d'avant le fondu
		end
		restoreArt(current.zone) -- L-912 : les images de l'arc de Clément remises, l'arc du code retiré
		current.screen.Enabled = false
	end
	spare(nil) -- L-604, suite : plus rien à garder sous les masques du HUD
	local service = promptService()
	if service and promptsWereEnabled ~= nil then
		pcall(function()
			service.Enabled = promptsWereEnabled
		end)
	end
	promptsWereEnabled = nil
end

local function ensureRender()
	if renderConnection == nil then
		renderConnection = RunService.RenderStepped:Connect(function()
			local current = view
			local test = round
			local seen = if test then test.seen else nil
			if current and test and seen then
				-- 21/12 (LockpickSnap) : figée dès l'appui, arrêtée à la limite du test.
				if not test.pressed then
					local shown = math.max(Workspace:GetServerTimeNow() - seen.shift, seen.shown or seen.startAt) -- jamais en arrière
					seen.shown = shown
					current.needle.Rotation = Rule.AngleAt(needleOrigin, needleTurn, math.min(shown, seen.deadline), needleDir)
				end
			elseif current then
				current.needle.Rotation = Rule.AngleAt(needleOrigin, needleTurn, Workspace:GetServerTimeNow(), needleDir)
			end
		end)
	end
end

local function openView(): boolean
	if open and view and view.screen.Parent ~= nil then
		ensureRender()
		return true
	end
	close()
	local resolved = resolveView()
	if resolved == nil then
		return false
	end
	view = resolved
	open = true
	-- Texte du bouton : seulement sur la version grise du code (celui de Clément reste tel qu'il l'a posé).
	local button = resolved.button
	if resolved.screen:GetAttribute(CODE_FALLBACK_ATTRIBUTE) == true and button:IsA("TextButton") then
		button.Text = if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
			then PRESS_TEXT_TOUCH
			else PRESS_TEXT_KEYS
		-- Cantin 18/12 (Features.GamepadSupport) : « PRESS X » à la manette (LockpickSkin.PadText) ; coupé : comme avant.
		local padText: any = if Skin then Skin.PadText else nil
		local okPad, pad = pcall(padText) -- absent (arbre d'un banc) : pcall rend false
		if okPad and type(pad) == "string" then
			button.Text = pad
		end
	end
	-- L-749 : PressButton.Label et LabelShadow de l'écran de Clément : « PRESS E », ou « TAP! » au tactile.
	if skinOn() then
		pcall(Skin.Press, button)
	end
	-- L-604, suite : version grise posée en bas de l'écran pendant l'ouverture d'un colis ; l'écran reste visible sous
	-- les masques du HUD (cinématique, poursuite).
	if resolved.screen:GetAttribute(CODE_FALLBACK_ATTRIBUTE) == true then
		layoutFallback(resolved.screen, openFeatureOn())
	end
	-- L-953 suite QTE : CadranPC une fois, sur la vraie copie d'UI_Lockpick (jamais la version grise), pour le crochetage de
	-- l'ouverture ; il suit lui-même la taille de l'écran et le mode d'entrée, et close() le rend.
	if CadranPC and openFeatureOn() and qteOn() and resolved.screen:GetAttribute(CODE_FALLBACK_ATTRIBUTE) ~= true then
		local okCadran, restore = pcall(CadranPC, resolved.screen)
		cadranRestore = if okCadran and type(restore) == "function" then restore else nil
	end
	spare(resolved.screen)
	table.insert(resolved.connections, Motion.Activated(resolved.button):Connect(clicked)) -- règle des écrans (a290) : Motion.Activated
	ContextActionService:BindActionAtPriority(ACTION, function(_name: string, state: Enum.UserInputState, _input: InputObject)
		if state == Enum.UserInputState.Begin then
			press()
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value + 50, Enum.KeyCode.E, Enum.KeyCode.ButtonX)
	local service = promptService()
	if service then
		pcall(function()
			promptsWereEnabled = service.Enabled
			service.Enabled = false
		end)
	end
	ensureRender()
	resolved.screen.Enabled = true
	return true
end

-- 21/12 (LockpickSnap) : l'appui part quand le doigt (ou la souris) touche le bouton, pas au relâché (Activated).
local function wireTouch(current: View)
	if current.touchWired then
		return
	end
	current.touchWired = true
	table.insert(current.connections, current.button.InputBegan:Connect(function(input: InputObject)
		if isPointer(input) and input.UserInputState == Enum.UserInputState.Begin then
			press()
		end
	end))
end

local function onRound(kind: string, step: number, steps: number, origin: number, turn: number, center: number, half: number, deadline: number, message: string)
	generation += 1
	local onOpen = openFeatureOn() -- L-604, suite : série jouée pendant l'ouverture d'un colis (Config/Lockpick.OnOpen)
	local skin = skinOn()
	if skin then
		-- L-745 (règle de Clément) : jamais de maximum affiché (« MAX! » retiré du texte du serveur).
		message = Skin.Curves.stripMax(message, OPEN.Texts.Max)
	end
	-- A0 (L-935, Features.UnboxV22Fixes) : "Retry" = test perdu (raté ou trop lent), la série continue au test suivant
	-- (serveur, Shared/Lockpick KeepGoing) ; coupé, le serveur ne l'envoie jamais.
	local retry = kind == "Retry"
	local fixes = onOpen and Rule.FixesOn()
	if kind == "Step" or retry then
		if not openView() then
			return
		end
		local test: Round = { step = step, steps = steps, origin = origin, turn = turn, pressed = false }
		round = test
		needleOrigin, needleTurn = origin, turn
		-- L-912 (Config/Lockpick.OnOpen.Reverse) : le sens de ce test, le même que celui que le serveur juge (le test n ne
		-- vient qu'après n − 1 réussites) ; crochetage de l'antivol : toujours horaire.
		needleDir = Rule.Dir(if onOpen then Rule.OpenSettings() else Settings, step)
		local current = view :: View
		if onOpen and Rule.SnapOn() then
			local settings = Rule.OpenSettings()
			local startAt = Rule.StartOf(deadline, turn, settings)
			test.seen = {
				startAt = startAt,
				deadline = deadline,
				shift = Rule.ShiftOf(startAt, Workspace:GetServerTimeNow(), settings),
				guard = settings.PressGuard,
			}
			wireTouch(current)
		end
		current.zone.Rotation = center
		if current.screen:GetAttribute(CODE_FALLBACK_ATTRIBUTE) == true then
			drawZone(current.zone, half) -- version grise : l'arc à la largeur de ce test
		end
		if current.stepLabel then
			current.stepLabel.Text = `{step}/{steps}`
			if skin then
				Skin.SetText(current.stepLabel, `{step}/{steps}`) -- L-749 : StepLabelShadow
			end
		end
		-- A0 (L-935) : avec des tests perdus, le rang du test n'est plus le nombre de réussites d'affilée.
		streak = if retry or step <= 1 then 0 else streak + 1
		if skin then
			-- L-749 : cercle doré en série (Config/Lockpick.Skin.StreakFrom réussites), couleurs de Clément sinon.
			pcall(Skin.Tint, Find.path(current.screen, "Dial"), Skin.Curves.tone("Step", if fixes then streak else step - 1, Settings.Skin))
		end
		if current.screen:GetAttribute(CODE_FALLBACK_ATTRIBUTE) ~= true then
			drawArc(current.zone, half) -- L-912 : écran de Clément, test plus étroit que son arc : l'arc du code (après la teinte)
		end
		if retry then
			-- A0 (L-935) : « Missed! » ou « Too slow! » du serveur en rouge, son et secousse de l'échec (ceux du raté
			-- d'aujourd'hui) ; la roue reste ouverte sur le test suivant.
			showResult(message, BAD_COLOR)
			Motion.PlaySound(OPEN.FailSound)
			if skin then
				pcall(Skin.Shake)
			end
			return
		end
		-- L-604, suite : le serveur envoie le bonus gagné avec le test suivant (« +1.5 LUCK ») ; sans lui : « NICE! ».
		showResult(if message ~= "" then message elseif step > 1 then HIT_TEXT else "", GOOD_COLOR)
		if onOpen and step > 1 then
			Motion.PlaySound(OPEN.HitSound)
		end
		return
	end
	-- "Picked" ou "Fail" : l'aiguille s'arrête où elle est, le résultat reste ResultHold s.
	round = nil
	if renderConnection then
		renderConnection:Disconnect()
		renderConnection = nil
	end
	if onOpen and message ~= "" then
		Motion.PlaySound(if kind == "Picked" then OPEN.HitSound else OPEN.FailSound)
	end
	if not open then
		if message ~= "" and NotifyApi then
			pcall(NotifyApi.Show, message, if kind == "Picked" then "Success" else "Warning")
		end
		return
	end
	showResult(message, if kind == "Picked" then GOOD_COLOR else BAD_COLOR)
	if skin then
		-- L-749 : cercle rouge au raté, doré à la série finie ; L-745 : l'écran tremble au raté (« Missed! »).
		local current = view
		pcall(Skin.Tint, if current then Find.path(current.screen, "Dial") else nil, Skin.Curves.tone(kind, math.huge, Settings.Skin))
		if current then
			tintArc(current.zone) -- L-912 : l'arc du code prend la teinte du raté ou de la série
		end
		if kind ~= "Picked" then
			pcall(Skin.Shake)
		end
	end
	local mine = generation
	task.delay(if onOpen then OPEN.ResultHold else Settings.ResultHold, function()
		if generation == mine then
			local current = view
			if skin and current then
				-- L-745 : sortie en fondu (Config/Lockpick.Skin.FadeTime), puis la roue se ferme.
				local ok, fade = pcall(Skin.FadeOut, { current.resultLabel, current.stepLabel })
				task.delay(if ok and type(fade) == "number" then fade else 0, function()
					if generation == mine then
						close()
					end
				end)
				return
			end
			close()
		end
	end)
end

-- Invites -----------------------------------------------------------------------------------------------------------

local function promptKey(): Enum.KeyCode
	for _, item in Enum.KeyCode:GetEnumItems() do
		if item.Name == Settings.PromptKey then
			return item
		end
	end
	return Enum.KeyCode.F
end

local function promptParentOf(model: Model): Instance?
	local point = model:FindFirstChild(PROMPT_POINT, true)
	if point and point:IsA("Attachment") then
		return point
	end
	return model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
end

local function wantsPrompt(model: Model, now: number): boolean
	if open or model.Parent == nil or model:GetAttribute(OWNER_ATTRIBUTE) ~= localPlayer.UserId then
		return false
	end
	local unlockAt = model:GetAttribute(UNLOCK_AT_ATTRIBUTE)
	return type(unlockAt) == "number" and unlockAt > now and type(model:GetAttribute(ITEM_UID_ATTRIBUTE)) == "string"
end

local function dropPrompt(model: Model)
	local prompt = prompts[model]
	prompts[model] = nil
	if prompt then
		prompt:Destroy()
	end
end

local function ensurePrompt(model: Model)
	local existing = prompts[model]
	if existing and existing.Parent ~= nil then
		return
	end
	local parent = promptParentOf(model)
	if parent == nil then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = PROMPT_NAME
	prompt.ActionText = Settings.PromptText
	prompt.ObjectText = ""
	prompt.KeyboardKeyCode = promptKey()
	prompt.MaxActivationDistance = Unbox.PromptDistance
	prompt.RequiresLineOfSight = false
	prompt.HoldDuration = 0
	prompt.UIOffset = Vector2.new(0, -72) -- sous « Take » / « Open Now » s'ils sont là
	prompt.Triggered:Connect(function()
		local uid = model:GetAttribute(ITEM_UID_ATTRIBUTE)
		if net and type(uid) == "string" and featureOn() then
			net.Client.LockpickStart:Fire(uid)
		end
	end)
	prompt.Parent = parent
	prompts[model] = prompt
end

local function refreshPrompts()
	local on = featureOn()
	local now = Workspace:GetServerTimeNow()
	for model in prompts do
		if not on or not wantsPrompt(model, now) then
			dropPrompt(model)
		end
	end
	if not on then
		return
	end
	for _, instance in CollectionService:GetTagged(FLOOR_ITEM_TAG) do
		if instance:IsA("Model") and wantsPrompt(instance, now) then
			ensurePrompt(instance)
		end
	end
end

-- Bancs : état de la partie vue par le client.
function LockpickController.GetState(): { Open: boolean, Step: number?, Pressed: boolean?, Prompts: number }
	local count = 0
	for _ in prompts do
		count += 1
	end
	local current = round
	return {
		Open = open,
		Step = if current then current.step else nil,
		Pressed = if current then current.pressed else nil,
		Prompts = count,
	}
end

function LockpickController.Start()
	net = require(Shared:WaitForChild("Net"):WaitForChild("Net") :: ModuleScript) :: any
	net.Client.LockpickRound:Connect(onRound)
	task.spawn(function()
		while true do
			local ok, err = pcall(refreshPrompts :: any)
			if not ok then
				warn(`[LockpickController] invites : {err}`)
			end
			if open and not featureOn() and not openFeatureOn() then
				close() -- les deux crochetages coupés (antivol, ouverture du colis) : la roue se ferme
			end
			task.wait(TICK)
		end
	end)
end

return LockpickController
