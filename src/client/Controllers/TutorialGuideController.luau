--!strict
-- TutorialGuideController (client, Clément 12/12) : repères du tuto montrés EN PLUS de la bulle et de la flèche de
-- TutorialController, lus sur son état (GetState : étape, indice et point visé envoyés par TutorialService). Rien n'est
-- envoyé au serveur, rien n'est répliqué ; aucun Highlight (règle des contours, L-557).
--
-- L-827 (Features.TutorialSmashHint, TutorialSmashHintDev dans le jeu DEV ; Config/Tutorial.SmashHint) : « les nouveaux
-- joueurs ne comprennent pas qu'il faut casser la vitre ». Aux étapes 1 et 2, sans indice du serveur (ni nuit, ni vitrine
-- en reconstruction, ni fin du bouclier), un repère « SMASH! » rebondit sur la vitrine visée par la flèche :
--   - vitrine : la pièce Window du magasin PNJ (tag NPCStore) dont le centre est le point visé (même règle que le serveur,
--     même tolérance que TutorialController) ; tant que la flèche vise la porte de sa boutique (le joueur est encore chez
--     lui), la dernière vitrine trouvée, sinon celle du magasin du tuto (Tutorial.TargetStoreId de la zone TutorialZone) ;
--   - repère : copie de BB_SmashHint de Clément (ReplicatedStorage/Assets/UI, facultatif) dans le PlayerGui, Adornee = la
--     vitre, rebond par StudsOffsetWorldSpace autour du sien ; le code n'y écrit rien. Absent : repli V0 (billboard
--     TutorialSmashHintV0, texte Text, toujours devant, visible de loin) ;
--   - la vitrine n'est cherchée que quand le point visé change ; à chaque image, seul le rebond est écrit.
-- Coupé : rien n'est créé (un repère déjà posé est détruit).
--
-- L-826 (décision de Clément du 12/12 : « on garde le geste, mais on le montre » ; Features.TutorialPlaceGuide,
-- TutorialPlaceGuideDev dans le jeu DEV ; Config/Tutorial.PlaceGuide). Tant que le serveur envoie l'indice PlaceFloorItem
-- (étapes 4 et 5 : objet sous antivol dans l'inventaire, pas encore posé au sol) :
--   - anneau au sol qui pulse au point d'apparition de SA boutique (SpawnPoint, parcelle taggée PlayerPlot dont
--     OwnerUserId est le sien) : le point que vise déjà la flèche du tuto (TutorialService.shopTarget ; de dehors, elle passe
--     par la porte). Copie de FX_Tutorial_PlaceRing de Clément (ReplicatedStorage/Assets, Model ou pièce, pivot en bas au
--     centre, posé à plat sur le point ; Model : ScaleTo 1 → 1 + Pulse → 1 en Period s), sinon un anneau V0 doré
--     (CylinderHandleAdornment sur une pièce invisible). Dans un dossier TutorialPlaceRing de la caméra (rien de répliqué) ;
--   - dans sa boutique (volume Bounds de la parcelle), inventaire fermé, chargement fini : grosse invite UI_PlaceHint de
--     Clément (facultatif : Title, Gesture ; seuls Enabled et les deux textes sont touchés), sinon un repli gris
--     TutorialPlaceHintV0. Title = « Put it down to unlock it! » ; Gesture = le vrai geste d'aujourd'hui
--     (InventoryController, HotbarController) : en mode pose, cliquer (PC) ou toucher (téléphone) le sol ; sinon sa case de
--     la barre du bas (touche N sur PC, la case sur téléphone), puis le sol ; sans case montrée, l'inventaire (Place).
--     Téléphone : la règle de HotbarController (GetState().Phone).
-- Après la pose : l'indice change (WaitUnlock), anneau et invite partent ; le temps restant de l'antivol est sur l'objet
-- (BB_AntiTheft.TimeLabel d'UnboxController, et L-796 dans son invite). Coupé : rien n'est créé.
--
-- Tuto v4 (Cantin 14/12 ; Features.TutorialV4, TutorialV4Dev dans le jeu DEV, relu à chaque passe) : une seule action
-- principale à l'écran (décision 14). Allumé : pas de repère « SMASH! » (les coins dorés et la ligne d'objectif de
-- TutorialV4Controller le remplacent), pas de grosse invite UI_PlaceHint (la ligne d'objectif dit le geste), et l'anneau
-- seulement une fois le mode pose confirmé (section 01 : « activer l'anneau uniquement une fois le mode pose confirmé »).
-- Éteint : comme avant.
--
-- API (client) :
--   TutorialGuideController.GetState() -> { Smash: boolean, SmashFallback: boolean, Window: Instance?, Ring: boolean,
--       RingFallback: boolean, Invite: boolean, InviteFallback: boolean, Gesture: string? }   (barre de commande)
--   TutorialGuideController.Logic                     fonctions pures (bancs)

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ConfigFolder = Shared:WaitForChild("Config")
local Tutorial = require(ConfigFolder:WaitForChild("Tutorial"))
local Features = require(ConfigFolder:WaitForChild("Features")) :: any
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
-- F-048 : repli signalé en DEV (Shared/FallbackSignal) ; module absent (faux arbres des bancs) : rien.
local FallbackSignal: any = (function(): any
	local module = Shared:FindFirstChild("FallbackSignal")
	return if module then (require :: any)(module) else { On = function() return false end, Report = function() end, Withdraw = function() end }
end)()

-- Config/ProductIds absent : IsDev faux (PROD).
local isDev = (function(): boolean
	local module = ConfigFolder:FindFirstChild("ProductIds")
	if module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return (result :: any).IsDev == true
		end
	end
	return false
end)()

local SMASH = Tutorial.SmashHint
local STORE_TAG = "NPCStore"
local WINDOW_NAME = "Window"
local ZONE_ATTRIBUTE = "Zone"
local ASSETS = "Assets"
local UI_FOLDER = "UI"
local SAME_POINT = 1 -- studs : le point visé est cette vitrine (le serveur vise son centre ; TutorialController.SAME_POINT)
local STEP_ARRIVE = 1
local STEP_HIT = 2
local SMASH_FALLBACK = "TutorialSmashHintV0"
local REFRESH_INTERVAL = 0.2 -- s entre deux lectures de l'état du tuto (comme TutorialController)
-- L-826
local PLACE = Tutorial.PlaceGuide
local PLOT_TAG = "PlayerPlot"
local OWNER_ATTRIBUTE = "OwnerUserId"
local BOUNDS = "Bounds"
local RING_FOLDER = "TutorialPlaceRing"
local INVITE_FALLBACK = "TutorialPlaceHintV0"
local TITLE = "Title"
local GESTURE = "Gesture"
local RING_LIFT = 0.1 -- studs : l'anneau V0 juste au-dessus du sol
local RING_HEIGHT = 0.15 -- studs : épaisseur de l'anneau V0

-- a532 : rien sous l'écran de chargement (Shared/LoadingGate absent : rien n'attend).
local LoadingGate: any = (function(): any
	local module = Shared:FindFirstChild("LoadingGate")
	if module == nil then
		return nil
	end
	local ok, gate = pcall(require, module :: any)
	return if ok then gate else nil
end)()

local localPlayer = Players.LocalPlayer

------------------------------------------------------------------------------
-- Fonctions pures (bancs)
------------------------------------------------------------------------------

local Logic = {}

-- Interrupteur : partout, ou seulement dans le jeu DEV.
function Logic.On(features: any, dev: boolean, name: string): boolean
	return features[name] == true or (features[name .. "Dev"] == true and dev)
end

-- L-827 : repère « SMASH! » voulu ? Étapes 1 et 2, sans indice du serveur.
function Logic.SmashWanted(on: boolean, step: any, hint: any): boolean
	return on and (step == STEP_ARRIVE or step == STEP_HIT) and hint == nil
end

-- Hauteur du rebond (studs) à l'instant t : 0 → Bob → 0 en Period s, jamais sous la place de Clément.
function Logic.Bob(t: number, amplitude: number, period: number): number
	return amplitude * math.abs(math.sin(math.pi * t / period))
end

-- Nom du magasin du tuto (comme TutorialService.defaultStore) : STORE_Z<zone>_<TargetStoreId>, ou une variante _<Variante>.
function Logic.IsTutorialStore(name: string): boolean
	local wanted = `STORE_Z{Tutorial.TutorialZone}_{Tutorial.TargetStoreId}`
	return name == wanted or string.sub(name, 1, #wanted + 1) == wanted .. "_"
end

-- L-826 : repères de la pose au sol voulus ? L'indice PlaceFloorItem du serveur (étapes 4 et 5).
function Logic.PlaceWanted(on: boolean, hint: any): boolean
	return on and hint == PLACE.Hint
end

-- Tuto v4 : l'inventaire est-il en mode pose (InventoryController.GetState().Placing) ?
function Logic.Placing(inventory: any): boolean
	if type(inventory) ~= "table" or type(inventory.GetState) ~= "function" then
		return false
	end
	local ok, result = pcall(inventory.GetState)
	return ok and type(result) == "table" and result.Placing ~= nil
end

-- Échelle de l'anneau à l'instant t : 1 → 1 + amount → 1 en period s.
function Logic.Pulse(t: number, amount: number, period: number): number
	return 1 + amount * (1 - math.cos(2 * math.pi * t / period)) / 2
end

-- Rang (1 à Count) de la première case montrée de la barre du bas qui tient un objet sous antivol (HotbarController.GetState),
-- sinon nil (barre absente, éteinte, ou objet hors des cases montrées).
function Logic.SlotIndex(hotbar: any): number?
	if type(hotbar) ~= "table" or hotbar.Bound ~= true or hotbar.Enabled ~= true or type(hotbar.Slots) ~= "table" then
		return nil
	end
	local count = if type(hotbar.Count) == "number" then hotbar.Count else 0
	for index, slot in hotbar.Slots do
		if index > count then
			break
		end
		if type(slot) == "table" and slot.AntiTheft == true then
			return index
		end
	end
	return nil
end

-- Le geste à montrer : en mode pose, le sol ; sinon la case de la barre, puis le sol ; sinon l'inventaire.
function Logic.Gesture(phone: boolean, placing: boolean, slot: number?): string
	local texts = PLACE.Gesture
	if placing then
		return if phone then texts.PhonePlacing else texts.PcPlacing
	elseif slot ~= nil then
		return if phone then texts.PhoneSlot else (string.gsub(texts.PcSlot, "{key}", tostring(slot)))
	end
	return if phone then texts.PhoneInventory else texts.PcInventory
end

------------------------------------------------------------------------------
-- Lecture
------------------------------------------------------------------------------

-- Contrôleur voisin chargé au premier besoin (absent ou en erreur : nil).
local siblings: { [string]: any } = {}
local function sibling(name: string): any
	local cached = siblings[name]
	if cached ~= nil then
		return if cached == false then nil else cached
	end
	local module = script.Parent:FindFirstChild(name)
	local api: any = nil
	if module and module:IsA("ModuleScript") then
		local ok, result = pcall(require, module :: any)
		api = if ok and type(result) == "table" then result else nil
	end
	siblings[name] = if api ~= nil then api else false
	return api
end

local function tutorialState(): (number, string?, Vector3?)
	local tutorial = sibling("TutorialController")
	if tutorial == nil or type(tutorial.GetState) ~= "function" then
		return 0, nil, nil
	end
	local ok, state = pcall(tutorial.GetState)
	if not ok or type(state) ~= "table" then
		return 0, nil, nil
	end
	local step = if type(state.Step) == "number" then state.Step else 0
	local hint = if type(state.Hint) == "string" then state.Hint else nil
	local target = if typeof(state.Target) == "Vector3" then state.Target else nil
	return step, hint, target
end

local function playerGui(): Instance?
	return localPlayer:FindFirstChildOfClass("PlayerGui")
end

-- Pièce de la vitre d'un magasin (Window, pièce ou Model), et son centre (celui que vise le serveur).
local function windowOf(store: Instance): (BasePart?, Vector3?)
	local window = Find.path(store, WINDOW_NAME)
	if window and window:IsA("BasePart") then
		return window :: BasePart, (window :: BasePart).Position
	elseif window and window:IsA("Model") then
		local model = window :: Model
		local part = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
		return part, model:GetPivot().Position
	end
	return nil, nil
end

------------------------------------------------------------------------------
-- L-827 : repère « SMASH! »
------------------------------------------------------------------------------

local smashGui: BillboardGui? = nil
local smashBase = Vector3.zero -- StudsOffsetWorldSpace de Clément
local smashFallback = false
local smashWindow: BasePart? = nil
local smashKey: string? = nil -- point visé pour lequel la vitrine a été cherchée
local lastWindow: BasePart? = nil -- dernière vitrine visée par la flèche (la flèche passe d'abord par la porte)
local smashShown = false

local function smashOn(): boolean
	return Logic.On(Features, isDev, "TutorialSmashHint") and not Logic.On(Features, isDev, "TutorialV4")
end

-- La vitrine dont le centre est le point visé, sinon nil.
local function windowAt(target: Vector3): BasePart?
	for _, store in CollectionService:GetTagged(STORE_TAG) do
		local part, center = windowOf(store)
		if part and center and (center - target).Magnitude <= SAME_POINT then
			return part
		end
	end
	return nil
end

-- La vitrine du magasin du tuto (flèche sur la porte de la boutique avant toute vitrine visée).
local function tutorialWindow(): BasePart?
	for _, store in CollectionService:GetTagged(STORE_TAG) do
		if store:GetAttribute(ZONE_ATTRIBUTE) == Tutorial.TutorialZone and Logic.IsTutorialStore(store.Name) and Find.inMap(store) then
			local part = windowOf(store)
			if part then
				return part
			end
		end
	end
	return nil
end

local function destroySmash()
	if smashGui then
		smashGui:Destroy()
	end
	smashGui = nil
	smashShown = false
end

local function makeSmash(): BillboardGui?
	local gui = playerGui()
	if gui == nil then
		return nil
	end
	local assets = ReplicatedStorage:FindFirstChild(ASSETS)
	local folder = if assets then assets:FindFirstChild(UI_FOLDER) else nil
	local template = if folder then folder:FindFirstChild(SMASH.Asset, true) else nil
	local billboard: BillboardGui
	if template and template:IsA("BillboardGui") then
		billboard = template:Clone() :: BillboardGui
		smashFallback = false
	else
		FallbackSignal.Report("TutorialSmash", "billboard absent (ou pas un BillboardGui)", `ReplicatedStorage.{ASSETS}.{UI_FOLDER}.{SMASH.Asset}`)
		-- Repli V0, gris et sans style : un texte toujours devant, visible de loin.
		billboard = Instance.new("BillboardGui")
		billboard.Name = SMASH_FALLBACK
		billboard.Size = UDim2.fromScale(SMASH.Size.X, SMASH.Size.Y)
		billboard.AlwaysOnTop = true
		billboard.MaxDistance = SMASH.MaxDistance
		billboard.LightInfluence = 0
		local label = Instance.new("TextLabel")
		label.Name = "Label"
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamBlack
		label.TextScaled = true
		label.TextColor3 = Color3.new(1, 1, 1)
		label.TextStrokeTransparency = 0
		label.Text = SMASH.Text
		label.Parent = billboard
		smashFallback = true
	end
	billboard.ResetOnSpawn = false
	billboard.Active = false
	billboard.Enabled = false
	smashBase = billboard.StudsOffsetWorldSpace
	billboard.Parent = gui
	return billboard
end

local function updateSmash(step: number, hint: string?, target: Vector3?)
	if not smashOn() then
		if smashGui then
			destroySmash()
		end
		smashWindow, smashKey, lastWindow = nil, nil, nil
		return
	end
	if not Logic.SmashWanted(true, step, hint) or target == nil then
		if smashGui and smashGui.Enabled then
			smashGui.Enabled = false
		end
		smashShown = false
		if step ~= STEP_ARRIVE and step ~= STEP_HIT then
			lastWindow = nil
		end
		return
	end
	local current = target :: Vector3
	local key = `{math.round(current.X)},{math.round(current.Y)},{math.round(current.Z)}`
	local window = smashWindow
	if key ~= smashKey or window == nil or window.Parent == nil then
		smashKey = key
		local found = windowAt(current)
		if found then
			lastWindow = found
		end
		local last = lastWindow
		window = found or (if last and last.Parent ~= nil then last else nil) or tutorialWindow()
		smashWindow = window
	end
	if window == nil then
		if smashGui and smashGui.Enabled then
			smashGui.Enabled = false
		end
		smashShown = false
		return
	end
	local billboard = smashGui
	if billboard == nil or billboard.Parent == nil then
		if billboard then
			billboard:Destroy()
		end
		billboard = makeSmash()
		smashGui = billboard
	end
	if billboard == nil then
		return
	end
	if billboard.Adornee ~= window then
		billboard.Adornee = window
	end
	if not billboard.Enabled then
		billboard.Enabled = true
	end
	smashShown = true
end

-- À chaque image, repère montré : le rebond seul.
local function bobSmash()
	local billboard = smashGui
	if smashShown and billboard then
		billboard.StudsOffsetWorldSpace = smashBase + Vector3.new(0, Logic.Bob(os.clock(), SMASH.Bob, SMASH.Period), 0)
	end
end

------------------------------------------------------------------------------
-- L-826 : anneau au sol et grosse invite de la pose
------------------------------------------------------------------------------

type Ring = {
	folder: Folder,
	object: PVInstance, -- copie de Clément, ou la pièce invisible du repli
	adorn: CylinderHandleAdornment?, -- repli V0
	baseScale: number, -- Model de Clément : son échelle
	baseSize: Vector3?, -- pièce de Clément : sa taille
}

type Invite = { gui: ScreenGui, title: Instance?, gesture: Instance?, fallback: boolean }

local ownPlot: Instance? = nil
local ring: Ring? = nil
local ringPoint: Vector3? = nil
local ringShown = false
local fallbackInvite: Invite? = nil
local clementInvite: Invite? = nil -- UI_PlaceHint de Clément lu (recherché seulement quand l'écran change)
local inviteShown = false
local inviteFallbackShown = false
local shownGesture: string? = nil

local function placeOn(): boolean
	return Logic.On(Features, isDev, "TutorialPlaceGuide")
end

-- Sa parcelle (gardée tant qu'elle est à lui).
local function myPlot(): Instance?
	local plot = ownPlot
	if plot and plot.Parent ~= nil and plot:GetAttribute(OWNER_ATTRIBUTE) == localPlayer.UserId then
		return plot
	end
	ownPlot = nil
	for _, candidate in CollectionService:GetTagged(PLOT_TAG) do
		if candidate:GetAttribute(OWNER_ATTRIBUTE) == localPlayer.UserId then
			ownPlot = candidate
			return candidate
		end
	end
	return nil
end

-- Point de l'anneau et volume Bounds de sa parcelle, cherchés une fois par parcelle (ou quand ils disparaissent).
local partsFor: Instance? = nil
local plotPoint: Instance? = nil
local plotBounds: Instance? = nil
local function plotParts(plot: Instance): (Instance?, Instance?)
	local point, bounds = plotPoint, plotBounds
	if partsFor ~= plot or point == nil or point.Parent == nil or bounds == nil or bounds.Parent == nil then
		partsFor = plot
		plotPoint = Find.path(plot, PLACE.Point)
		plotBounds = plot:FindFirstChild(BOUNDS) or Find.path(plot, BOUNDS)
	end
	return plotPoint, plotBounds
end

local function positionOf(inst: Instance?): Vector3?
	if inst == nil then
		return nil
	elseif inst:IsA("Attachment") then
		return (inst :: Attachment).WorldPosition
	elseif inst:IsA("BasePart") then
		return (inst :: BasePart).Position
	elseif inst:IsA("Model") then
		return (inst :: Model):GetPivot().Position
	end
	return nil
end

-- Le personnage est-il dans le volume Bounds de sa boutique ?
local function insideShop(plot: Instance): boolean
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local _, bounds = plotParts(plot)
	if root == nil or not root:IsA("BasePart") or bounds == nil or not bounds:IsA("BasePart") then
		return false
	end
	local box = bounds :: BasePart
	local offset = box.CFrame:PointToObjectSpace((root :: BasePart).Position)
	local half = box.Size / 2
	return math.abs(offset.X) <= half.X and math.abs(offset.Y) <= half.Y and math.abs(offset.Z) <= half.Z
end

local function destroyRing()
	if ring then
		ring.folder:Destroy()
	end
	ring = nil
	ringPoint = nil
	ringShown = false
end

local function makeInert(root: Instance)
	local parts: { Instance } = root:GetDescendants()
	table.insert(parts, root)
	for _, inst in parts do
		if inst:IsA("BasePart") then
			local part = inst :: BasePart
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
		end
	end
end

local function makeRing(): Ring?
	local camera = Workspace.CurrentCamera
	if camera == nil then
		return nil
	end
	local folder = Instance.new("Folder")
	folder.Name = RING_FOLDER
	local assets = ReplicatedStorage:FindFirstChild(ASSETS)
	local template = if assets then assets:FindFirstChild(PLACE.RingAsset, true) else nil
	local object: PVInstance
	local adornment: CylinderHandleAdornment? = nil
	local baseScale: number = 1
	local baseSize: Vector3? = nil
	if template and (template:IsA("Model") or template:IsA("BasePart")) then
		object = template:Clone() :: PVInstance
		makeInert(object) -- réglage de la copie, pas du modèle de Clément
		if object:IsA("Model") then
			local copy: any = object
			local ok, scale = pcall(function(): any
				return copy:GetScale()
			end)
			if ok and type(scale) == "number" then
				baseScale = scale
			end
		else
			baseSize = (object :: BasePart).Size
		end
		object.Parent = folder
	else
		-- Repli V0 : un anneau doré à plat (CylinderHandleAdornment évidé) sur une pièce invisible.
		local anchor = Instance.new("Part")
		anchor.Name = "Anchor"
		anchor.Anchored = true
		anchor.CanCollide = false
		anchor.CanQuery = false
		anchor.CanTouch = false
		anchor.CastShadow = false
		anchor.Transparency = 1
		anchor.Size = Vector3.new(0.2, 0.2, 0.2)
		anchor.Parent = folder
		local adorn = Instance.new("CylinderHandleAdornment")
		adorn.Name = "Ring"
		adorn.Adornee = anchor
		adorn.CFrame = CFrame.Angles(math.rad(90), 0, 0) -- l'axe du cylindre (Z) à la verticale
		adorn.Height = RING_HEIGHT
		adorn.Radius = PLACE.RingRadius
		pcall(function()
			(adorn :: any).InnerRadius = PLACE.RingRadius - PLACE.RingWidth
		end)
		adorn.Color3 = PLACE.RingColor
		adorn.Transparency = 0.2
		adorn.Parent = anchor
		object = anchor
		adornment = adorn
	end
	folder.Parent = camera
	return { folder = folder, object = object, adorn = adornment, baseScale = baseScale, baseSize = baseSize }
end

local function updateRing(wanted: boolean, plot: Instance?)
	local point = if wanted and plot then positionOf((plotParts(plot))) else nil
	if point == nil then
		if ring and ringShown then
			ring.folder.Parent = nil
		end
		ringShown = false
		return
	end
	local current = ring
	if current == nil or current.object.Parent ~= current.folder then
		destroyRing()
		current = makeRing()
		ring = current
	end
	if current == nil then
		return
	end
	if current.folder.Parent == nil then
		current.folder.Parent = Workspace.CurrentCamera
	end
	if ringPoint == nil or ((ringPoint :: Vector3) - (point :: Vector3)).Magnitude > 0.05 then
		ringPoint = point
		local lift = if current.adorn then RING_LIFT else 0
		current.object:PivotTo(CFrame.new((point :: Vector3) + Vector3.new(0, lift, 0)))
	end
	ringShown = true
end

-- À chaque image, anneau montré : la pulsation seule.
local function pulseRing()
	local current = ring
	if not ringShown or current == nil then
		return
	end
	local scale = Logic.Pulse(os.clock(), PLACE.Pulse, PLACE.Period)
	local adorn = current.adorn
	if adorn then
		adorn.Radius = PLACE.RingRadius * scale
		pcall(function()
			(adorn :: any).InnerRadius = (PLACE.RingRadius - PLACE.RingWidth) * scale
		end)
	elseif current.object:IsA("Model") then
		pcall(function()
			(current.object :: any):ScaleTo(current.baseScale * scale)
		end)
	elseif current.baseSize then
		(current.object :: BasePart).Size = (current.baseSize :: Vector3) * scale
	end
end

-- Repli V0 : gris, sans style, au milieu de l'écran (rien d'important en haut, 2.2), aux noms du contrat.
local function makeFallbackInvite(gui: Instance): Invite
	local screen = Instance.new("ScreenGui")
	screen.Name = INVITE_FALLBACK
	screen.ResetOnSpawn = false
	screen.DisplayOrder = 5
	screen.Enabled = false
	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.62)
	panel.Size = UDim2.fromScale(0.5, 0.14)
	panel.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	panel.BackgroundTransparency = 0.15
	panel.BorderSizePixel = 0
	panel.Parent = screen
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio = 5
	ratio.Parent = panel
	local function text(name: string, y: number, height: number, bold: boolean): TextLabel
		local label = Instance.new("TextLabel")
		label.Name = name
		label.AnchorPoint = Vector2.new(0.5, 0)
		label.Position = UDim2.fromScale(0.5, y)
		label.Size = UDim2.fromScale(0.94, height)
		label.BackgroundTransparency = 1
		label.Font = if bold then Enum.Font.GothamBlack else Enum.Font.GothamBold
		label.TextScaled = true
		label.TextColor3 = Color3.new(1, 1, 1)
		label.Text = ""
		label.Parent = panel
		return label
	end
	local title = text(TITLE, 0.06, 0.52, true)
	local gesture = text(GESTURE, 0.62, 0.32, false)
	screen.Parent = gui
	return { gui = screen, title = title, gesture = gesture, fallback = true }
end

-- L'écran de Clément (PlayerGui/UI_PlaceHint), le repli détruit dès qu'il est là ; sinon le repli, créé au premier besoin.
local function resolveInvite(needed: boolean): Invite?
	local gui = playerGui()
	if gui == nil then
		return nil
	end
	local screen = gui:FindFirstChild(PLACE.Screen)
	if screen and screen:IsA("ScreenGui") then
		local cached = clementInvite
		if cached == nil or cached.gui ~= screen then
			cached = { gui = screen :: ScreenGui, title = Find.path(screen, TITLE), gesture = Find.path(screen, GESTURE), fallback = false }
			clementInvite = cached
		end
		if fallbackInvite then
			fallbackInvite.gui:Destroy()
			fallbackInvite = nil
			FallbackSignal.Withdraw("TutorialInvite", `PlayerGui.{PLACE.Screen}`)
		end
		return cached
	end
	clementInvite = nil
	if fallbackInvite and fallbackInvite.gui.Parent == nil then
		fallbackInvite = nil
	end
	if fallbackInvite == nil and needed then
		FallbackSignal.Report(
			"TutorialInvite",
			if screen then `classe inattendue ({screen.ClassName} au lieu de ScreenGui)` else "écran absent",
			`PlayerGui.{PLACE.Screen}`
		)
		fallbackInvite = makeFallbackInvite(gui)
	end
	return fallbackInvite
end

local function setText(inst: Instance?, text: string)
	if inst and (inst:IsA("TextLabel") or inst:IsA("TextButton")) then
		local label = inst :: any
		if label.Text ~= text then
			label.Text = text
		end
	end
end

-- Le geste d'aujourd'hui, lu dans la barre du bas et l'inventaire.
local function currentGesture(): string
	local hotbar = sibling("HotbarController")
	local hotbarState: any = nil
	if hotbar and type(hotbar.GetState) == "function" then
		local ok, result = pcall(hotbar.GetState)
		hotbarState = if ok then result else nil
	end
	local phone: boolean
	if type(hotbarState) == "table" and type(hotbarState.Phone) == "boolean" then
		phone = hotbarState.Phone
	else
		phone = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	end
	local placing = false
	local inventory = sibling("InventoryController")
	if inventory and type(inventory.GetState) == "function" then
		local ok, result = pcall(inventory.GetState)
		placing = ok and type(result) == "table" and result.Placing ~= nil
	end
	return Logic.Gesture(phone, placing, Logic.SlotIndex(hotbarState))
end

local function inventoryOpen(): boolean
	local inventory = sibling("InventoryController")
	if inventory and type(inventory.IsOpen) == "function" then
		local ok, open = pcall(inventory.IsOpen)
		return ok and open == true
	end
	return false
end

local function updateInvite(wanted: boolean, plot: Instance?)
	local show = wanted
		and plot ~= nil
		and (LoadingGate == nil or LoadingGate.IsDone(localPlayer))
		and insideShop(plot :: Instance)
		and not inventoryOpen()
	local invite = resolveInvite(show)
	if invite == nil then
		inviteShown, inviteFallbackShown, shownGesture = false, false, nil
		return
	end
	if show then
		local gesture = currentGesture()
		setText(invite.title, PLACE.Title)
		setText(invite.gesture, gesture)
		shownGesture = gesture
	else
		shownGesture = nil
	end
	if invite.gui.Enabled ~= show then
		invite.gui.Enabled = show
	end
	inviteShown = show
	inviteFallbackShown = show and invite.fallback
end

local function updatePlace(hint: string?)
	if not placeOn() then
		if ring then
			destroyRing()
		end
		if fallbackInvite then
			fallbackInvite.gui:Destroy()
			fallbackInvite = nil
		end
		local clement = clementInvite
		if clement and clement.gui.Enabled then
			clement.gui.Enabled = false
		end
		inviteShown, inviteFallbackShown, shownGesture = false, false, nil
		return
	end
	local wanted = Logic.PlaceWanted(true, hint)
	local plot = if wanted then myPlot() else nil
	-- Tuto v4 : l'anneau seulement en mode pose, jamais la grosse invite (la ligne d'objectif dit le geste).
	local v4 = Logic.On(Features, isDev, "TutorialV4")
	updateRing(wanted and (not v4 or Logic.Placing(sibling("InventoryController"))), plot)
	updateInvite(wanted and not v4, plot)
end

------------------------------------------------------------------------------
-- Boucle
------------------------------------------------------------------------------

local function refresh()
	local step, hint, target = tutorialState()
	updateSmash(step, hint, target)
	updatePlace(hint)
end

local TutorialGuideController = {}

TutorialGuideController.Logic = Logic

function TutorialGuideController.GetState(): { [string]: any }
	return {
		Smash = smashShown,
		SmashFallback = smashShown and smashFallback,
		Window = if smashShown then smashWindow else nil,
		Ring = ringShown, -- L-826
		RingFallback = ringShown and ring ~= nil and ring.adorn ~= nil,
		Invite = inviteShown,
		InviteFallback = inviteFallbackShown,
		Gesture = shownGesture,
	}
end

function TutorialGuideController.Start()
	if not Tutorial.Enabled then
		return
	end
	local elapsed = REFRESH_INTERVAL
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if elapsed >= REFRESH_INTERVAL then
			elapsed = 0
			refresh()
		end
		bobSmash()
		pulseRing()
	end)
end

return TutorialGuideController
