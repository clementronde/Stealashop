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
-- AlarmBroken de la parcelle), vue de tous les joueurs, sur chaque boutique : LockButton.OutOfOrder (BillboardGui) allumé à la place de
-- Timer, dalle éteinte, et une copie de BB_OutOfOrder (ReplicatedStorage/Assets) sur la porte ; Siren clignote. Chez le propriétaire :
-- invite coupée, étiquette « LOCK » cachée. Un verrou acheté passe devant : tout reste comme d'habitude. Sans OutOfOrder : « Broken
-- 3:12 » (temps avant l'aube) dans le Timer. Attribut absent : comme avant.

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

-- L-1057 (Features.MomentSounds, UI/MomentCues) : Shop_Lock quand le verrou de sa boutique se ferme. Absent (bancs à liste de modules fixe) : comme avant.
local cues: any = (function(): any
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("MomentCues") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()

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
-- L-1043 : alarme en panne.
local ALARM_ATTRIBUTE = "AlarmBroken" -- Config/NightQuests.PlotAttribute
local DAWN_ATTRIBUTE = "NightPhaseEndsAt" -- NightCycleService : heure serveur de l'aube, la nuit
local FLOOR_PANEL = "OutOfOrder"
local DOOR_PANEL = "BB_OutOfOrder"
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

-- Étiquette « LOCK » au-dessus du bouton, locale à ce client (sous PlayerGui, jamais dans le modèle de Clément).
local function ensureLabel(button: BasePart)
	local current = label
	if current and current.Parent ~= nil and current.Adornee == button then
		return
	end
	destroyLabel()
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil then
		return
	end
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
	label = created
end

-- L-1043 : en panne, et aucun verrou acheté en cours.
local function isOutOfOrder(plot: Instance): boolean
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

-- L-1057 : Shop_Lock à la place d'UI_Success du message. Un verrou prolongé (achat pendant le verrou) ne se referme pas, et un verrou
-- déjà là quand la parcelle devient la sienne ne sonne pas.
local soundPlot: Model? = nil
local soundLink: RBXScriptConnection? = nil

local function watchLock(plot: Model?)
	if cues == nil or plot == soundPlot then
		return
	end
	soundPlot = plot
	if soundLink then
		soundLink:Disconnect()
		soundLink = nil
	end
	if plot == nil then
		return
	end
	local function read(): number
		local value = plot:GetAttribute(Lock.UntilAttribute)
		return if type(value) == "number" then value else 0
	end
	local last = read()
	soundLink = plot:GetAttributeChangedSignal(Lock.UntilAttribute):Connect(function()
		local untilAt, now = read(), Workspace:GetServerTimeNow()
		if untilAt <= 0 then
			task.delay(0.5, function() -- levé pour de bon, ou posé de nouveau aussitôt (SkillTreeService.armLock)
				if soundPlot == plot and read() <= 0 then
					last = 0
				end
			end)
			return
		end
		local closes = last <= now and untilAt > now
		last = untilAt
		if closes and player:GetAttribute("LoadingDone") == true then -- pas le verrou acheté remis pendant le chargement
			cues.Action("Shop_Lock")
		end
	end)
end

local function refresh()
	-- Cantin (11/12, Features.ShopLock) : verrou éteint = ni invite ni étiquette (relu à chaque tour).
	local plot = if SkillTree.LockOn() then myPlot() else nil
	watchLock(plot)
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
	if button then
		ensureLabel(button)
		if label then
			label.Enabled = not broken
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

-- L-1043 : une boutique en panne. Lights : couleur de Clément de chaque Siren ; Restore : remet la dalle et le Timer.
type Outage = { Door: BillboardGui?, Restore: (() -> ())?, Lights: { [ImageLabel]: Color3 } }
local outages: { [Instance]: Outage } = {}

local function blink(outage: Outage, panel: Instance)
	local siren = panel:FindFirstChild("Siren", true)
	if siren and siren:IsA("ImageLabel") then
		local color = outage.Lights[siren] or siren.ImageColor3
		outage.Lights[siren] = color
		siren.ImageColor3 = if math.floor(Workspace:GetServerTimeNow()) % 2 == 0 then color else color:Lerp(Color3.new(0, 0, 0), DARK)
	end
end

local function layer(root: Instance?, name: string): LayerCollector?
	local found = if root then root:FindFirstChild(name) else nil
	return if found and found:IsA("LayerCollector") then found else nil
end

local function showOutage(plot: Instance, outage: Outage)
	local button = plot:FindFirstChild(FLOOR_BUTTON_NAME, true)
	if button and button:IsA("BasePart") then
		local panel, timer = layer(button, FLOOR_PANEL), layer(button, TIMER_NAME)
		if not outage.Restore then
			local color, material = button.Color, button.Material
			button.Color = color:Lerp(Color3.new(0, 0, 0), DARK)
			button.Material = Enum.Material.SmoothPlastic
			outage.Restore = function()
				button.Color, button.Material = color, material
				local shown, clock = layer(button, FLOOR_PANEL), layer(button, TIMER_NAME)
				if shown then
					shown.Enabled = false
					if clock then
						clock.Enabled = true
					end
				end
			end
		end
		if panel then
			panel.Enabled = true
			if timer then
				timer.Enabled = false
			end
			blink(outage, panel)
		end
	end
	local door = outage.Door
	if door == nil or door.Parent == nil then
		local assets = ReplicatedStorage:FindFirstChild("Assets")
		local source = if assets then assets:FindFirstChild(DOOR_PANEL, true) else nil
		local anchor = anchorOf(buttonOf(plot :: Model)) or anchorOf(windowOf(plot :: Model))
		local playerGui = player:FindFirstChildOfClass("PlayerGui")
		if source and source:IsA("BillboardGui") and anchor and playerGui then
			local copy = source:Clone()
			copy.Adornee = anchor
			copy.Enabled = true
			copy.Parent = playerGui
			outage.Door = copy
			door = copy
		end
	end
	if door then
		blink(outage, door)
	end
end

local function refreshOutages()
	for _, plot in CollectionService:GetTagged(PLOT_TAG) do
		if isOutOfOrder(plot) then
			local outage: Outage = outages[plot] or { Door = nil, Restore = nil, Lights = {} } :: Outage
			outages[plot] = outage
			showOutage(plot, outage)
		end
	end
	for plot, outage in outages do
		if not isOutOfOrder(plot) or not plot:IsDescendantOf(Workspace) then
			outages[plot] = nil
			if outage.Door then
				outage.Door:Destroy()
			end
			if outage.Restore then
				outage.Restore()
			end
			for siren, color in outage.Lights do
				siren.ImageColor3 = color
			end
		end
	end
end

-- Bouton au sol : texte du Timer de chaque parcelle (voir l'en-tête). `original` = texte posé par Clément.
type Timer = { label: TextLabel?, original: string, scannedAt: number }
local timers: { [Model]: Timer } = setmetatable({}, { __mode = "k" }) :: any

local function timerLabelOf(plot: Model): TextLabel?
	local button = plot:FindFirstChild(FLOOR_BUTTON_NAME, true)
	local gui = if button and button:IsA("BasePart") then button:FindFirstChild(TIMER_NAME) else nil
	local text = if gui and gui:IsA("LayerCollector") then gui:FindFirstChild(TIMER_LABEL_NAME, true) else nil
	return if text and text:IsA("TextLabel") then text else nil
end

-- Temps du verrou de la parcelle, ou de la recharge de son propriétaire ; nil sinon.
local function floorTimerText(plot: Model): string?
	local now = Workspace:GetServerTimeNow()
	local lockedUntil = plot:GetAttribute(Lock.UntilAttribute)
	if type(lockedUntil) == "number" and lockedUntil > now then
		return string.format(TEXT.Locked, math.ceil(lockedUntil - now))
	end
	if isOutOfOrder(plot) then -- L-1043, vu seulement sans OutOfOrder
		local dawnAt = Workspace:GetAttribute(DAWN_ATTRIBUTE)
		local left = if type(dawnAt) == "number" then math.max(0, math.ceil(dawnAt - now)) else 0
		return string.format(TEXT.Broken, left // 60, left % 60)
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
			local created: Timer = { label = nil, original = "", scannedAt = -math.huge }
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
			local found = timerLabelOf(model)
			if found == nil then
				continue
			end
			current.label = found
			current.original = found.Text
			label = found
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
			refreshOutages()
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
