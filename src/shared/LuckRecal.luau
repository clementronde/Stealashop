--!strict
-- LuckRecal (Cantin, 17/12 tard ; Features.LuckRecalLockpick / LuckRecalLockpickDev) : la chance des colis de rayon recalée
-- sur l'avant-crochetage. Le crochetage (L-604) ajoute + 1,5 par réussite, + 6 au plus, à TOUTES les ouvertures d'un colis
-- de rayon : les tables de rareté et de poids, réglées avant lui, donnaient donc bien plus qu'avant. Cantin : « lorsque le
-- joueur arrive à faire toutes les réussites sur le crochetage, on revient sur les mêmes valeurs qu'avant que le crochetage
-- existait … On ne ment pas sur le gain de chance. C'est juste qu'on réajuste la chance. »
--
-- Rien ne change dans les règles de chance (table du ×N, Server Luck, chance perso, cadeau du groupe, crochetage, textes
-- et chance affichée). Seule la TRADUCTION de la chance en rareté et en poids change, pour le tirage d'un colis de rayon
-- qui sort d'une série de crochetage :
--
--   chance du tirage = base × finale ÷ maximale
--     base      chance de l'ouverture avant le crochetage (OpenLuck.Combine) ;
--     finale    chance après la série (Shared/Lockpick.OpenLuck(base, réussites) : base + 1,5 par réussite) ;
--     maximale  chance avec toutes les réussites (Lockpick.OpenLuck(base, Lockpick.OpenSteps()) : base + 6).
--   Toutes les réussites : chance du tirage = base, exactement le tirage d'avant le crochetage, pour tout le monde (joueur
--   ordinaire comme joueur qui a payé : l'avantage d'un boost est celui d'avant le crochetage). Chaque réussite monte
--   toujours la chance du tirage, du même pas. Moins de réussites : sous la base, donc parfois sous ×1 (base ×1, aucune
--   réussite : ×1/7) ; une chance sous ×1 RETIRE du poids aux raretés au-dessus de la caisse et aux paliers lourds, là où
--   une chance au-dessus de ×1 en ajoute (LuckRecal.Boost, lu par Config/ShelfBoxes.ContentWeights et Shared/ItemWeight).
--
-- Pas de série de crochetage (interrupteur LockpickOnOpen coupé, tuto, contenu imposé, camions, fourgon, roue, caisse
-- exclusive, colis offerts) : rien ne change, StoreHeistService n'appelle DrawLuck qu'après une série.
-- Interrupteur coupé : DrawLuck rend la chance finale et Boost traite une chance sous ×1 comme ×1, comme avant.
--
--   LuckRecal.On() -> boolean                 l'interrupteur, lu maintenant (Shared/LiveFeatures, sinon le fichier)
--   LuckRecal.DrawLuck(base, final) -> number chance à passer au tirage de rareté et de poids après une série
--   LuckRecal.Boost(luck) -> number           multiplicateur des raretés et paliers aidés par la chance `luck`
-- Banc : tools/ironix/bancs/luckrecal-banc.

local FEATURE = "LuckRecalLockpick"

local LuckRecal = {}

local function finite(value: any): boolean
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

-- Module voisin de Shared (absent du faux arbre d'un banc : nil).
local function sibling(name: string): any
	local ok, result = pcall(function(): any
		local module = script.Parent:FindFirstChild(name)
		return if module ~= nil then (require(module :: any) :: any) else nil
	end)
	return if ok and type(result) == "table" then result else nil
end

local function fileOn(): boolean
	local ok, on = pcall(function(): boolean
		local folder = script.Parent.Config
		local features = require(folder.Features) :: any
		if features[FEATURE] == true then
			return true
		end
		if features[FEATURE .. "Dev"] ~= true then
			return false
		end
		return (require(folder.ProductIds) :: any).IsDev == true
	end)
	return ok and on == true
end

function LuckRecal.On(): boolean
	local live = sibling("LiveFeatures")
	if live ~= nil and type(live.On) == "function" then
		local ok, on = pcall(live.On, FEATURE)
		return ok and on == true
	end
	return fileOn()
end

function LuckRecal.DrawLuck(base: number, final: number): number
	if not finite(base) or not finite(final) or base <= 0 or final < base or not LuckRecal.On() then
		return final
	end
	local rule = sibling("Lockpick")
	if rule == nil then
		return final
	end
	local ok, top = pcall(function(): any
		return (rule.OpenLuck :: any)(base, (rule.OpenSteps :: any)())
	end)
	if not ok or not finite(top) or top <= base then
		return final -- le crochetage n'ajoute rien : rien à recaler
	end
	return base * math.min(final, top) / top
end

function LuckRecal.Boost(luck: any): number
	if not finite(luck) or luck <= 0 then
		return 1
	end
	if luck >= 1 then
		return luck
	end
	return if LuckRecal.On() then luck else 1
end

return table.freeze(LuckRecal)
