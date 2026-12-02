--!strict
-- PadTextController (client, 02/12 ; audit fps L-561 point 4, L-563 point 4) : le montant des plaques CollectPad_xx des
-- boutiques, calculé ici au lieu d'être réécrit chaque seconde par le serveur (jusqu'à 144 textes par seconde envoyés
-- à chaque joueur, autant de redessins de BillboardGui).
-- Interrupteur : Features.PadClientText (partout) ou PadClientTextDev (jeu DEV et TEST, Config/ProductIds.IsDev), relu
-- à chaque passe ; coupé : rien n'est touché (le serveur écrit les textes, comme avant).
--
-- Allumé, DisplayService pose sur chaque plaque PadCash ($ au relevé, centimes compris), PadRate ($/s) et PadAt (heure
-- du serveur du relevé) quand son débit change ou après un ramassage. Ici, pour chaque plaque qui a PadAt :
--   montant = floor(PadCash + PadRate × (Workspace:GetServerTimeNow() − PadAt)), comme les dollars entiers du serveur ;
--   AmountGui.Enabled = montant ≥ 1 (L-107 point 1), pour toutes les plaques (GainController le lit sur les siennes) ;
--   AmountGui.Amount.Text = Format.money(montant), seulement pour les plaques à moins de PerfClient.PadTextRadius studs
--   de la caméra, ou qui viennent de s'allumer.
-- Rythme : une passe toutes les PerfClient.PadTextInterval s, et la plaque seule dès que le serveur la republie. Une
-- plaque sans PadAt (bot, parcelle jamais prise, interrupteur coupé) n'est jamais touchée. Rien n'est envoyé au serveur ;
-- l'argent ramassé reste celui du serveur.
--
-- API (client ; bancs) :
--   PadTextController.Refresh()          une passe tout de suite
--   PadTextController.GetCount() -> number   plaques suivies

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Format = require(Shared:WaitForChild("Format"))

local PLOT_TAG = "PlayerPlot" -- Contract/Tags
local PAD_PATTERN = "^CollectPad_(%d+)$" -- comme DisplayService
local AMOUNT_GUI = "AmountGui" -- comme DisplayService
local AMOUNT_LABEL = "Amount"
local PAD_CASH_ATTRIBUTE = "PadCash" -- DisplayService
local PAD_RATE_ATTRIBUTE = "PadRate"
local PAD_AT_ATTRIBUTE = "PadAt"
local DEFAULT_RADIUS = 150 -- sans Config/PerfClient.PadTextRadius
local DEFAULT_INTERVAL = 1 -- sans Config/PerfClient.PadTextInterval

local PadTextController = {}

local function optional(name: string): any
	local module = Config:FindFirstChild(name)
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end

local Features: any = optional("Features")
local ProductIds: any = optional("ProductIds")
local PerfClient: any = optional("PerfClient")

local RADIUS: number = if PerfClient and type(PerfClient.PadTextRadius) == "number"
	then PerfClient.PadTextRadius
	else DEFAULT_RADIUS
local INTERVAL: number = if PerfClient and type(PerfClient.PadTextInterval) == "number" and PerfClient.PadTextInterval > 0
	then PerfClient.PadTextInterval
	else DEFAULT_INTERVAL

-- Plaques suivies (clés faibles : une plaque détruite ou sortie du streaming s'en va seule).
local pads: { [BasePart]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local queued: { [BasePart]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local watchedPlots: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local started = false

local function enabled(): boolean
	local features = Features
	if features == nil then
		return false
	end
	return features.PadClientText == true
		or (features.PadClientTextDev == true and ProductIds ~= nil and ProductIds.IsDev == true)
end

local function number(part: BasePart, name: string): number?
	local value = part:GetAttribute(name)
	return if type(value) == "number" and value == value then value else nil
end

local function cameraPosition(): Vector3?
	local camera = Workspace.CurrentCamera
	return if camera then camera.CFrame.Position else nil
end

-- Met à jour une plaque ; `from` : position de la caméra (nil : texte écrit seulement à l'allumage).
local function update(part: BasePart, from: Vector3?)
	local at = number(part, PAD_AT_ATTRIBUTE)
	if at == nil or part.Parent == nil then
		return -- pas (ou plus) publiée par le serveur : jamais touchée
	end
	local cash = number(part, PAD_CASH_ATTRIBUTE) or 0
	local rate = number(part, PAD_RATE_ATTRIBUTE) or 0
	local amount = math.floor(cash + rate * math.max(Workspace:GetServerTimeNow() - at, 0))
	local gui = part:FindFirstChild(AMOUNT_GUI, true) -- règle Contract/Find : parmi les descendants
	if gui == nil or not gui:IsA("LayerCollector") then
		return
	end
	local shown = amount >= 1
	local switched = false
	if (gui :: LayerCollector).Enabled ~= shown then
		(gui :: LayerCollector).Enabled = shown
		switched = shown
	end
	if not shown then
		return
	end
	local near = switched
	if not near and from then
		near = (part.Position - from).Magnitude <= RADIUS
	end
	if not near then
		return
	end
	local label = gui:FindFirstChild(AMOUNT_LABEL, true)
	if label and label:IsA("TextLabel") then
		local text = Format.money(amount)
		if label.Text ~= text then
			label.Text = text
		end
	end
end

-- Republiée par le serveur : une seule mise à jour à la fin de l'image (les trois attributs arrivent ensemble).
local function queue(part: BasePart)
	if queued[part] then
		return
	end
	queued[part] = true
	task.defer(function()
		queued[part] = nil
		if enabled() then
			update(part, cameraPosition())
		end
	end)
end

local function track(inst: Instance)
	if not inst:IsA("BasePart") or pads[inst :: BasePart] or string.match(inst.Name, PAD_PATTERN) == nil then
		return
	end
	local part = inst :: BasePart
	pads[part] = true
	for _, name in { PAD_CASH_ATTRIBUTE, PAD_RATE_ATTRIBUTE, PAD_AT_ATTRIBUTE } do
		part:GetAttributeChangedSignal(name):Connect(function()
			queue(part)
		end)
	end
	queue(part)
end

local function watchPlot(plot: Instance)
	if watchedPlots[plot] then
		return
	end
	watchedPlots[plot] = true
	for _, descendant in plot:GetDescendants() do
		track(descendant)
	end
	plot.DescendantAdded:Connect(track) -- streaming : plaques qui arrivent plus tard
end

local function start()
	if started then
		return
	end
	started = true
	for _, plot in CollectionService:GetTagged(PLOT_TAG) do
		watchPlot(plot)
	end
	CollectionService:GetInstanceAddedSignal(PLOT_TAG):Connect(watchPlot)
end

function PadTextController.Refresh()
	if not enabled() then
		return
	end
	start()
	local from = cameraPosition()
	for part in pads do
		update(part, from)
	end
end

function PadTextController.GetCount(): number
	local count = 0
	for _ in pads do
		count += 1
	end
	return count
end

function PadTextController.Start()
	while true do
		local ok, err = pcall(PadTextController.Refresh :: any) -- :: any : sans lui, l'ancien solveur croit que pcall ne renvoie qu'une valeur
		if not ok then
			warn(`[PadTextController] {err}`)
			task.wait(10) -- pas de rafale d'avertissements
		end
		task.wait(INTERVAL)
	end
end

return PadTextController
