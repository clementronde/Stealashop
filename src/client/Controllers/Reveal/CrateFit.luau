--!strict
-- Reveal/CrateFit (client, L-881 point 2, Clément 13/12 : « caisse trop plein écran » ; Features.RewardsUnboxTidy /
-- RewardsUnboxTidyDev, lu au début de chaque ouverture). Module d'aide de RevealController (sous-dossier : le Loader ne le
-- démarre pas). Mesuré dans le DEV (844 × 390 et PC) : sans le rig CAM_Reveal, la caméra de l'ouvreur restait à 6-7 studs
-- de la caisse et celle-ci prenait 88 à 93 % de la largeur de l'image. Ici : tant que la caisse dépasse WIDTH_MAX de la
-- largeur (ou HEIGHT_MAX de la hauteur) de l'image, de combien reculer la caméra, dans l'axe de sa visée, pour revenir à
-- WIDTH (ou HEIGHT). Purement local et visuel : caméra seule, ni remote, ni argent.
--
-- API :
--   CrateFit.Enabled() -> boolean       l'interrupteur, dans ce jeu (X, ou XDev dans le jeu DEV) ; modules absents : false
--   CrateFit.Back(camPos, look, right, up, corners, tanHalf, aspect) -> number
--       studs de recul (0 : la caisse tient déjà) ; corners : les 8 coins de la caisse ; tanHalf : tan(champ vertical / 2) ;
--       aspect : largeur / hauteur de l'image.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CrateFit = {}

-- V0 (L-881, Clément : « 50 à 60 % de la largeur ») : au-delà de WIDTH_MAX, recul jusqu'à WIDTH ; sur un écran étroit (ou
-- une caisse haute) la hauteur borne aussi : au-delà de HEIGHT_MAX, recul jusqu'à HEIGHT. Recul au plus MAX_FACTOR × la
-- distance de la caisse (la caisse à 1 / (1 + MaxFactor) de sa taille à l'écran au pire).
local WIDTH_MAX: number = 0.6
local WIDTH: number = 0.55
local HEIGHT_MAX: number = 0.8
local HEIGHT: number = 0.75
local MAX_FACTOR: number = 2
local NEAR = 0.05 -- studs : un coin plus près (ou derrière la caméra) compte à cette profondeur

local switch: (() -> boolean)? = nil

function CrateFit.Enabled(): boolean
	if switch == nil then
		local ok, fn = pcall(function(): () -> boolean
			local config = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config")
			local features = require(config:WaitForChild("Features")) :: any
			local ids = config:FindFirstChild("ProductIds")
			local isDev = false
			if ids ~= nil and ids:IsA("ModuleScript") then
				local okIds, result = pcall(require, ids :: any)
				isDev = okIds and type(result) == "table" and (result :: any).IsDev == true
			end
			return function(): boolean
				return features.RewardsUnboxTidy == true or (features.RewardsUnboxTidyDev == true and isDev)
			end
		end)
		switch = if ok and type(fn) == "function" then fn else function(): boolean
			return false
		end
	end
	local read = switch :: () -> boolean
	return read()
end

function CrateFit.Back(camPos: Vector3, look: Vector3, right: Vector3, up: Vector3, corners: { Vector3 }, tanHalf: number, aspect: number): number
	if #corners == 0 or tanHalf <= 0 or aspect <= 0 then
		return 0
	end
	local minX: number, maxX: number, minY: number, maxY: number = math.huge, -math.huge, math.huge, -math.huge
	local depth: number = 0
	for _, corner in corners do
		local rel = corner - camPos
		local z = math.max(rel:Dot(look), NEAR)
		depth += rel:Dot(look)
		local x = rel:Dot(right) / (z * tanHalf * aspect)
		local y = rel:Dot(up) / (z * tanHalf)
		if x < minX then
			minX = x
		end
		if x > maxX then
			maxX = x
		end
		if y < minY then
			minY = y
		end
		if y > maxY then
			maxY = y
		end
	end
	depth /= #corners -- profondeur du centre de la caisse
	if depth <= NEAR then
		return 0
	end
	local width: number = (maxX - minX) / 2 -- part de la largeur de l'image (1 = toute)
	local height: number = (maxY - minY) / 2
	if width <= WIDTH_MAX and height <= HEIGHT_MAX then
		return 0
	end
	local need: number = math.max(width / WIDTH, height / HEIGHT, 1)
	return math.min(depth * (need - 1), depth * MAX_FACTOR)
end

return CrateFit
