--!strict
-- PvP/ShopAttack (L-800 a et b, Clément 12/12, vu en PROD : « dès qu'un joueur commence à taper la vitre de ta boutique, il
-- passe en rouge et le propriétaire peut le frapper » ; « il est projeté très loin dans la map »). Module d'aide, dans un
-- sous-dossier de Services : le Loader ne le charge pas comme un service. Il ne requiert aucun service : PvPService le lit.
-- Absent (faux arbre d'un banc ancien) : les deux règles sont coupées, comme avant.
--
-- Interrupteurs, relus à chaque appel (Config/LiveFeatures.Hot : rallumables sans republier) :
--   - Features.ShopAttackerMark / …Dev : le marquage de L-605 (PvPService, « Marquage du casseur » : contour rouge chez le
--     propriétaire, batte du propriétaire partout) sans le reste de L-605 (Features.ShopDefenseMark) ; marque de
--     PvP.AttackerMarkDuration s après le dernier coup compté sur la porte ;
--   - Features.ShopDefenseFling / …Dev : le coup « Intruder » du propriétaire projette l'attaquant en ragdoll
--     (BatService.Fling) vers l'extérieur de la parcelle, PvP.DefenseFling.Distance studs environ.
--
-- API (serveur, sans yield) :
--   ShopAttack.MarkOn() -> boolean
--   ShopAttack.FlingOn() -> boolean
--   ShopAttack.MarkDuration(fallback) -> number        PvP.AttackerMarkDuration avec MarkOn(), sinon `fallback`
--   ShopAttack.Direction(center, target, fallback?) -> Vector3?
--       direction à plat (unitaire) du centre de la parcelle `center` vers `target` ; trop près : `fallback` à plat ; nil si
--       aucune des deux n'a de longueur
--   ShopAttack.FlingSettings() -> (distance, airTime)   PvP.DefenseFling (V0 60 studs, 0,6 s)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ShopAttack = {}

local function load(name: string): any
	local ok, result = pcall(function(): any
		local module = (ReplicatedStorage :: any).Shared.Config:FindFirstChild(name)
		return if module ~= nil and module:IsA("ModuleScript") then (require :: any)(module) else nil
	end)
	return if ok and type(result) == "table" then result else nil
end
local Features: any = load("Features")
local PvP: any = load("PvP")
local ids: any = load("ProductIds")
local IN_DEV_GAME = ids ~= nil and ids.IsDev == true

-- Valeurs de repli si Config/PvP n'a pas encore ces lignes (faux arbre d'un banc) : celles du 12/12.
local DEFAULT_MARK = 20
local DEFAULT_DISTANCE = 60
local DEFAULT_AIR = 0.6
local EPSILON = 1e-3

local function on(name: string): boolean
	local features = Features
	return features ~= nil and (features[name] == true or (IN_DEV_GAME and features[name .. "Dev"] == true))
end

function ShopAttack.MarkOn(): boolean
	return on("ShopAttackerMark")
end

function ShopAttack.FlingOn(): boolean
	return on("ShopDefenseFling")
end

function ShopAttack.MarkDuration(fallback: number): number
	if not ShopAttack.MarkOn() then
		return fallback
	end
	local seconds = if PvP ~= nil then PvP.AttackerMarkDuration else nil
	return if type(seconds) == "number" and seconds > 0 then seconds else DEFAULT_MARK
end

local function flatUnit(v: Vector3?): Vector3?
	if v == nil then
		return nil
	end
	local f = Vector3.new(v.X, 0, v.Z)
	return if f.Magnitude > EPSILON then f.Unit else nil
end

function ShopAttack.Direction(center: Vector3, target: Vector3, fallback: Vector3?): Vector3?
	return flatUnit(target - center) or flatUnit(fallback)
end

function ShopAttack.FlingSettings(): (number, number)
	local fling = if PvP ~= nil then PvP.DefenseFling else nil
	local distance = if type(fling) == "table" and type(fling.Distance) == "number" and fling.Distance > 0
		then fling.Distance
		else DEFAULT_DISTANCE
	local air = if type(fling) == "table" and type(fling.AirTime) == "number" and fling.AirTime > 0 then fling.AirTime else DEFAULT_AIR
	return distance, air
end

return ShopAttack
