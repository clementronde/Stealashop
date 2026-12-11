--!strict
-- L-731 (Clément et Cantin, 10/12) : la Server Luck s'achète en escalier. Le ×4 (ServerLuck4) ne s'achète que si un ×2
-- au moins TOURNE sur ce serveur (attribut ServerLuck du Workspace ≥ 2), le ×8 (ServerLuck8) que si un ×4 au moins tourne
-- (≥ 4). C'est l'état du serveur : un ×2 acheté par un autre joueur compte, un ×8 en cours aussi. Réglages :
-- Config/Monetization.ServerLuck.Stairs. Features.ServerLuckStairs (partout) ou ServerLuckStairsDev (jeu DEV, TEST, LAB :
-- Config/ProductIds.IsDev), lus à chaque appel (LiveFeatures.Hot). Coupé : aucune règle, comme avant.
--
-- Qui s'en sert :
--   RobuxShopController (client) : carte grisée et prix remplacé par Stairs.LockedText tant que la règle manque ; achat du
--     ×4 et du ×8 demandé au serveur (remote PromptServerLuck) au lieu d'ouvrir la fenêtre d'achat lui-même ;
--   MonetizationService (serveur) : refuse la demande AVANT toute fenêtre d'achat si la tranche qui tourne (sa file, pas
--     l'attribut) n'atteint pas le palier, message Stairs.Refused ; un reçu déjà payé est TOUJOURS livré (V0 : on ne
--     prend jamais de Robux pour rien ; la règle ne vaut qu'à l'ouverture de la fenêtre).
--
-- Fonctions (sans yield, ne lèvent jamais) :
--   ServerLuckStairs.On() -> boolean
--   ServerLuckStairs.Need(key) -> number?            facteur qui doit tourner pour acheter l'offre `key` ; nil : aucune
--                                                    règle (autre offre, ou interrupteur coupé)
--   ServerLuckStairs.Missing(key, running) -> number?  le facteur qui manque (Need) si `running` (facteur en cours, nil
--                                                    = aucun) ne l'atteint pas ; nil : achat permis
--   ServerLuckStairs.HideNext(key, running) -> boolean  carte à cacher (palier manquant et ServerLuckHideNext[Dev] allumé)
--   ServerLuckStairs.Running() -> number?            facteur en cours d'après l'attribut du Workspace (client)

local Workspace = game:GetService("Workspace")

local Config = script.Parent.Config
local Features = require(Config.Features) :: any
local Monetization = require(Config.Monetization) :: any

local isDev = false
pcall(function()
	isDev = (require(Config.ProductIds) :: any).IsDev == true
end)

local ServerLuckStairs = {}

local function finite(value: any): boolean
	return type(value) == "number" and value == value and math.abs(value) < math.huge
end

function ServerLuckStairs.On(): boolean
	return Features.ServerLuckStairs == true or (Features.ServerLuckStairsDev == true and isDev)
end

function ServerLuckStairs.Need(key: any): number?
	if type(key) ~= "string" or not ServerLuckStairs.On() then
		return nil
	end
	local stairs = Monetization.ServerLuck.Stairs
	local needs = if type(stairs) == "table" then stairs.Needs else nil
	local need = if type(needs) == "table" then needs[key] else nil
	return if finite(need) and need > 1 then need else nil
end

function ServerLuckStairs.Missing(key: any, running: any): number?
	local need = ServerLuckStairs.Need(key)
	if need == nil then
		return nil
	end
	local now = if finite(running) then running else 0
	return if now >= need then nil else need
end

-- Features.ServerLuckHideNext (partout) ou ServerLuckHideNextDev (jeu DEV) : Cantin 11/12, la carte de l'offre `key` (×4,
-- ×8) n'est pas montrée tant que son palier (Missing) ne tourne pas ; il faut aussi que l'escalier soit allumé.
function ServerLuckStairs.HideNext(key: any, running: any): boolean
	if Features.ServerLuckHideNext ~= true and not (Features.ServerLuckHideNextDev == true and isDev) then
		return false
	end
	return ServerLuckStairs.Missing(key, running) ~= nil
end

function ServerLuckStairs.Running(): number?
	local value = Workspace:GetAttribute(Monetization.ServerLuck.Attribute)
	return if finite(value) then value :: any else nil
end

return ServerLuckStairs
