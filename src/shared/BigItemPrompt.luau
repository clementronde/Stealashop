--!strict
-- BigItemPrompt (Cantin 11/12, PROD publique : « quand les objets sont énormes, on ne peut pas appuyer sur E parce que le
-- bouton E se trouve en haut » ; Features.BigItemPrompt / BigItemPromptDev, LiveFeatures.Hot) : la règle des objets
-- posés au sol de la boutique (Shared/HugeItems, bug 4 du 29/11 : invite au point de la boîte le plus proche du perso,
-- prise mesurée à la boîte) appliquée à toute prise d'un objet ou d'un colis, même sans Weight.HugeSize :
--   - objet sorti d'un colis sur un rayon de magasin PNJ ou d'événement (camion, fourgon blindé, Fortune Tower) :
--     HeistController (invite « Grab ») et StoreHeistService.reachRefusal (GrabItem) ;
--   - objet tombé au sol (lâché par un porteur, pluie d'objets) : BatController (invite « Grab ») ; BatService
--     (GrabDropped) mesure déjà par HugeItems.GrabDistance, que cet interrupteur allume aussi (HugeItems.GrabOn) ;
--   - objet posé au sol de la boutique (reprise et vol) : UnboxController (HugeItems.FollowPoint), UnboxService et
--     PvPService (HugeItems.GrabDistance), allumés aussi par HugeItems.GrabOn.
-- Un objet est « gros » quand un côté de sa boîte (GetBoundingBox) atteint Weight.GrabBoxFrom studs (la portée de prise) :
-- son invite suit, chaque image, le point de sa boîte le plus proche du perso (à hauteur du perso quand il est à côté,
-- jamais en haut), le maintien ne change pas, et le serveur accepte la distance à cette boîte. Plus petit : l'invite reste
-- à son point d'avant (`rest`), la distance est celle d'avant. Coupé : rien ne change (Attach rend nil, Reach la distance
-- directe).
--
--   BigItemPrompt.On() -> boolean                           interrupteur (LiveFeatures.On, lu à chaque appel)
--   BigItemPrompt.Large(size) -> boolean                    un côté d'au moins Weight.GrabBoxFrom studs (sans l'interrupteur)
--   BigItemPrompt.ClosestPoint(point, cf, size) -> Vector3  point de la boîte orientée (cf, size) le plus proche de point
--   BigItemPrompt.NearFootOn() -> boolean                   interrupteur HugeGrabNearFoot (Cantin 16/12, lu à chaque appel)
--   BigItemPrompt.GrabPoint(point, cf, size, nearFoot?) -> Vector3
--       point de la boîte de prise le plus proche de point : la boîte (ClosestPoint) ; avec nearFoot, la boîte réduite à
--       Weight.GrabBoxMaxSide studs de côté au plus autour de son pied (même bas, même centre en largeur et profondeur) :
--       un objet énorme (trou noir de 880 studs) ne se prend plus de son bord, à des centaines de studs de son pied
--   BigItemPrompt.Spot(from, cf, size, rest, nearFoot?) -> Vector3
--       place de l'invite : gros, GrabPoint (nearFoot absent : NearFootOn()) ; sinon `rest`
--   BigItemPrompt.Reach(from, anchor, cf?, size?) -> number distance de prise : allumé et gros, min(à anchor, à GrabPoint) ;
--                                                           sinon à anchor (comme avant)
--   BigItemPrompt.ReachModel(from, anchor, model?) -> number  Reach avec la boîte de `model` (lue seulement si allumé)
--   BigItemPrompt.Attach(prompt, model, part, rest?) -> Attachment?
--       client : coupé, nil (l'appelant garde son invite comme avant). Allumé : une Attachment BigPromptPoint dans `part`,
--       à `rest` (point du monde ; nil : le centre de `part`, la place d'avant), que l'appelant prend comme parent de
--       l'invite ; chaque image, si l'objet est gros, elle va au point de sa boîte le plus proche du perso local. La boîte
--       est relue toutes les BoxRefresh s (objet qui grandit à la sortie du colis, qui vole vers son rayon ou qui tombe).
--       Retirée avec l'invite (Destroying) ou avec l'objet.

local Players = game:GetService("Players")

local BigItemPrompt = {}

BigItemPrompt.Switch = "BigItemPrompt"
BigItemPrompt.PointName = "BigPromptPoint"
BigItemPrompt.BoxRefresh = 0.25 -- V0 proposé (Cantin, 11/12) : s entre deux lectures de la boîte d'un objet suivi
BigItemPrompt.DefaultFrom = 8 -- repli si Config/Weight manque (faux arbre d'un banc) : Weight.GrabBoxFrom
BigItemPrompt.NearFootSwitch = "HugeGrabNearFoot" -- Cantin 16/12
BigItemPrompt.DefaultMaxSide = 48 -- repli si Config/Weight manque : Weight.GrabBoxMaxSide

local function finite(x: any): boolean
	return type(x) == "number" and x == x and x > -math.huge and x < math.huge
end

local fromCache: number? = nil
local function from(): number
	local cached = fromCache
	if cached then
		return cached
	end
	local ok, value = pcall(function(): any
		return (require(script.Parent.Config.Weight) :: any).GrabBoxFrom
	end)
	local v: number = if ok and finite(value) and value > 0 then value else BigItemPrompt.DefaultFrom
	fromCache = v
	return v
end

local maxSideCache: number? = nil
local function maxSide(): number
	local cached = maxSideCache
	if cached then
		return cached
	end
	local ok, value = pcall(function(): any
		return (require(script.Parent.Config.Weight) :: any).GrabBoxMaxSide
	end)
	local v: number = if ok and finite(value) and value > 0 then value else BigItemPrompt.DefaultMaxSide
	maxSideCache = v
	return v
end

-- Interrupteur de Config/Features en vigueur (LiveFeatures.On : X, ou XDev dans le jeu DEV) ; sans LiveFeatures : coupé.
local function liveOn(name: string): boolean
	local module = script.Parent:FindFirstChild("LiveFeatures")
	if module == nil or not module:IsA("ModuleScript") then
		return false
	end
	local ok, value = pcall(function(): any
		return (require(module) :: any).On(name)
	end)
	return ok and value == true
end

function BigItemPrompt.On(): boolean
	return liveOn(BigItemPrompt.Switch)
end

function BigItemPrompt.NearFootOn(): boolean
	return liveOn(BigItemPrompt.NearFootSwitch)
end

function BigItemPrompt.Large(size: Vector3?): boolean
	if typeof(size) ~= "Vector3" then
		return false
	end
	local s = size :: Vector3
	local side = math.max(s.X, s.Y, s.Z)
	return finite(side) and side >= from()
end

function BigItemPrompt.ClosestPoint(point: Vector3, cf: CFrame, size: Vector3): Vector3
	local p = cf:PointToObjectSpace(point)
	local h = size / 2
	return (cf:PointToWorldSpace(Vector3.new(math.clamp(p.X, -h.X, h.X), math.clamp(p.Y, -h.Y, h.Y), math.clamp(p.Z, -h.Z, h.Z))))
end

function BigItemPrompt.GrabPoint(point: Vector3, cf: CFrame, size: Vector3, nearFoot: boolean?): Vector3
	if nearFoot ~= true then
		return BigItemPrompt.ClosestPoint(point, cf, size)
	end
	local p = cf:PointToObjectSpace(point)
	local h = size / 2
	local m = maxSide() / 2
	local hx, hz = math.min(h.X, m), math.min(h.Z, m)
	local top = math.min(h.Y, -h.Y + 2 * m) -- le bas de la boîte ne bouge pas : son pied, là où il est posé
	return (cf:PointToWorldSpace(Vector3.new(math.clamp(p.X, -hx, hx), math.clamp(p.Y, -h.Y, top), math.clamp(p.Z, -hz, hz))))
end

function BigItemPrompt.Spot(fromPoint: Vector3, cf: CFrame, size: Vector3, rest: Vector3, nearFoot: boolean?): Vector3
	if not BigItemPrompt.Large(size) then
		return rest
	end
	local near = if nearFoot == nil then BigItemPrompt.NearFootOn() else nearFoot
	return BigItemPrompt.GrabPoint(fromPoint, cf, size, near)
end

function BigItemPrompt.Reach(fromPoint: Vector3, anchor: Vector3, cf: CFrame?, size: Vector3?): number
	local direct = (fromPoint - anchor).Magnitude
	if cf == nil or not BigItemPrompt.Large(size) or not BigItemPrompt.On() then
		return direct
	end
	local box = (BigItemPrompt.GrabPoint(fromPoint, cf :: CFrame, size :: Vector3, BigItemPrompt.NearFootOn()) - fromPoint).Magnitude
	return if finite(box) then math.min(direct, box) else direct
end

function BigItemPrompt.ReachModel(fromPoint: Vector3, anchor: Vector3, model: Instance?): number
	if model == nil or not model:IsA("Model") or not BigItemPrompt.On() then
		return (fromPoint - anchor).Magnitude
	end
	local ok, cf, size = pcall((model :: Model).GetBoundingBox, model :: Model)
	if not ok or typeof(cf) ~= "CFrame" or typeof(size) ~= "Vector3" then
		return (fromPoint - anchor).Magnitude
	end
	return BigItemPrompt.Reach(fromPoint, anchor, cf :: CFrame, size :: Vector3)
end

-- Client : invites suivies, une seule boucle Heartbeat pour toutes (arrêtée quand il n'y en a plus).
type Entry = {
	model: Model,
	part: BasePart,
	offset: Vector3, -- place d'avant (`rest`), dans le repère de `part`
	cf: CFrame?,
	size: Vector3?,
	readAt: number,
}

local entries: { [Attachment]: Entry } = {}
local stepper: RBXScriptConnection? = nil
local onCache = false
local nearCache = false -- HugeGrabNearFoot, relu avec onCache
local onReadAt = -math.huge

local function readBox(entry: Entry, now: number)
	entry.readAt = now
	local ok, cf, size = pcall(entry.model.GetBoundingBox, entry.model)
	if ok and typeof(cf) == "CFrame" and typeof(size) == "Vector3" then
		entry.cf, entry.size = cf :: CFrame, size :: Vector3
	else
		entry.cf, entry.size = nil, nil
	end
end

local function localRoot(): Vector3?
	local player = Players.LocalPlayer
	local character = if player then player.Character else nil
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then (root :: BasePart).Position else nil
end

local function step()
	local now = os.clock()
	if now - onReadAt >= BigItemPrompt.BoxRefresh then
		onReadAt = now
		onCache = BigItemPrompt.On() -- coupé à chaud : les invites reviennent à leur place d'avant
		nearCache = BigItemPrompt.NearFootOn()
	end
	local root = localRoot()
	for point, entry in entries do
		if point.Parent == nil or entry.part.Parent == nil then
			entries[point] = nil
			continue
		end
		if now - entry.readAt >= BigItemPrompt.BoxRefresh then
			readBox(entry, now)
		end
		local rest = entry.part.CFrame:PointToWorldSpace(entry.offset)
		local cf, size = entry.cf, entry.size
		local spot = if onCache and root and cf and size then BigItemPrompt.Spot(root, cf, size, rest, nearCache) else rest
		point.WorldPosition = spot
	end
	local connection = stepper
	if next(entries) == nil and connection then
		connection:Disconnect()
		stepper = nil
	end
end

function BigItemPrompt.Attach(prompt: ProximityPrompt, model: Model, part: BasePart, rest: Vector3?): Attachment?
	if not BigItemPrompt.On() then
		return nil
	end
	local ok, point = pcall(function(): Attachment
		local created = Instance.new("Attachment")
		created.Name = BigItemPrompt.PointName
		local offset = if rest then part.CFrame:PointToObjectSpace(rest) else Vector3.zero
		created.Position = offset
		created.Parent = part
		local entry: Entry = { model = model, part = part, offset = offset, cf = nil, size = nil, readAt = -math.huge }
		entries[created] = entry
		prompt.Destroying:Connect(function()
			entries[created] = nil
			-- différé : l'invite est l'enfant de ce point ; le détruire pendant le Destroying de l'invite la redétruisait
			-- (Destroying à nouveau, boucle : C stack overflow dans le banc robrules, objet au sol repris)
			task.defer(function()
				created:Destroy()
			end)
		end)
		onCache, onReadAt = true, os.clock()
		nearCache = BigItemPrompt.NearFootOn()
		if stepper == nil then
			stepper = game:GetService("RunService").Heartbeat:Connect(step)
		end
		return created
	end)
	return if ok then point else nil
end

return BigItemPrompt
