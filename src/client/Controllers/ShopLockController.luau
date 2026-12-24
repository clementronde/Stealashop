--!strict
-- ShopLockController (client, agent a159, liaison L-163) : le verrou de la boutique (tuile Curtain devenue Lock).
--
-- Tant que Clément n'a pas livré de bouton (question dans la liaison), une invite V0 « Lock » (touche E) est posée
-- par ce client sur la porte de SA boutique (`PlotDoor/Window` du modèle taggé `PlayerPlot` dont OwnerUserId = mon
-- UserId), vue par moi seul. Déclenchée : remote LockShop, sans argument ; le serveur (SkillTreeService) décide de
-- tout et répond par un Notify. Le texte de l'invite suit les attributs du serveur : LockedUntil de la parcelle
-- (« Locked 23s ») et LockReadyAt du joueur (« Lock in 1:42 »), sinon « Lock (30s) » (durée selon Skill_Curtain).
-- Rien n'est décidé ici.
--
-- Bouton (Cantin, 09/12) : Features.ShopLockButton (partout) ou ShopLockButtonDev (jeu DEV, Config/ProductIds.IsDev), relu
-- à chaque tour. Allumé : l'invite passe sur le bouton rouge `PlotDoor/ShutterButton` (repli sur `Window` s'il manque) et
-- une petite étiquette « LOCK » (BillboardGui local, sous PlayerGui, Adornee = le bouton) la signale, vue par le
-- propriétaire seul : rien n'est créé pour les autres boutiques ni rangé dans le modèle de Clément. Une copie de
-- BB_ShopLock (ReplicatedStorage/Assets, n'importe quel sous-dossier ; texte dans le TextLabel `Label`) remplace
-- l'étiquette V0 si elle existe. Éteint : la porte et pas d'étiquette, exactement comme avant.
--
-- Verrou éteint (Cantin 11/12, Features.ShopLock = false, SkillTree.LockOn ; V1 candidate) : aucune invite ni étiquette,
-- nulle part ; relu à chaque tour (une surcharge sans republier les fait disparaître ou revenir).
--
-- Bouton au sol (Clément 14/12, Features.ShopLockFloorButton / …Dev, relu à chaque tour ; le contact est traité par le
-- serveur, SkillTreeService) : pour chaque parcelle PlayerPlot qui a une pièce LockButton avec Timer (BillboardGui ou
-- SurfaceGui) et son TextLabel Label, ce client y écrit « Locked 23s » pendant le verrou (LockedUntil de la parcelle) et
-- « Ready in 1:42 » pendant la recharge de son propriétaire (LockReadyAt), vu de tous, puis remet le texte de Clément.
-- Aucun visuel créé. Éteint (ou verrou éteint) : texte de Clément remis, plus rien d'écrit ni cherché.
--
-- L-901 (Features.LongLockFactor / …Dev, relu à chaque tour) : avec le gamepass FastOpen (Long Lock, attribut PassFastOpen),
-- « Lock (Ns) » montre la durée × SkillTree.LongLockFactor, comme le serveur. Coupé : la durée d'avant.
--
-- L-1043 (Features.NightQuests / …Dev ; note de Clément 2026-12-24_alarme_et_batbat_code.md, point 5) : alarme en panne (attribut
-- AlarmBroken de la parcelle), vue de tous : le cadre OutOfOrder de Clément, à côté du Label, remplace le texte du Timer du bouton au
-- sol et de l'étiquette de la porte (montrée alors à tout le monde), sa Siren clignote ; l'invite est coupée, la dalle éteinte. Un
-- verrou acheté passe devant : le temps du verrou, comme d'habitude. Sans OutOfOrder : « Broken 3:12 » (temps avant l'aube) dans le
-- Timer, étiquette cachée. Attribut absent : comme avant.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
-- F-048 : repli signalé en DEV (Shared/FallbackSignal) ; module absent (faux arbres des bancs) : rien.
local FallbackSignal: any = (function(): any
	local module = Shared:FindFirstChild("FallbackSignal")
	return if module then (require :: any)(module) else { On = function() return false end, Report = function() end, Withdraw = function() end }
end)()
local Features = require(Config:WaitForChild("Features"))
local ProductIds = require(Config:WaitForChild("ProductIds"))
local SkillTree = require(Config:WaitForChild("SkillTree"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures")) -- Features.ShopLockFloorButton

local PLOT_TAG = "PlayerPlot"
local OWNER_ATTRIBUTE = "OwnerUserId"
local DOOR_NAME = "PlotDoor"
local WINDOW_NAME = "Window"
local BUTTON_NAME = "ShutterButton"
local PROMPT_NAME = "LockPrompt"
local LABEL_NAME = "ShopLockLabel"
local LABEL_ASSET = "BB_ShopLock"
local LABEL_TEXT = "LOCK"
local LABEL_MAX_DISTANCE = 40
local WINDOW_DISTANCE = 10 -- V0
local BUTTON_DISTANCE = 12 -- le bouton est petit (0,5 stud) : un peu plus large
local REFRESH = 0.25 -- s entre deux mises à jour du texte (V0)
local PASS_LONG_LOCK = "PassFastOpen" -- L-901 : attribut du Player, gamepass FastOpen (Long Lock) possédé
local ALARM_ATTRIBUTE = "AlarmBroken" -- L-1043 : Config/NightQuests.PlotAttribute
local DAWN_ATTRIBUTE = "NightPhaseEndsAt" -- NightCycleService : heure serveur de l'aube, la nuit
local OUT_OF_ORDER = "OutOfOrder"
local SIREN = "Siren"
local DARK = 0.6 -- V0 : part de noir de la Siren sombre et de la dalle éteinte
-- Bouton au sol (Features.ShopLockFloorButton) : noms du contrat (Contract/Models, PlayerPlot).
local FLOOR_BUTTON_NAME = "LockButton"
local TIMER_NAME = "Timer"
local TIMER_LABEL_NAME = "Label"
local TIMER_RESCAN = 3 -- V0 : s entre deux recherches du bouton d'une parcelle qui n'en a pas
-- Textes de l'invite, en anglais (L-036), V0 à valider par Clément.
local TEXT = {
	Object = "Shop Lock",
	Ready = "Lock (%ds)",
	Locked = "Locked %ds",
	Cooldown = "Ready in %d:%02d",
	Broken = "Broken %d:%02d", -- L-1043, V0
}

local player = Players.LocalPlayer
local Lock = SkillTree.Lock

local ShopLockController = {}

local prompt: ProximityPrompt? = nil
local label: BillboardGui? = nil
local net: any = nil

local function myPlot(): Model?
	for _, plot in CollectionService:GetTagged(PLOT_TAG) do
		if plot:IsA("Model") and plot:GetAttribute(OWNER_ATTRIBUTE) == player.UserId then
			return plot :: Model
		end
	end
	return nil
end

local function buttonEnabled(): boolean
	return Features.ShopLockButton == true or (Features.ShopLockButtonDev == true and ProductIds.IsDev == true)
end

local function buttonOf(plot: Model?): Instance?
	local door = if plot then plot:FindFirstChild(DOOR_NAME) else nil
	return if door then door:FindFirstChild(BUTTON_NAME, true) else nil
end

local function windowOf(plot: Model?): Instance?
	local door = if plot then plot:FindFirstChild(DOOR_NAME) else nil
	return if door then door:FindFirstChild(WINDOW_NAME) else nil
end

-- Pièce qui porte l'invite : la vitre, ou sa première pièce si c'est un Model.
local function anchorOf(window: Instance?): BasePart?
	if window == nil then
		return nil
	end
	if window:IsA("BasePart") then
		return window
	end
	return window:FindFirstChildWhichIsA("BasePart", true)
end

local function labelAsset(): BillboardGui?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local found = if assets then assets:FindFirstChild(LABEL_ASSET, true) else nil
	if found and found:IsA("BillboardGui") then
		return found
	end
	return nil
end

local function destroyLabel()
	if label then
		label:Destroy()
		label = nil
	end
end

-- L-1043 : panneau « hors service » de Clément : celui de BB_ShopLock, sinon celui du Timer d'un bouton au sol (étiquette de repli).
local function panelSource(): Instance?
	local asset = labelAsset()
	local own = if asset then asset:FindFirstChild(OUT_OF_ORDER, true) else nil
	if own then
		return own
	end
	for _, plot in CollectionService:GetTagged(PLOT_TAG) do
		local button = plot:FindFirstChild(FLOOR_BUTTON_NAME, true)
		local found = if button then button:FindFirstChild(OUT_OF_ORDER, true) else nil
		if found then
			return found
		end
	end
	return nil
end

-- Étiquette « LOCK » au-dessus de `button`, locale à ce client (sous PlayerGui, jamais dans le modèle de Clément).
local function newLabel(button: BasePart, playerGui: Instance): BillboardGui
	local created: BillboardGui
	local asset = labelAsset()
	if asset then
		created = asset:Clone()
		for _, descendant in created:GetDescendants() do
			if descendant:IsA("BaseScript") then
				descendant:Destroy()
			end
		end
		local text = created:FindFirstChild("Label", true)
		if text and text:IsA("TextLabel") then
			text.Text = LABEL_TEXT
		end
	else
		FallbackSignal.Report("ShopLockLabel", "billboard absent (ou pas un BillboardGui)", `ReplicatedStorage.Assets.{LABEL_ASSET}`)
		created = Instance.new("BillboardGui")
		created.Size = UDim2.fromScale(3, 0.9) -- en Scale : studs dans le monde, lisible de près comme de loin
		created.StudsOffsetWorldSpace = Vector3.new(0, 0.9, 0)
		created.LightInfluence = 0
		local text = Instance.new("TextLabel")
		text.Name = "Label"
		text.Size = UDim2.fromScale(1, 1)
		text.BackgroundTransparency = 1
		text.Text = LABEL_TEXT
		text.TextScaled = true
		text.Font = Enum.Font.GothamBold
		text.TextColor3 = Color3.new(1, 1, 1)
		text.TextStrokeTransparency = 0
		text.Parent = created
	end
	created.Name = LABEL_NAME
	created.AlwaysOnTop = false
	created.MaxDistance = LABEL_MAX_DISTANCE
	created.Adornee = button
	created.Parent = playerGui
	return created
end

local function ensureLabel(button: BasePart)
	local current = label
	if current and current.Parent ~= nil and current.Adornee == button then
		return
	end
	destroyLabel()
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if playerGui then
		label = newLabel(button, playerGui)
	end
end

-- L-1043 : panneau de Clément « hors service » de `root` (Timer ou étiquette) montré à la place de son Label, ou l'inverse. Rend s'il
-- y est. Siren : 1 s allumée, 1 s sombre.
local sirens: { [Instance]: Color3 } = setmetatable({}, { __mode = "k" }) :: any -- couleur de Clément
local function setOutOfOrder(root: Instance, on: boolean): boolean
	local text = root:FindFirstChild(TIMER_LABEL_NAME, true)
	local panel: Instance? = root:FindFirstChild(OUT_OF_ORDER, true)
	local source = if on and panel == nil then panelSource() else nil
	if source then
		local copy = source:Clone()
		copy.Parent = root
		panel = copy
	end
	if panel == nil or not panel:IsA("GuiObject") then
		return false
	end
	panel.Visible = on
	if text and text:IsA("TextLabel") then
		text.Visible = not on
	end
	local siren = panel:FindFirstChild(SIREN, true)
	if on and siren and siren:IsA("ImageLabel") then
		local color = sirens[siren] or siren.ImageColor3
		sirens[siren] = color
		siren.ImageColor3 = if math.floor(Workspace:GetServerTimeNow()) % 2 == 0 then color else color:Lerp(Color3.new(0, 0, 0), DARK)
	end
	return true
end

-- L-1043 : dalle du bouton au sol éteinte (sombre, sans néon) ou rendue telle que Clément l'a posée.
local slabs: { [BasePart]: { Color: Color3, Material: Enum.Material } } = setmetatable({}, { __mode = "k" }) :: any
local function setSlabOff(button: BasePart, off: boolean)
	local rest = slabs[button]
	if off and not rest then
		slabs[button] = { Color = button.Color, Material = button.Material }
		button.Color = button.Color:Lerp(Color3.new(0, 0, 0), DARK)
		button.Material = Enum.Material.SmoothPlastic
	elseif rest and not off then
		slabs[button] = nil
		button.Color, button.Material = rest.Color, rest.Material
	end
end

-- L-1043 : texte du verrou en panne de `plot`, nil sinon.
local function brokenText(plot: Model): string?
	if plot:GetAttribute(ALARM_ATTRIBUTE) ~= true then
		return nil
	end
	local dawnAt = Workspace:GetAttribute(DAWN_ATTRIBUTE)
	local left = if type(dawnAt) == "number" then math.max(0, math.ceil(dawnAt - Workspace:GetServerTimeNow())) else 0
	return string.format(TEXT.Broken, left // 60, left % 60)
end

-- L-1043 : en panne, et aucun verrou acheté en cours.
local function isOutOfOrder(plot: Model): boolean
	local lockedUntil = plot:GetAttribute(Lock.UntilAttribute)
	return SkillTree.LockOn() and plot:GetAttribute(ALARM_ATTRIBUTE) == true and not (type(lockedUntil) == "number" and lockedUntil > Workspace:GetServerTimeNow())
end

local function textFor(plot: Model): string
	local now = Workspace:GetServerTimeNow()
	local lockedUntil = plot:GetAttribute(Lock.UntilAttribute)
	if type(lockedUntil) == "number" and lockedUntil > now then
		return string.format(TEXT.Locked, math.ceil(lockedUntil - now))
	end
	local readyAt = player:GetAttribute(Lock.ReadyAttribute)
	if type(readyAt) == "number" and readyAt > now then
		local left = math.ceil(readyAt - now)
		return string.format(TEXT.Cooldown, left // 60, left % 60)
	end
	local skill = SkillTree.ById.Curtain
	local level = player:GetAttribute(SkillTree.AttributePrefix .. "Curtain")
	local duration = if skill and type(level) == "number" and level > 0 then skill.Effects[level] else nil
	-- L-901 (Features.LongLockFactor) : Long Lock (attribut PassFastOpen posé par MonetizationService) × LongLockFactor.
	local factor = if player:GetAttribute(PASS_LONG_LOCK) == true then SkillTree.LongLockFactor() else 1
	return string.format(TEXT.Ready, (duration or Lock.BaseDuration) * factor)
end

local function refresh()
	-- Cantin (11/12, Features.ShopLock) : verrou éteint = ni invite ni étiquette (relu à chaque tour).
	local plot = if SkillTree.LockOn() then myPlot() else nil
	local button = if plot and buttonEnabled() then anchorOf(buttonOf(plot)) else nil
	local anchor = button or anchorOf(windowOf(plot))
	if plot == nil or anchor == nil then
		if prompt then
			prompt:Destroy()
			prompt = nil
		end
		destroyLabel()
		return
	end
	local broken = isOutOfOrder(plot)
	if button and not (broken and panelSource() == nil) then -- en panne sans panneau de Clément : rien plutôt que « LOCK »
		ensureLabel(button)
		if label then
			setOutOfOrder(label, broken)
		end
	else
		destroyLabel()
	end
	local current = prompt
	if current == nil or current.Parent ~= anchor then
		if current then
			current:Destroy()
		end
		local created = Instance.new("ProximityPrompt")
		created.Name = PROMPT_NAME
		created.ObjectText = TEXT.Object
		created.KeyboardKeyCode = Enum.KeyCode.E
		created.HoldDuration = 0
		created.MaxActivationDistance = if button then BUTTON_DISTANCE else WINDOW_DISTANCE
		created.RequiresLineOfSight = false
		created.Triggered:Connect(function()
			if net then
				net.Client.LockShop:Fire()
			end
		end)
		created.Parent = anchor
		prompt = created
		current = created
	end
	(current :: ProximityPrompt).Enabled = not broken
	local text = textFor(plot)
	if (current :: ProximityPrompt).ActionText ~= text then
		(current :: ProximityPrompt).ActionText = text
	end
end

-- L-1043 : étiquette « hors service » sur la porte des autres boutiques en panne, vue par ce joueur le temps de la panne.
local otherLabels: { [Instance]: BillboardGui } = {}
local function refreshOthers()
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	local shown: { [Instance]: boolean } = {}
	for _, plot in CollectionService:GetTagged(PLOT_TAG) do
		if playerGui == nil or not plot:IsA("Model") or not isOutOfOrder(plot) or plot:GetAttribute(OWNER_ATTRIBUTE) == player.UserId then
			continue
		end
		local anchor = anchorOf(buttonOf(plot)) or anchorOf(windowOf(plot))
		local current: BillboardGui? = otherLabels[plot]
		if anchor and (current == nil or current.Parent == nil) and panelSource() ~= nil then
			local created = newLabel(anchor, playerGui)
			otherLabels[plot] = created
			current = created
		end
		shown[plot] = current ~= nil and setOutOfOrder(current :: BillboardGui, true)
	end
	for plot, current in otherLabels do
		if not shown[plot] then
			current:Destroy()
			otherLabels[plot] = nil
		end
	end
end

-- Bouton au sol : texte du Timer de chaque parcelle (voir l'en-tête). `original` = texte posé par Clément.
type Timer = { label: TextLabel?, original: string, scannedAt: number, button: BasePart?, gui: Instance? }
local timers: { [Model]: Timer } = setmetatable({}, { __mode = "k" }) :: any

local function timerLabelOf(plot: Model): (TextLabel?, BasePart?, Instance?)
	local button = plot:FindFirstChild(FLOOR_BUTTON_NAME, true)
	local gui = if button and button:IsA("BasePart") then button:FindFirstChild(TIMER_NAME) else nil
	local text = if gui and gui:IsA("LayerCollector") then gui:FindFirstChild(TIMER_LABEL_NAME, true) else nil
	if text and text:IsA("TextLabel") then
		return text, button :: BasePart, gui
	end
	return nil, nil, nil
end

-- Temps du verrou de la parcelle, ou de la recharge de son propriétaire ; nil sinon.
local function floorTimerText(plot: Model): string?
	local now = Workspace:GetServerTimeNow()
	local lockedUntil = plot:GetAttribute(Lock.UntilAttribute)
	if type(lockedUntil) == "number" and lockedUntil > now then
		return string.format(TEXT.Locked, math.ceil(lockedUntil - now))
	end
	local broken = brokenText(plot)
	if broken then
		return broken
	end
	local ownerId = plot:GetAttribute(OWNER_ATTRIBUTE)
	local owner = if type(ownerId) == "number" then Players:GetPlayerByUserId(ownerId) else nil
	local readyAt = if owner then owner:GetAttribute(Lock.ReadyAttribute) else nil
	if type(readyAt) == "number" and readyAt > now then
		local left = math.ceil(readyAt - now)
		return string.format(TEXT.Cooldown, left // 60, left % 60)
	end
	return nil
end

local function refreshTimers()
	local on = SkillTree.LockOn() and LiveFeatures.On("ShopLockFloorButton")
	local clock = os.clock()
	for _, plot in CollectionService:GetTagged(PLOT_TAG) do
		if not plot:IsA("Model") then
			continue
		end
		local model = plot :: Model
		local entry: Timer? = timers[model]
		if entry == nil then
			local created: Timer = { label = nil, original = "", scannedAt = -math.huge, button = nil, gui = nil }
			timers[model] = created
			entry = created
		end
		local current = entry :: Timer
		local label: TextLabel? = current.label
		if label == nil or label.Parent == nil then
			current.label = nil
			if not on or clock - current.scannedAt < TIMER_RESCAN then
				continue
			end
			current.scannedAt = clock
			local found, foundButton, foundGui = timerLabelOf(model)
			if found == nil then
				continue
			end
			current.button, current.gui = foundButton, foundGui
			current.label = found
			current.original = found.Text
			label = found
		end
		local broken = on and isOutOfOrder(model)
		if current.gui then
			setOutOfOrder(current.gui, broken) -- L-1043
		end
		if current.button then
			setSlabOff(current.button, broken)
		end
		local text: string? = if on then floorTimerText(model) else nil
		local wanted: string = text or current.original
		if (label :: TextLabel).Text ~= wanted then
			(label :: TextLabel).Text = wanted
		end
	end
end

function ShopLockController.Start()
	net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
	while true do
		local ok, err = pcall(function()
			refresh()
			refreshOthers()
		end)
		if not ok then
			warn(`[ShopLockController] {err}`)
		end
		local okTimers, errTimers = pcall(function()
			refreshTimers()
		end)
		if not okTimers then
			warn(`[ShopLockController] bouton au sol : {errTimers}`)
		end
		task.wait(REFRESH)
	end
end

return ShopLockController
