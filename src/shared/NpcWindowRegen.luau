--!strict
-- NpcWindowRegen (Cantin et Clément, 14/12 ; Features.NpcWindowRegen / …Dev, réglages Config/Shatter.NpcRegen) : la vitrine
-- d'un magasin PNJ se refait seule après la casse, comme celle des boutiques des joueurs, sans rideau. Calcul pur (sauf la
-- lecture des interrupteurs), lu par StoreHeistService (serveur) et NpcGlassController (client) ; bancs hors Studio.
--
-- Mêmes règles que la vitre des boutiques des joueurs (Shared/ShopGlassExit, réutilisé tel quel) : un joueur DANS le magasin
-- traverse la vitrine entière pour sortir, garde ce droit tant qu'il sort, et ne peut pas revenir à travers ; de dehors,
-- personne n'entre sans la casser.
--
--   NpcWindowRegen.On() -> boolean                       interrupteur, relu à chaque appel
--   NpcWindowRegen.Seconds() -> number                   durée du décompte (Shatter.NpcRegen.Seconds)
--   NpcWindowRegen.Left(regenAt, now) -> number          secondes restantes (≥ 0)
--   NpcWindowRegen.Progress(regenAt, now) -> number      part écoulée du décompte, de 0 (casse) à 1 (vitre refaite)
--   NpcWindowRegen.Text(left) -> string                  texte du décompte (« 7s »)
--   NpcWindowRegen.Pass(was, peak, inside, near, outward) -> (boolean, number)
--       droit de traverser au tour suivant (ShopGlassExit.LatchOut : sortie seulement, perdu au retour) et nouveau `peak`
--   NpcWindowRegen.Outward(boxCf, boxSize, boundsCenter, point) -> number
--       distance signée au plan de la vitrine, positive côté rue (ShopGlassExit.Outward)
--   NpcWindowRegen.Inside(boundsCf, boundsSize, point, margin) -> boolean   point dans Bounds agrandi de `margin` studs
--   NpcWindowRegen.Unstick(boxCf, boxSize, boundsCenter, position, velocity) -> (Vector3?, boolean)
--       joueur pris dans la vitre qui revient : nouvelle place de son HumanoidRootPart, à Clearance studs du plan, du côté où
--       il allait (true : dehors), sinon du côté de son centre ; nil s'il n'est pas dans la tranche de la vitre

local Config = script.Parent:WaitForChild("Config")
local Features = require(Config:WaitForChild("Features")) :: any
local Shatter = require(Config:WaitForChild("Shatter")) :: any
local ShopGlassExit = require(script.Parent:WaitForChild("ShopGlassExit"))

-- Config/ProductIds chargé s'il est là (comme Shared/ShopGlassExit) ; sans lui : PROD.
local isDev = (function(): boolean
	local module = Config:FindFirstChild("ProductIds")
	if module == nil then
		return false
	end
	local ok, result = pcall(require, module :: any)
	return ok and type(result) == "table" and (result :: any).IsDev == true
end)()

local Settings = Shatter.NpcRegen

local NpcWindowRegen = {}

function NpcWindowRegen.On(): boolean
	return Features.NpcWindowRegen == true or (Features.NpcWindowRegenDev == true and isDev)
end

function NpcWindowRegen.Seconds(): number
	return Settings.Seconds
end

function NpcWindowRegen.Left(regenAt: number, now: number): number
	return math.max(regenAt - now, 0)
end

function NpcWindowRegen.Progress(regenAt: number, now: number): number
	local seconds = Settings.Seconds
	if seconds <= 0 then
		return 1
	end
	return math.clamp(1 - NpcWindowRegen.Left(regenAt, now) / seconds, 0, 1)
end

function NpcWindowRegen.Text(left: number): string
	return string.format(Settings.Text, math.max(math.ceil(left - 1e-6), 0))
end

function NpcWindowRegen.Pass(was: boolean, peak: number, inside: boolean, near: boolean, outward: number): (boolean, number)
	return ShopGlassExit.LatchOut(was, peak, inside, near, outward)
end

NpcWindowRegen.Outward = ShopGlassExit.Outward
NpcWindowRegen.ExitMargin = ShopGlassExit.ExitMargin
NpcWindowRegen.NearMargin = ShopGlassExit.NearMargin

function NpcWindowRegen.Inside(boundsCf: CFrame, boundsSize: Vector3, point: Vector3, margin: number): boolean
	local p = boundsCf:PointToObjectSpace(point)
	local h = boundsSize / 2
	return math.abs(p.X) <= h.X + margin and math.abs(p.Y) <= h.Y + margin and math.abs(p.Z) <= h.Z + margin
end

function NpcWindowRegen.Unstick(boxCf: CFrame, boxSize: Vector3, boundsCenter: Vector3, position: Vector3, velocity: Vector3): (Vector3?, boolean)
	-- Axe mince horizontal de la boîte = normale de la vitre (comme ShopGlassExit.Outward).
	local alongX = boxSize.X < boxSize.Z
	local thickness = if alongX then boxSize.X else boxSize.Z
	local width = if alongX then boxSize.Z else boxSize.X
	local p = boxCf:PointToObjectSpace(position)
	local lateral = if alongX then p.Z else p.X
	local body = Settings.BodyHalf
	if math.abs(lateral) > width / 2 + body or math.abs(p.Y) > boxSize.Y / 2 + Settings.HeightMargin then
		return nil, false
	end
	local outward = ShopGlassExit.Outward(boxCf, boxSize, boundsCenter, position)
	if math.abs(outward) >= thickness / 2 + body then
		return nil, false
	end
	-- Normale vers la rue, dans le monde (même signe que Outward).
	local c = boxCf:PointToObjectSpace(boundsCenter)
	local inner = if alongX then c.X else c.Z
	local axis = if alongX then boxCf.XVector else boxCf.ZVector
	local normal = if inner > 0 then -axis else axis
	local along = velocity:Dot(normal)
	local out = if along > Settings.TurnSpeed then true elseif along < -Settings.TurnSpeed then false else outward >= 0
	local target = (thickness / 2 + Settings.Clearance) * (if out then 1 else -1)
	return position + normal * (target - outward), out
end

return NpcWindowRegen
