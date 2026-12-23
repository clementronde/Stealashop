--!strict
-- Retrait des auras (L-645 ; proposition de Clément, décision de Cantin du 07/12 : « ok, retirer », avec sa compensation :
-- « le bonus et le prix de l'aura de chaque zone passent sur les armes de cette zone, pour garder les temps de zone »).
-- Interrupteur Features.AurasRemoved / AurasRemovedDev, dans Config/LiveFeatures.Hot : chaque fonction relit
-- l'interrupteur à chaque appel (surcharges sans republier de Shared/LiveFeatures), côté serveur comme côté client.
--
-- Allumé :
--   - plus d'aura achetable ni équipable (refus du serveur : ShopService, CosmeticService), plus d'effet d'aura visible ni
--     de multiplicateur d'aura dans les dégâts (l'aura équipée compte comme aucune : CosmeticService, ToolService) ; la
--     boutique d'auras ne montre que les trails (AuraShopController) ; l'étape 8 du tuto (acheter une aura) est sautée ;
--   - compensation (V0 de Cantin) : une arme de la zone z (Config/Tools, TargetZones[1]) a la puissance P × M(z), M(z) =
--     multiplicateur de l'aura du kit de la zone z (Config/Zones, Kit[2] ; zone sans aura : 1), soit ×1, ×2, ×3, ×5, ×8 et
--     ×20 ; l'arme du kit de z (Kit[1]) coûte en plus le prix de cette aura (table active de Config/Economy). AdvisedDamage
--     (arme × aura du kit, Config/Zones) et tous les PV de vitrine ne changent pas : l'arme du kit compensée a la force du
--     kit d'avant. Tout est lu dans Config/Zones, Config/Tools et Config/Cosmetics, aucun nombre recopié ;
--   - ce qui donnait une aura donne son prix en argent (AuraCash : récompenses de zone de l'index, exclusif de la
--     semaine), ou rien quand l'aura n'est pas un objet de la boutique (aura du classement hebdomadaire) ;
--   - sauvegarde gardée telle quelle (Cosmetics.Auras, Cosmetics.EquippedAura), sans effet ; rien n'est remboursé.
-- Coupé : chaque fonction rend la valeur d'avant (Power et Price de Config/Tools, multiplicateur de l'aura) : le jeu
-- d'aujourd'hui, identique.
--
-- API (serveur et client) :
--   AuraMerge.On() -> boolean                       Features.AurasRemoved, ou AurasRemovedDev dans le jeu DEV et TEST
--                                                   (Config/ProductIds.IsDev) ; sans Config/Features : coupé
--   AuraMerge.ZoneAura(zone) -> Cosmetic?           aura du kit de la zone (nil : zone 1 ou zone inconnue)
--   AuraMerge.ZoneMultiplier(zone) -> number        son multiplicateur (Cosmetics.NoneMultiplier sans aura)
--   AuraMerge.KitAura(toolId) -> Cosmetic?          aura du kit dont `toolId` est l'arme (nil : pas une arme de kit)
--   AuraMerge.ToolPower(tool) -> number             puissance de l'arme en jeu : Power, × ZoneMultiplier(sa zone) si On
--   AuraMerge.ToolExtraPrice(tool) -> number        prix ajouté à l'arme : celui de KitAura(tool.Id) si On, sinon 0
--   AuraMerge.ToolPrice(tool) -> number             prix de l'arme en jeu : Price + ToolExtraPrice
--   AuraMerge.AuraMultiplier(multiplier) -> number  M aura d'un coup : 1 si On, sinon `multiplier`
--   AuraMerge.AuraCash(cosmeticId) -> number?       si On et que l'Id est une aura (ancienne comprise, Cosmetics.Current) :
--                                                   son prix (table active), l'argent qui la remplace ; nil sinon
--   AuraMerge.OnChanged(fn) -> () -> ()             fn() à chaque changement de l'interrupteur sur ce serveur ou ce
--                                                   client (Shared/LiveFeatures.OnChanged) ; rend la déconnexion

local DeepFreeze = require(script.Parent.DeepFreeze)
local Cosmetics = require(script.Parent.Cosmetics)
local Zones = require(script.Parent.Zones)

type Cosmetic = Cosmetics.Cosmetic
-- Ce que les fonctions lisent d'une arme (Config/Tools.Tool).
type ToolLike = { Id: string, Power: number, Price: number, TargetZones: { number } }

-- Noms de l'interrupteur dans Config/Features (et Shared/LiveFeatures.OnChanged).
local SWITCH = "AurasRemoved"
local SWITCH_DEV = "AurasRemovedDev"

-- Aura du kit de chaque zone et de chaque arme de kit, lues dans Config/Zones (Kit = { arme, aura }) ; les anciennes Id
-- des kits (Spark, Flame, Lightning, Plasma, Royal) gardent leur multiplicateur et le prix de leur équivalente.
local zoneAura: { [number]: Cosmetic } = {}
local kitAura: { [string]: Cosmetic } = {}
for index, zone in Zones do
	local auraId = zone.Kit[2]
	local aura = if auraId ~= nil then Cosmetics.ById[auraId] else nil
	if aura ~= nil and aura.Kind == "Aura" then
		zoneAura[index] = aura
		-- 23/12 : une zone qui garde l'aura de la zone d'avant (Royal, zones 7 à 12) ne la fait pas repayer avec son arme.
		if zoneAura[index - 1] ~= aura then
			kitAura[zone.Kit[1]] = aura
		end
	end
end

-- Config/Features et Config/ProductIds lus à la demande et protégés (bancs à liste de modules fixe : sans eux, coupé),
-- comme Config/Tutorial.V3On : `features` est la table vivante de Shared/LiveFeatures dans un jeu lancé, relue à chaque appel.
local function optionalSibling(name: string): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild(name)
	end)
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return result
		end
	end
	return nil
end

local features: any = nil
local isDev: boolean? = nil

local AuraMerge = {}

function AuraMerge.On(): boolean
	if features == nil then
		features = optionalSibling("Features") or {}
	end
	if features[SWITCH] == true then
		return true
	end
	if features[SWITCH_DEV] ~= true then
		return false
	end
	if isDev == nil then
		local ids = optionalSibling("ProductIds")
		isDev = ids ~= nil and ids.IsDev == true
	end
	return isDev == true
end

function AuraMerge.ZoneAura(zone: number): Cosmetic?
	return zoneAura[zone]
end

function AuraMerge.ZoneMultiplier(zone: number): number
	local aura = zoneAura[zone]
	return if aura ~= nil then aura.Multiplier else Cosmetics.NoneMultiplier
end

function AuraMerge.KitAura(toolId: string): Cosmetic?
	return kitAura[toolId]
end

function AuraMerge.ToolPower(tool: ToolLike): number
	if not AuraMerge.On() then
		return tool.Power
	end
	return tool.Power * AuraMerge.ZoneMultiplier(tool.TargetZones[1])
end

function AuraMerge.ToolExtraPrice(tool: ToolLike): number
	local aura = kitAura[tool.Id]
	if aura == nil or not AuraMerge.On() then
		return 0
	end
	return aura.Price
end

function AuraMerge.ToolPrice(tool: ToolLike): number
	return tool.Price + AuraMerge.ToolExtraPrice(tool)
end

function AuraMerge.AuraMultiplier(multiplier: number): number
	return if AuraMerge.On() then Cosmetics.NoneMultiplier else multiplier
end

function AuraMerge.AuraCash(cosmeticId: string): number?
	if not AuraMerge.On() then
		return nil
	end
	local def = Cosmetics.ById[Cosmetics.Current(cosmeticId)]
	if def == nil or def.Kind ~= "Aura" then
		return nil
	end
	-- 22/12 (Features.EarlyPrices) : le prix du début baisse, pas la récompense (Economy.AuraRewardCash).
	local ok, kept = pcall(function(): any
		return (require :: any)(script.Parent:FindFirstChild("Economy")).AuraRewardCash[def.Id]
	end)
	return if ok and type(kept) == "number" then kept else def.Price
end

function AuraMerge.OnChanged(fn: () -> ()): () -> ()
	local ok, live = pcall(function(): any
		local module = script.Parent.Parent:FindFirstChild("LiveFeatures")
		return if module ~= nil then (require :: any)(module) else nil
	end)
	local subscribe: any = if ok and type(live) == "table" then (live :: any).OnChanged else nil
	local callable = type(subscribe) == "function"
	if not callable then
		return function() end
	end
	local disconnect: any = (subscribe :: any)(function(name: string)
		if name == SWITCH or name == SWITCH_DEV then
			fn()
		end
	end)
	return disconnect
end

export type AuraMerge = typeof(AuraMerge)

return DeepFreeze(AuraMerge)
