--!strict
-- InvisibleService (serveur ; L-832, décision de Cantin du 13/12 ; Features.InvisibleBoost / InvisibleBoostDev, lus au
-- chargement de Config/Boosts : entrée Invisible, Live et Ready). Effet du boost Robux « Invisible » : le reçu
-- (MonetizationService.Invisible, chemin idempotent commun : PurchaseId, PendingGrants) appelle Grant ; rien d'autre ne
-- l'appelle. Interrupteur coupé : Grant refuse, aucun attribut n'est jamais posé : exactement comme avant.
--
-- Règle (Config/Boosts.Invisible ; Cantin 13/12) : invisible pour les autres joueurs Duration s (120) depuis l'achat ; aucune
-- recharge, un rachat remet la fin à Duration s depuis ce rachat (pas de cumul). Le serveur ne fait que poser l'heure de
-- fin : attribut EndsAtAttribute (InvisibleEndsAt) du Player = heure serveur (Workspace:GetServerTimeNow) de la fin,
-- retiré à cette fin. Tout ce qui se voit est fait chez chaque client (InvisibleController : avatar, nom et titre cachés
-- aux autres, visible tant qu'il tient un objet, transparence pour lui-même, textes). Cantin 14/12 : caché AUSSI aux
-- vigiles, policiers et conducteurs tant qu'il ne tient ni ne porte d'objet (Hidden, lu par Guard/Invisible) ; coups, vols
-- et marques ne lisent rien d'ici. État perdu au départ du joueur ou à l'arrêt du serveur (V0, comme Guard/Sleep).
--
-- API (serveur) :
--   InvisibleService.Config -> Boost?                       l'entrée Invisible de Config/Boosts (nil : absente)
--   InvisibleService.Grant(player, gearSeconds?) -> (boolean, string)     invisible Duration s, ou fin remise à Duration s (rachat) ;
--                                                           false sans Config, coupé (Live faux) ou joueur absent. Sans yield
--   InvisibleService.EndsAt(player) -> number?              heure serveur de fin en cours, nil sinon
--   InvisibleService.Hidden(player) -> boolean              caché maintenant (fin pas passée, aucun objet tenu ni porté)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Boosts = require((ReplicatedStorage :: any).Shared.Config.Boosts) :: any

local KEY = "Invisible"
local HELD_ATTRIBUTE = "HeldItem" -- HeldItemService (Config/HeldItem.PlayerAttribute) : objet en main
local CARRYING_ATTRIBUTE = "Carrying" -- CarryService : objet porté (colis, objet volé)

-- Cantin 21/12 : l'équipement « Invisible » (Config/Gear, GearService) prête cet effet même quand le boost Robux est coupé.
-- Module absent (faux arbres des bancs) ou Features.Gear coupé : faux, comme avant.
local function gearOn(): boolean
	local ok, on = pcall(function(): any
		return ((require :: any)((ReplicatedStorage :: any).Shared.Config.Gear)).On()
	end)
	return ok and on == true
end

local InvisibleService = {}

InvisibleService.Config = (function(): any
	for _, boost in Boosts.List do
		if boost.Key == KEY then
			return boost
		end
	end
	return nil
end)()

local function positive(value: any): number
	return if type(value) == "number" and value == value and value > 0 and value < math.huge then value else 0
end

local function attributeName(): string?
	local cfg = InvisibleService.Config
	return if cfg ~= nil and type(cfg.EndsAtAttribute) == "string" then cfg.EndsAtAttribute else nil
end

function InvisibleService.EndsAt(player: Player): number?
	local name = attributeName()
	local endsAt = if name then player:GetAttribute(name) else nil
	if type(endsAt) == "number" and endsAt > Workspace:GetServerTimeNow() then
		return endsAt
	end
	return nil
end

-- L-832 (Cantin, 14/12) : caché maintenant, la règle des clients (InvisibleController.Hidden) : fin pas passée, ni objet en
-- main (HeldItem) ni objet porté (Carrying). Coupé (Live faux) : jamais. Lu par les vigiles (Guard/Invisible).
function InvisibleService.Hidden(player: Player): boolean
	local cfg = InvisibleService.Config
	if cfg == nil or InvisibleService.EndsAt(player) == nil or (cfg.Live ~= true and not gearOn()) then
		return false
	end
	return player:GetAttribute(HELD_ATTRIBUTE) == nil and player:GetAttribute(CARRYING_ATTRIBUTE) == nil
end

-- `gearSeconds` : durée de l'équipement (GearService seulement) ; sans elle, le boost Robux.
function InvisibleService.Grant(player: Player, gearSeconds: number?): (boolean, string)
	local cfg = InvisibleService.Config
	if cfg == nil then
		return false, `Config/Boosts sans {KEY}`
	end
	if cfg.Live ~= true and not (gearSeconds ~= nil and gearOn()) then
		return false, "coupé (Features.InvisibleBoost, InvisibleBoostDev en DEV)"
	end
	local duration = positive(gearSeconds or cfg.Duration)
	local name = attributeName()
	if duration <= 0 or name == nil then
		return false, `{KEY} mal réglé (Duration > 0, EndsAtAttribute)`
	end
	if player.Parent ~= Players then
		return false, "joueur absent"
	end
	local current = InvisibleService.EndsAt(player)
	if gearSeconds ~= nil and current ~= nil and current - Workspace:GetServerTimeNow() >= duration then
		return false, "déjà invisible plus longtemps"
	end
	local again = current ~= nil
	-- Un rachat pendant l'invisibilité remet la fin à `duration` s d'ici (pas de cumul).
	local endsAt = Workspace:GetServerTimeNow() + duration
	player:SetAttribute(name :: string, endsAt)
	task.delay(duration, function()
		-- Retiré à la fin, sauf si un rachat a posé une autre fin entre-temps.
		if player:GetAttribute(name :: string) == endsAt then
			player:SetAttribute(name :: string, nil)
		end
	end)
	return true, `invisible {duration} s{if again then ` (rachat : fin remise à {duration} s d'ici)` else ""}`
end

return InvisibleService
