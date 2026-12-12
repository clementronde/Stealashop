--!strict
-- ShopMarkController (L-605, Clément 03/12 ; Features.ShopDefenseMark partout, ou ShopDefenseMarkDev dans le jeu DEV,
-- Config/ProductIds.IsDev ; L-800 a, 12/12 : ou Features.ShopAttackerMark / …Dev) : « Quand quelqu'un tape notre base et rentre dans notre base, il doit être marqué d'un contour
-- rouge à travers les murs. » Le serveur décide tout (PvPService, « Marquage du casseur ») : il pose sur le joueur marqué
-- l'attribut ShopMark_<PlotIndex> (heure serveur de la fin de sa marque sur cette boutique). Ce contrôleur n'envoie rien.
--
-- Surlignage : pour la boutique du joueur local (attribut PlotIndex du joueur, posé par PlotService), chaque autre joueur
-- dont ShopMark_<PlotIndex> n'est pas fini reçoit un Highlight AlwaysOnTop rouge, créé par ce client (vu de lui seul),
-- dans son personnage ; retiré à la fin de la marque, à son départ, ou si le joueur local n'a plus de boutique. Au plus
-- MAX_HIGHLIGHTS joueurs à la fois (les marques les plus longues). Un joueur déjà surligné par l'alerte de vol
-- (TheftAlertHighlight, TheftAlertController) ou par les caméras (CameraHighlight, CameraAlertController) ne l'est pas
-- deux fois : ce surlignage s'efface devant eux.
--
-- API (client) :
--   ShopMarkController.GetState() -> { Enabled, Marked = joueurs marqués sur ma boutique, Highlights = nombre posés }
--       Pour un test dans Studio (barre de commande côté client).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

-- V0 proposés, absents du doc (mêmes rouge et remplissage que TheftAlertController) :
local HIGHLIGHT_NAME = "ShopMarkHighlight"
local OTHER_HIGHLIGHTS = { "TheftAlertHighlight", "CameraHighlight" } -- mêmes noms dans ces contrôleurs
local MARK_RED = Color3.fromHex("#E8413C") -- rouge « fermer » de la planche 10.6, celui de l'alerte de vol
local FILL_TRANSPARENCY = 0.55
local MAX_HIGHLIGHTS = 3
local REFRESH_INTERVAL = 0.2 -- s

local MARK_FORMAT = "ShopMark_%d" -- même nom dans PvPService
local PLOT_INDEX_ATTRIBUTE = "PlotIndex" -- posé par PlotService sur le Player propriétaire

local ShopMarkController = {}

local enabled = false
local highlights: { [Player]: Highlight } = {}
local markedCount = 0
local sinceRefresh = 0

local function removeHighlight(player: Player)
	local highlight = highlights[player]
	highlights[player] = nil
	if highlight then
		highlight:Destroy()
	end
end

local function hasOther(character: Model): boolean
	for _, name in OTHER_HIGHLIGHTS do
		if character:FindFirstChild(name) ~= nil then
			return true
		end
	end
	return false
end

local function refresh()
	local me = Players.LocalPlayer
	local index = if me then me:GetAttribute(PLOT_INDEX_ATTRIBUTE) else nil
	local name = if enabled and type(index) == "number" then string.format(MARK_FORMAT, index) else nil
	local now = Workspace:GetServerTimeNow()
	-- Joueurs marqués sur ma boutique, la marque la plus longue d'abord.
	local list: { { Player: Player, EndsAt: number } } = {}
	if name then
		for _, player in Players:GetPlayers() do
			local endsAt = if player ~= me then player:GetAttribute(name) else nil
			if type(endsAt) == "number" and endsAt > now then
				table.insert(list, { Player = player, EndsAt = endsAt })
			end
		end
	end
	table.sort(list, function(a: { Player: Player, EndsAt: number }, b: { Player: Player, EndsAt: number }): boolean
		return a.EndsAt > b.EndsAt
	end)
	markedCount = #list
	local wanted: { [Player]: Model } = {}
	for position, entry in list do
		local character = entry.Player.Character
		if position <= MAX_HIGHLIGHTS and character and character:IsDescendantOf(Workspace) and not hasOther(character) then
			wanted[entry.Player] = character
		end
	end
	for player, highlight in table.clone(highlights) do
		if not wanted[player] or highlight.Parent ~= wanted[player] then
			removeHighlight(player)
		end
	end
	for player, character in wanted do
		if not highlights[player] then
			local created = Instance.new("Highlight")
			created.Name = HIGHLIGHT_NAME
			created.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			created.FillColor = MARK_RED
			created.FillTransparency = FILL_TRANSPARENCY
			created.OutlineColor = MARK_RED
			created.OutlineTransparency = 0
			created.Adornee = character
			created.Parent = character
			highlights[player] = created
		end
	end
end

function ShopMarkController.GetState(): { Enabled: boolean, Marked: number, Highlights: number }
	local shown = 0
	for _ in highlights do
		shown += 1
	end
	return { Enabled = enabled, Marked = markedCount, Highlights = shown }
end

function ShopMarkController.Start()
	local Shared = ReplicatedStorage:WaitForChild("Shared")
	local config = Shared:FindFirstChild("Config")
	local function load(name: string): any
		local module = if config then config:FindFirstChild(name) else nil
		if module == nil or not module:IsA("ModuleScript") then
			return nil
		end
		local ok, result = pcall(require, module)
		return if ok and type(result) == "table" then result else nil
	end
	local features = load("Features")
	local ids = load("ProductIds")
	local isDev = ids ~= nil and ids.IsDev == true
	-- Relu à chaque rafraîchissement : un interrupteur changé sans republier (Shared/LiveFeatures) suit.
	-- L-800 a (Clément 12/12) : ou Features.ShopAttackerMark / …Dev (même marque, posée par PvPService).
	local function readEnabled(): boolean
		return features ~= nil
			and (
				features.ShopDefenseMark == true
				or (features.ShopDefenseMarkDev == true and isDev)
				or features.ShopAttackerMark == true
				or (features.ShopAttackerMarkDev == true and isDev)
			)
	end
	Players.PlayerRemoving:Connect(removeHighlight)
	RunService.Heartbeat:Connect(function(dt: number)
		sinceRefresh += dt
		if sinceRefresh < REFRESH_INTERVAL then
			return
		end
		sinceRefresh = 0
		enabled = readEnabled()
		xpcall(refresh, function(err: any)
			warn(`[ShopMarkController] {err}`)
		end)
	end)
end

return ShopMarkController
