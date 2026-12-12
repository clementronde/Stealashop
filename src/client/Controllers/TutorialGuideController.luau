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
-- API (client) :
--   TutorialGuideController.GetState() -> { Smash: boolean, SmashFallback: boolean, Window: Instance? }   (barre de commande)
--   TutorialGuideController.Logic                     fonctions pures (bancs)

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ConfigFolder = Shared:WaitForChild("Config")
local Tutorial = require(ConfigFolder:WaitForChild("Tutorial"))
local Features = require(ConfigFolder:WaitForChild("Features")) :: any
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))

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
	local ok, result = pcall(function(): any
		return if module and module:IsA("ModuleScript") then require(module :: any) else nil
	end)
	local api = if ok and type(result) == "table" then result else nil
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
	return Logic.On(Features, isDev, "TutorialSmashHint")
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
-- Boucle
------------------------------------------------------------------------------

local function refresh()
	local step, hint, target = tutorialState()
	updateSmash(step, hint, target)
end

local TutorialGuideController = {}

TutorialGuideController.Logic = Logic

function TutorialGuideController.GetState(): { [string]: any }
	return {
		Smash = smashShown,
		SmashFallback = smashShown and smashFallback,
		Window = if smashShown then smashWindow else nil,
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
	end)
end

return TutorialGuideController
