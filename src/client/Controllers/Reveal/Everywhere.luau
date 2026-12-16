--!strict
-- Reveal/Everywhere (client ; Cantin 16/12 : « l'animation de Clément, il faut qu'elle soit la même dans toutes les
-- ouvertures de boîte […] sauf les camions qui drop, les vans blindés et le Fortune Vault » ; Features.UnboxCinemaEverywhere
-- / UnboxCinemaEverywhereDev). Module d'aide de RevealController.beginV22 (sous-dossier : le Loader ne le démarre pas).
-- Rien n'est décidé ici : il dit seulement si une ouverture sans magasin peut prendre le film v22b de Clément
-- (ShelfOpen/CinemaV22, jamais modifié) et où le poser.
--
-- Ouvertures sans magasin : celles que MonetizationService envoie avec le ShopId de Config/Monetization.Crate.Reveal
-- (« ExclusiveCrate ») : caisse exclusive et ses lots (RevealId « Crate<n> »), colis offerts (RevealId « Gift<n> » :
-- récompenses du jour, de la semaine et du temps de jeu, roue). Un colis de rayon dont le magasin n'est pas chargé chez
-- l'ouvreur n'en est pas une (son ShopId est celui du magasin) : il garde l'ouverture d'aujourd'hui. Les colis des camions,
-- du fourgon blindé et du Fortune Vault (rayons d'événement « Truck_… ») n'envoient aucun RevealStarted
-- (StoreHeistService.singleBoxReveal) : jamais concernés.
--
-- Placement (Spot) : le film pose sa caméra à base × CFrame.lookAt((-1,75 ; 4,2 ; -9,6), (0 ; 1,8 ; 0)) et, sans magasin
-- (pas de Reveal/HideShelves), arrête tout si un de ses quatre rayons vers la caisse touche une pièce visible de
-- Workspace.Map (« Obstacle dans l'allée »). Ici, avant le film, la même vérification sur le point choisi par Unbox.Place,
-- face à l'allée trouvée, puis tournée d'un demi-tour et d'un quart de tour de chaque côté ; plus un rayon de la caisse
-- vers la caméra (caméra dans un mur). Aucun côté dégagé : nil, l'ouverture d'aujourd'hui. Le film n'est pas changé :
-- seul le point et le sens de sa scène sont choisis.
--
-- Interrupteur : UnboxCinemaEverywhere, ou UnboxCinemaEverywhereDev dans le jeu DEV (Config/ProductIds.IsDev), et
-- UnboxV22Fixes (ou sa variante Dev) : c'est elle qui donne au serveur un plafond qui laisse finir le film
-- (UnboxPlan.serverMaxSeconds, même calcul pour un colis de rayon, la caisse et les colis offerts). UnboxCinemaV22 est lu
-- par RevealController.beginV22 (CinemaV22Scene.Enabled), comme avant.
--
-- API :
--   Everywhere.Enabled() -> boolean
--   Everywhere.On(features, isDev) -> boolean                    la règle (banc)
--   Everywhere.Loose(shopId) -> boolean                          ouverture sans magasin (caisse, colis offert)
--   Everywhere.Spot(point, aisle, height, cast?) -> CFrame?      base du film (pied de la caisse, LookVector côté caméra)
--   Everywhere.Clear(base, height, cast) -> boolean              la vérification du film pour cette base (banc)
--   Everywhere.Height(boite) -> number?                          hauteur de la caisse du film (BOX_<Rareté>)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Everywhere = {}

-- Caméra et visée du film (CinemaV22, « cf=base*CFrame.lookAt(Vector3.new(-1.75,4.2,-9.6),Vector3.new(0,1.8,0)) »).
Everywhere.Camera = Vector3.new(-1.75, 4.2, -9.6)
Everywhere.Look = Vector3.new(0, 1.8, 0)
Everywhere.CrateShopId = "ExclusiveCrate" -- repli : Config/Monetization.Crate.Reveal.ShopId

local Config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")

pcall(function()
	local monetization = require(Config:WaitForChild("Monetization")) :: any
	local id = monetization.Crate.Reveal.ShopId
	if type(id) == "string" and id ~= "" then
		Everywhere.CrateShopId = id
	end
end)

-- Largeurs visées des caisses du film (CinemaV22.Largeurs) ; module absent : nil (Height rend nil).
local Largeurs: { [string]: number }? = (function(): { [string]: number }?
	local folder = script.Parent.Parent:FindFirstChild("ShelfOpen")
	local module = if folder then folder:FindFirstChild("CinemaV22") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, film = pcall(require, module :: any)
	local widths = if ok and type(film) == "table" then (film :: any).Largeurs else nil
	return if type(widths) == "table" then widths else nil
end)()

function Everywhere.On(features: any, isDev: boolean): boolean
	if type(features) ~= "table" then
		return false
	end
	local own = features.UnboxCinemaEverywhere == true or (features.UnboxCinemaEverywhereDev == true and isDev)
	local fixes = features.UnboxV22Fixes == true or (features.UnboxV22FixesDev == true and isDev)
	return own and fixes
end

function Everywhere.Enabled(): boolean
	local ok, on = pcall(function(): boolean
		local features = require(Config:WaitForChild("Features")) :: any
		local ids = Config:FindFirstChild("ProductIds")
		local isDev = ids ~= nil and ids:IsA("ModuleScript") and (require(ids :: any) :: any).IsDev == true
		return Everywhere.On(features, isDev)
	end)
	return ok and on == true
end

function Everywhere.Loose(shopId: any): boolean
	return type(shopId) == "string" and shopId == Everywhere.CrateShopId
end

-- Hauteur de la caisse du film, comme CinemaV22 (« haut=LARGEURS[q.boite]*Y/(1.08*X) » du modèle BOX_<Rareté>).
function Everywhere.Height(boite: string): number?
	local widths = Largeurs
	local width = if widths then widths[boite] else nil
	if type(width) ~= "number" then
		return nil
	end
	local ok, size = pcall(function(): Vector3
		local box = (ReplicatedStorage :: any).Assets.Boxes:FindFirstChild("BOX_" .. boite)
		return box:GetExtentsSize()
	end)
	if not ok or typeof(size) ~= "Vector3" or size.X <= 0 then
		return nil
	end
	return width * size.Y / (1.08 * size.X)
end

-- Rayon contre Workspace.Map (comme le film) : true si une pièce visible coupe le segment `from` → `to`.
type Cast = (from: Vector3, to: Vector3) -> boolean
local function mapCast(): Cast?
	local map = Workspace:FindFirstChild("Map")
	if map == nil then
		return nil
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { map }
	return function(from: Vector3, to: Vector3): boolean
		local hit = Workspace:Raycast(from, to - from, params)
		if hit == nil then
			return false
		end
		local part = hit.Instance
		return not (part:IsA("BasePart") and part.Transparency > 0.94)
	end
end

function Everywhere.Clear(base: CFrame, height: number, cast: Cast): boolean
	local camera = (base * CFrame.lookAt(Everywhere.Camera, Everywhere.Look)).Position
	for _, v in { Vector3.zero, Vector3.new(0, height, 0), Vector3.new(-1, 0.7, 0), Vector3.new(1, 0.7, 0) } do
		local target: Vector3 = base:PointToWorldSpace(v + Vector3.yAxis * 0.08)
		if cast(camera, target) then
			return false
		end
	end
	-- Caméra entrée dans un mur : le rayon du film part de l'intérieur et ne le voit pas ; depuis la caisse, si.
	local look: Vector3 = base:PointToWorldSpace(Everywhere.Look)
	return not cast(look, camera)
end

function Everywhere.Spot(point: Vector3, aisle: Vector3, height: number?, cast: Cast?): CFrame?
	local test = cast or mapCast()
	if height == nil or test == nil then
		return nil
	end
	local flat = Vector3.new(aisle.X, 0, aisle.Z)
	if flat.Magnitude < 1e-3 then
		return nil
	end
	local front = flat.Unit
	local side = front:Cross(Vector3.yAxis)
	for _, direction in { front, -front, side, -side } do
		local base = CFrame.lookAt(point, point + direction)
		if Everywhere.Clear(base, height, test :: Cast) then
			return base
		end
	end
	return nil
end

return Everywhere
