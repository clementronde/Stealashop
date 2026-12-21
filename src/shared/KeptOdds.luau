--!strict
-- KeptOdds (Cantin 18/12 et 21/12 : « les items sur le présentoir mettent une chance sur N, et ce N ne correspond pas à la
-- chance sur N qu'on a eue quand on a eu l'item dans un colis » ; Features.ItemKeepsOdds / ItemKeepsOddsDev). L'objet garde
-- le N du « 1 IN N » que son ouverture a montré (cote du plan, à l'échelle de la zone de Shared/ZoneLuckScale).
--   Trajet : Content.Odds (StoreHeistService.startReveal) → payload NPCItem.Odds → Items[uid].Odds (UnboxService ; colis de
--   zone offert et caisse exclusive aussi) → copié au vol (PvPService), gardé à la renaissance → attribut Attribute du
--   modèle exposé (DisplayService) → grand socle (VfxController). Le serveur seul l'écrit ; affichage seulement : ni
--   revenu, ni tirage, ni prix ne le lisent.
--   Champ absent (objet d'avant, donné par un admin, coffre d'événement sans « 1 IN N ») : cote de Shared/ItemOdds, comme avant.
-- Coupé : rien n'est écrit ni montré ; une cote déjà gardée reste dans le profil et suit l'objet.
--
--   KeptOdds.On() -> boolean
--   KeptOdds.Sanitize(value) -> number?              entier de 2 à Max, sinon nil (une cote au-delà est ramenée à Max)
--   KeptOdds.Shown(oneIn, scaleZone?) -> number?     le N montré à l'ouverture pour la cote `oneIn` ; nil : coupé, illisible
--   KeptOdds.Gift(percent, zone) -> number?          colis de zone offert : `percent` = sa chance montrée (pour cent)

local Shared = script.Parent

local KeptOdds = {
	Attribute = "OpenedOdds",
	Max = 1e15, -- V0 : bien au-dessus de l'échelle de la zone 6 (500 milliards), sous 2^53 (entier exact)
}

local MIN = 2 -- « 1/1 ça n'existe pas » (Cantin, 11/12), comme Formulas.UnboxOdds

function KeptOdds.On(): boolean
	local ok, on = pcall(function(): any
		return (require(Shared:FindFirstChild("LiveFeatures") :: any) :: any).On("ItemKeepsOdds")
	end)
	return ok and on == true
end

function KeptOdds.Sanitize(value: any): number?
	if type(value) ~= "number" or value ~= value or value < 1 or value == math.huge then
		return nil
	end
	return math.clamp(math.round(value), MIN, KeptOdds.Max)
end

function KeptOdds.Shown(oneIn: any, scaleZone: number?): number?
	local raw = KeptOdds.Sanitize(oneIn)
	if raw == nil or not KeptOdds.On() then
		return nil
	end
	if scaleZone == nil then
		return raw
	end
	local ok, scaled = pcall(function(): any
		return (require(Shared:FindFirstChild("ZoneLuckScale") :: any) :: any).odds(scaleZone, oneIn)
	end)
	return if ok then KeptOdds.Sanitize(scaled) else raw
end

function KeptOdds.Gift(percent: any, zone: any): number?
	if type(percent) ~= "number" or not (percent > 0) or not KeptOdds.On() then
		return nil
	end
	local ok, shown = pcall(function(): any
		local Formulas = require(Shared.Config.Formulas) :: any
		local oneIn = Formulas.UnboxOdds(math.min(percent / 100, 1))
		local module = Shared:FindFirstChild("ZoneLuckScale")
		local scale: any = if module then require(module :: any) else nil
		return KeptOdds.Shown(oneIn, if scale and scale.on() then scale.zone(zone) else nil)
	end)
	return if ok then shown else nil
end

return KeptOdds
