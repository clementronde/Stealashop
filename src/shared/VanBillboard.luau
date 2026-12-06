--!strict
-- VanBillboard (partagé, Cantin 06/12 : « il faut que l'UI du camion blindé ne soit pas visible dans toute la map et que
-- la grosseur de l'UI varie selon la distance ») : le calcul de la taille et des distances du billboard du fourgon blindé
-- (barre de vie « VanHP » : copie de BB_ArmoredVanHP ou de BB_VanGauge posée par ArmoredVanService), appliqué chez chaque
-- joueur par ArmoredVanController. Interrupteur Features.VanBillboardDistance (PROD) / VanBillboardDistanceDev (DEV et
-- TEST), lu à chaque passage (Shared/LiveFeatures) ; valeurs : Config/ArmoredVan.BillboardDistance (V0 Cantin 06/12).
--
-- Pourquoi : les modèles de Clément ont une taille mixte, studs + pixels (BB_VanGauge : 12 studs + 250 px sur 6 studs +
-- 160 px) et MaxDistance = 400. La part en pixels ne rapetisse jamais : de loin le billboard garde au moins 250 px de
-- large, et 400 studs couvrent plus de la moitié du couloir (688 studs d'une arche à l'autre).
-- Ici : la taille devient une taille en studs seulement, égale à ce que le billboard mesure aujourd'hui à
-- ReferenceDistance studs de la caméra sur cet écran (même rendu à cette distance, mêmes proportions) ; il rapetisse
-- au-delà et grossit en deçà comme un objet du monde, entre un plancher et un plafond en pixels, et n'est plus dessiné
-- au-delà de MaxDistance studs. Plancher et plafond : hors de [LowerLimit, UpperLimit], la taille en studs est multipliée
-- par Factor (distance / limite), ce qui garde sa largeur en pixels (les propriétés DistanceLowerLimit et
-- DistanceUpperLimit du BillboardGui sont dépréciées et absentes des types : elles ne sont pas utilisées).
-- Le calcul dépend de l'écran (hauteur de la vue, champ de la caméra) : il se fait donc chez le client.
-- Aucune dépendance au chargement (banc hors Studio fourgonbb) : LiveFeatures et Config ne sont lus que dans On et Config.
--
-- API :
--   VanBillboard.On() -> boolean
--   VanBillboard.Config() -> table?                               Config/ArmoredVan.BillboardDistance
--   VanBillboard.PixelsPerStud(distance, viewportY, fov) -> number   pixels d'un stud vu à `distance` studs
--   VanBillboard.Plan(xScale, xOffset, yScale, yOffset, viewportX, viewportY, fov, settings) -> Plan?
--       taille d'origine du billboard (studs + pixels), écran en pixels, champ vertical en degrés ; nil : rien à faire
--   VanBillboard.Factor(lowerLimit, upperLimit, distance) -> number   multiplicateur de la taille en studs à cette distance de la caméra
--       (1 entre les deux limites)

type Settings = {
	MaxDistance: number,
	ReferenceDistance: number,
	MinWidthPixels: number,
	MaxWidthPixels: number,
	MaxWidthScreenShare: number,
}

type Plan = {
	Width: number, -- studs
	Height: number, -- studs
	MaxDistance: number, -- studs : plus dessiné au-delà
	LowerLimit: number, -- studs : en deçà, il ne grossit plus (plafond en pixels)
	UpperLimit: number, -- studs : au-delà, il ne rapetisse plus (plancher en pixels)
	MinPixels: number, -- largeur plancher retenue
	MaxPixels: number, -- largeur plafond retenue
}

local VanBillboard = {}

VanBillboard.Switch = "VanBillboardDistance"
VanBillboard.BarName = "VanHP" -- nom posé par ArmoredVanService sur la barre de vie et sur la jauge

function VanBillboard.Config(): any
	local armoredVan = require((script :: any).Parent.Config.ArmoredVan) :: any
	return armoredVan.BillboardDistance
end

function VanBillboard.On(): boolean
	local liveFeatures = require((script :: any).Parent.LiveFeatures) :: any
	return VanBillboard.Config() ~= nil and liveFeatures.On(VanBillboard.Switch) == true
end

-- Pixels·studs : largeur en pixels d'un stud vu à 1 stud (champ vertical `fov` en degrés, vue haute de `viewportY` px).
local function focal(viewportY: number, fov: number): number
	return viewportY / (2 * math.tan(math.rad(math.clamp(fov, 1, 170)) / 2))
end

function VanBillboard.PixelsPerStud(distance: number, viewportY: number, fov: number): number
	return focal(viewportY, fov) / math.max(distance, 1e-3)
end

function VanBillboard.Plan(
	xScale: number,
	xOffset: number,
	yScale: number,
	yOffset: number,
	viewportX: number,
	viewportY: number,
	fov: number,
	settings: Settings
): Plan?
	if viewportX <= 0 or viewportY <= 0 or settings.ReferenceDistance <= 0 then
		return nil
	end
	local k = focal(viewportY, fov)
	local perStud = k / settings.ReferenceDistance
	local width = xScale + xOffset / perStud
	local height = yScale + yOffset / perStud
	if width <= 0 or height <= 0 then
		return nil
	end
	local maxPixels = math.max(math.min(settings.MaxWidthPixels, settings.MaxWidthScreenShare * viewportX), 1)
	local minPixels = math.clamp(settings.MinWidthPixels, 1, maxPixels)
	return {
		Width = width,
		Height = height,
		MaxDistance = settings.MaxDistance,
		LowerLimit = width * k / maxPixels,
		UpperLimit = width * k / minPixels,
		MinPixels = minPixels,
		MaxPixels = maxPixels,
	}
end

function VanBillboard.Factor(lowerLimit: number, upperLimit: number, distance: number): number
	if distance > upperLimit then
		return distance / upperLimit
	elseif distance < lowerLimit then
		return math.max(distance, 1e-3) / lowerLimit
	end
	return 1
end

return VanBillboard
