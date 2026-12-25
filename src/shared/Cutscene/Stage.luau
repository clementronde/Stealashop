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
--   L-1050 point 3 (Clément 25/12, Features.HomeRunLastThief) : le repère Pane à l'endroit réel du coup.
--   Stage.Hit(target, direction, plot?) -> CFrame?   la personne frappée y est là où elle est vraiment (`target`, sa racine). Caméras,
--       trajets et durées de Clément ne changent pas : seul le repère bouge, donc il faut la place. `plot` (dans la boutique) : vers la rue,
--       comme son film ; si un mur ou un meuble gêne, au plus près du coup en allant vers sa place à lui, qui sert toujours. Dehors :
--       dans le sens du coup, sinon l'orientation dégagée la plus proche ; nil : aucune, pas de scène.
--   Stage.Crossing(plot, frame, keys, from, to) -> (BasePart?, number?)   la vitre de la boutique que le corps traverse, et quand
--   Film court (Clément 25/12, Features.HomeRunShort ; Cutscene/Plan) :
--   Stage.Feet(root) -> Vector3                 les pieds d'un joueur : le sol sous lui
--   Stage.Sight(hidden, near) -> Sight          ce que Plan demande de la map : le premier obstacle d'un rayon, vitres des boutiques proches
--       de `near` comprises (CanQuery coupé, un rayon ne les voit pas) ; ni personnages, ni pièces invisibles, ni ce qui est dans `hidden`.
--       Glass : une vraie vitre, d'une boutique ou d'un magasin ; une autre pièce qu'on voit à travers ne compte pas

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = script.Parent.Parent
local ShopGlass = require(Shared:WaitForChild("ShopGlass"))
local AnimPlayer = require(Shared:WaitForChild("Anim"):WaitForChild("AnimPlayer"))
local Config = require(Shared:WaitForChild("Config"):WaitForChild("Cutscene"))
local Data = require(script.Parent:WaitForChild("Data"))

export type Spot = { X: number, Z: number, Yaw: number }
export type Obstacle = { Distance: number, Glass: boolean, Normal: Vector3?, Part: BasePart }
export type Sight = (origin: Vector3, direction: Vector3) -> Obstacle?

-- Centre de Pane_FL, à plat, dans chacun des deux repères (Cutscene/Data).
local PANE_IN_SHOP = Vector3.new(-20.35, 0, -16.55)
local PANE_IN_PANE = Vector3.new(-35.65, 0, -13.6)
local ACTIVE_GUARDS = "ActiveGuards" -- GuardService
local SHOP_RAY = 6 -- studs au-dessus du pied de la parcelle
local STREET_RAY = 20

-- L-1050 : ce que les deux vues doivent avoir de dégagé (repère Pane), lu dans les données de Clément.
local STRUCK = (Data.Read(Data.HomeRunHitter.Shots[1].Roots.Thief.Keys, 2.8) :: CFrame).Position -- à l'arrêt, juste avant l'Impact
local CHEST = Vector3.new(0, 3, 0)
local HITTER_SEEN = { 1.5, 3.3 } -- s : le frappeur est à sa place et dans le plan
local SLIDES = 5 -- V0 : places essayées entre l'endroit du coup et celle de Clément
local TURN = math.rad(30) -- V0 : écart entre deux orientations essayées dehors
local SEE_THROUGH = 0.5 -- transparence d'une vitre ou d'un mur invisible : ne gêne pas
local VIEWS = {
	{ Film = Data.HomeRunHitter, Struck = "Thief", Hitter = "Player", Sight = { 0.3, 0.9, 1.6, 2.4, 3.3, 3.5, 3.9, 4.5, 4.8 }, Flight = { 2.8, 3.4, 3.6, 3.9, 4.2, 4.5, 4.8 } },
	{ Film = Data.HomeRunVictim, Struck = "Player", Hitter = "Hitter", Sight = { 0.3, 0.9, 1.2, 1.6, 2.4, 3.3, 3.5, 3.6 }, Flight = { 2.8, 3.5, 3.6, 3.7, 3.77 } },
}
local HIDDEN = { "ActiveGuards", "ActivePassersby", "WitnessCrowd", "CarryVisuals" } -- cachés pendant la scène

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

-- L-1050 : traits à vérifier, une fois pour toutes : du corps vers la caméra (un mur se voit de dehors), puis le vol du corps.
local lines: { { Vector3 } }? = nil
local function sightLines(): { { Vector3 } }
	local known = lines
	if known then
		return known
	end
	local list: { { Vector3 } } = {}
	local function read(film: any, track: string, role: string?, t: number): Vector3
		local shot = film.Shots[1]
		for _, other in film.Shots do
			if t >= other.Start then
				shot = other
			end
		end
		local found: CFrame = Data.Read(if role then shot.Roots[role].Keys else shot[track], t)
		return found.Position + (if role then CHEST else Vector3.zero)
	end
	for _, view in VIEWS do
		for _, t in view.Sight do
			local eye = read(view.Film, "Camera", nil, t)
			table.insert(list, { read(view.Film, "Roots", view.Struck, t), eye })
			if t >= HITTER_SEEN[1] and t <= HITTER_SEEN[2] then
				table.insert(list, { read(view.Film, "Roots", view.Hitter, t), eye })
			end
		end
		for index = 2, #view.Flight do
			table.insert(list, { read(view.Film, "Roots", view.Struck, view.Flight[index - 1]), read(view.Film, "Roots", view.Struck, view.Flight[index]) })
		end
	end
	lines = list
	return list
end

-- Rien d'opaque sur ces traits, `frame` étant le repère Pane. `ignored` s'allonge des vitres et murs invisibles rencontrés.
local function isClear(frame: CFrame, ignored: { Instance }): boolean
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.IgnoreWater = true
	params.FilterDescendantsInstances = ignored
	for _, line in sightLines() do
		local from, to = frame * line[1], frame * line[2]
		while true do
			local hit = Workspace:Raycast(from, to - from, params)
			if hit == nil then
				break
			elseif not hit.Instance:IsA("BasePart") or hit.Instance:IsA("Terrain") or hit.Instance.Transparency < SEE_THROUGH then
				return false
			end
			table.insert(ignored, hit.Instance)
			params.FilterDescendantsInstances = ignored
		end
	end
	return true
end

-- Le repère Pane, tourné comme `turn`, où la personne frappée est à l'aplomb de `at` ; nil : pas de sol.
local function struckAt(turn: CFrame, at: Vector3): CFrame?
	local y = groundY(at.X, at.Z, at.Y)
	return if y then turn + (Vector3.new(at.X, y, at.Z) - turn * STRUCK) else nil
end

local function movingThings(): { Instance }
	local list: { Instance } = {}
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(list, player.Character)
		end
	end
	for _, name in HIDDEN do
		local folder = Workspace:FindFirstChild(name)
		if folder then
			table.insert(list, folder)
		end
	end
	return list
end

function Stage.Hit(target: Vector3, direction: Vector3, plot: Model?): CFrame?
	local ignored = movingThings()
	if plot then
		local usual = Stage.Pane(plot)
		if usual == nil then
			return nil
		end
		local door = plot:FindFirstChild("PlotDoor") -- cachée pendant la scène
		if door then
			table.insert(ignored, door)
		end
		local goal = usual * STRUCK
		for index = 0, SLIDES - 1 do
			local frame = struckAt(usual.Rotation, target:Lerp(Vector3.new(goal.X, target.Y, goal.Z), index / SLIDES))
			if frame and isClear(frame, ignored) then
				return frame
			end
		end
		return usual
	end
	local look = Vector3.new(direction.X, 0, direction.Z)
	local turn = if look.Magnitude > 1e-3 then CFrame.lookAt(Vector3.zero, look) else CFrame.identity
	for index = 0, math.floor(math.pi / TURN + 0.5) do
		local sides: { number } = if index == 0 then { 0 } else { 1, -1 }
		for _, side in sides do
			local frame = struckAt(turn * CFrame.Angles(0, side * index * TURN, 0), target)
			if frame and isClear(frame, ignored) then
				return frame
			end
		end
	end
	return nil
end

type Pane = { Part: BasePart, Face: ShopGlass.Frame }

-- Les vitres montrées de `plot`, ajoutées à `panes`, leur normale tournée vers `look`.
local function addPanes(panes: { Pane }, plot: Instance, look: Vector3)
	for _, part in plot:GetDescendants() do
		if part:IsA("BasePart") and string.sub(part.Name, 1, #ShopGlass.NamePrefix) == ShopGlass.NamePrefix and ShopGlass.Shown(part) then
			local face = ShopGlass.FrameAlong(part, Vector3.yAxis, look)
			if face then
				table.insert(panes, { Part = part, Face = face })
			end
		end
	end
end

function Stage.Feet(root: BasePart): Vector3
	local at = root.Position
	local humanoid = if root.Parent then root.Parent:FindFirstChildOfClass("Humanoid") else nil
	local y = groundY(at.X, at.Z, at.Y)
	return Vector3.new(at.X, y or at.Y - root.Size.Y / 2 - (if humanoid then humanoid.HipHeight else 2), at.Z)
end

-- Vitre d'une boutique (Pane_*) ou vitrine d'un magasin PNJ (Window, pièce ou modèle).
local function isPane(part: BasePart): boolean
	if string.sub(part.Name, 1, #ShopGlass.NamePrefix) == ShopGlass.NamePrefix then
		return true
	end
	local above: Instance? = part
	local inWindow = false
	while above and above ~= Workspace do
		if CollectionService:HasTag(above, "NPCStore") then
			return inWindow
		end
		inWindow = inWindow or above.Name == "Window"
		above = above.Parent
	end
	return false
end

function Stage.Sight(hidden: { Instance }, near: Vector3): Sight
	local rules = Config.Short.Sight
	local ignored = movingThings()
	table.move(hidden, 1, #hidden, #ignored + 1, ignored)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.IgnoreWater = true
	params.FilterDescendantsInstances = ignored
	local panes: { Pane } = {}
	for _, plot in CollectionService:GetTagged("PlayerPlot") do
		if plot:IsA("Model") and plot:IsDescendantOf(Workspace) and (plot:GetPivot().Position - near).Magnitude <= rules.Near then
			addPanes(panes, plot, Vector3.zAxis)
		end
	end
	local function unseen(part: BasePart): boolean
		return math.max(part.Transparency, part.LocalTransparencyModifier) > rules.Unseen
	end
	return function(origin: Vector3, direction: Vector3): Obstacle?
		local long = direction.Magnitude
		local best: Obstacle? = nil
		local nearest = math.huge
		while true do
			local hit = Workspace:Raycast(origin, direction, params)
			if hit == nil then
				break
			end
			local part = hit.Instance :: BasePart
			local solid = part.ClassName == "Terrain"
			local glass = not solid and not unseen(part) and part.Transparency >= rules.Glass and isPane(part)
			if solid or glass or part.Transparency < rules.Glass and not unseen(part) then
				nearest = hit.Distance
				best = { Distance = nearest, Glass = glass, Normal = hit.Normal, Part = part } :: Obstacle
				break
			end
			table.insert(ignored, part)
			params.FilterDescendantsInstances = ignored
		end
		for _, pane in panes do
			local face = pane.Face
			local a = (origin - face.Center):Dot(face.N)
			local b = a + direction:Dot(face.N)
			if a * b < 0 then
				local k = a / (a - b)
				local off = origin + direction * k - face.Center
				if k * long < nearest and math.abs(off:Dot(face.U)) <= face.HalfWidth and math.abs(off:Dot(face.V)) <= face.HalfHeight and not unseen(pane.Part) then
					nearest = k * long
					best = { Distance = nearest, Glass = true, Normal = if a > 0 then face.N else -face.N, Part = pane.Part } :: Obstacle
				end
			end
		end
		return best
	end
end

-- `keys` : la piste du corps (Data) ; cherché de `from` à `to` s, image par image.
function Stage.Crossing(plot: Model, frame: CFrame, keys: any, from: number, to: number): (BasePart?, number?)
	local panes: { Pane } = {}
	addPanes(panes, plot, frame.LookVector)
	local before = frame * ((Data.Read(keys, from) :: CFrame).Position + CHEST)
	local t = from
	while t < to do
		t += 1 / 60
		local now = frame * ((Data.Read(keys, t) :: CFrame).Position + CHEST)
		for _, pane in panes do
			local face: ShopGlass.Frame = pane.Face
			local a, b = (before - face.Center):Dot(face.N), (now - face.Center):Dot(face.N)
			local off = now - face.Center
			if a <= 0 and b > 0 and math.abs(off:Dot(face.U)) <= face.HalfWidth and math.abs(off:Dot(face.V)) <= face.HalfHeight then
				return pane.Part, t
			end
		end
		before = now
	end
	return nil, nil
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
