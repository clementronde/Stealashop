--!strict
-- Cutscene/Stage (L-982) : les repères des scènes « home run » et « police », et ce que Clément doit avoir posé. Serveur et client,
-- sans état. Définition des repères : en-tête de Cutscene/Data (-Z vers la rue, Y = 0 au sol, X vers la droite).
--   - Shop et Pane se mesurent sur la vitre Stage_1/Frame/Pane_FL de la boutique et sur le sens de la parcelle : les six boutiques
--     n'ont pas la même orientation, la même mesure vaut pour toutes (banc scenes2412).
--   - Avenue est fixe dans le monde ; Street vient de Data.PoliceSpot.
--   - Le sol est relu par un rayon à chaque fois.
--
-- API :
--   Stage.Assets(kind) -> { Instance }?         kind : "HomeRun" ou "Police" ; tout ce qu'il faut, ou nil s'il manque une seule chose
--   Stage.Find(name) -> Instance?               un modèle ou une image du dossier Assets/Cutscenes
--   Stage.PaneOf(plot) -> BasePart?             la vitre Pane_FL
--   Stage.Shop(plot) -> CFrame?                 la boutique de celui qui regarde ; nil : pas de vitre ou pas de sol
--   Stage.Pane(plot) -> CFrame?                 la boutique où le coup est donné
--   Stage.Avenue(y) -> CFrame                   la rue des zones ; `y` si son sol n'est pas chargé
--   Stage.Spot(spot) -> CFrame?                 une place de Data.PoliceSpots ; nil : son sol n'est pas là
--   Stage.Loaded(frame) -> boolean              le sol de ce repère est chargé chez ce joueur
--   Stage.Fallback() -> { X, Z, Yaw }           devant Mini Mart (zone 1 si le camion y est garé : il touche le repli)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = script.Parent.Parent
local AnimPlayer = require(Shared:WaitForChild("Anim"):WaitForChild("AnimPlayer"))
local Config = require(Shared:WaitForChild("Config"):WaitForChild("Cutscene"))
local Data = require(script.Parent:WaitForChild("Data"))

export type Spot = { X: number, Z: number, Yaw: number }

-- Centre de Pane_FL, à plat, dans chacun des deux repères (Cutscene/Data).
local PANE_IN_SHOP = Vector3.new(-20.35, 0, -16.55)
local PANE_IN_PANE = Vector3.new(-35.65, 0, -13.6)
local ACTIVE_GUARDS = "ActiveGuards" -- GuardService
local SHOP_RAY = 6 -- studs au-dessus du pied de la parcelle
local STREET_RAY = 20

local Stage = {}

local function under(root: Instance?, names: { string }): Instance?
	local current = root
	for _, name in names do
		current = if current then current:FindFirstChild(name) else nil
	end
	return current
end

function Stage.Find(name: string): Instance?
	local folder = under(ReplicatedStorage, Config.Folder)
	return if folder then folder:FindFirstChild(name, true) else nil
end

function Stage.Assets(kind: string): { Instance }?
	local needs = Config.Needs[kind]
	local found: { Instance } = {}
	local complete = true
	local function add(instance: Instance?)
		if instance then
			table.insert(found, instance)
		else
			complete = false
		end
	end
	for _, name in needs.Models do
		add(Stage.Find(name))
	end
	for _, name in needs.Player do
		add((AnimPlayer.findAnimation(AnimPlayer.playerFolder(), name)))
	end
	for _, name in needs.Police do
		local cop = under(ReplicatedStorage, { "Assets", "Guards", Config.Cop })
		add((AnimPlayer.findAnimation(if cop then AnimPlayer.modelFolder(cop) else nil, name)))
	end
	if kind == "HomeRun" then
		add(under(ReplicatedStorage, { "Assets", "Tools", Config.Bat }))
	end
	return if complete then found else nil
end

local function groundY(x: number, z: number, from: number): number?
	local exclude: { Instance } = {}
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(exclude, player.Character)
		end
	end
	local guards = Workspace:FindFirstChild(ACTIVE_GUARDS)
	if guards then
		table.insert(exclude, guards)
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude
	params.RespectCanCollide = true
	params.IgnoreWater = true
	local hit = Workspace:Raycast(Vector3.new(x, from, z), Vector3.new(0, -60, 0), params)
	return if hit then hit.Position.Y else nil
end

function Stage.PaneOf(plot: Instance): BasePart?
	local stage = plot:FindFirstChild("Stage_1")
	local pane = if stage then stage:FindFirstChild("Pane_FL", true) else nil
	return if pane and pane:IsA("BasePart") then pane else nil
end

-- Le repère où le centre de la vitre est en `at`, tourné comme la parcelle.
local function frameOf(plot: Model, at: Vector3): CFrame?
	local pane = Stage.PaneOf(plot)
	if pane == nil then
		return nil
	end
	local pivot = plot:GetPivot()
	local look = Vector3.new(pivot.LookVector.X, 0, pivot.LookVector.Z)
	local turn = CFrame.lookAt(Vector3.zero, look)
	local origin = pane.Position - turn * at
	local y = groundY(origin.X, origin.Z, pivot.Y + SHOP_RAY)
	return if y then turn + Vector3.new(origin.X, y, origin.Z) else nil
end

function Stage.Shop(plot: Model): CFrame?
	return frameOf(plot, PANE_IN_SHOP)
end

function Stage.Pane(plot: Model): CFrame?
	local shop, pane = frameOf(plot, PANE_IN_SHOP), frameOf(plot, PANE_IN_PANE)
	if shop == nil or pane == nil then
		return nil
	end
	return pane + Vector3.new(0, shop.Y - pane.Y, 0) -- un seul sol pour toute la boutique
end

function Stage.Avenue(y: number): CFrame
	local x, z = -218, -6.7
	return CFrame.new(x, groundY(x, z, STREET_RAY) or y, z) * CFrame.Angles(0, -math.pi / 2, 0)
end

function Stage.Spot(spot: Spot): CFrame?
	local y = groundY(spot.X, spot.Z, STREET_RAY)
	return if y then CFrame.new(spot.X, y, spot.Z) * CFrame.Angles(0, math.rad(spot.Yaw), 0) else nil
end

function Stage.Loaded(frame: CFrame): boolean
	return groundY(frame.X, frame.Z, frame.Y + STREET_RAY) ~= nil
end

function Stage.Fallback(): Spot
	if Workspace:GetAttribute("TruckZone") == 1 and Workspace:GetAttribute("TruckEndsAt") ~= nil then
		return Data.PoliceSpots[1]
	end
	return Data.PoliceSpotDefault
end

return Stage
