--!strict
-- Objet convoité (L-1007, idée de Clément du 22/12, accord de Cantin ; Features.CovetedItems / CovetedItemsDev) : chaque objet
-- compte les vols réussis entre joueurs (Items[uid].Coveted, écrit par CovetedService). Visuel seulement : ni argent, ni
-- vitesse, ni prix.
--   Coveted.On() -> boolean                 interrupteur, lu à chaque appel
--   Coveted.CountOf(item) -> number         vols comptés de cet objet du profil ; champ absent ou illisible : 0
--   Coveted.TierOf(count) -> number         palier 0 à 3
--   Coveted.Mark(model, item)               serveur : attributs du modèle qui montre l'objet ; coupé ou jamais volé : aucun

local DeepFreeze = require(script.Parent.DeepFreeze)

local Coveted = {}

Coveted.Tiers = { 3, 5, 10 } -- Clément 22/12 : vols pour les paliers 1, 2 et 3
-- Attributs du modèle : nombre de vols (absent = 0) et palier (absent = 0).
Coveted.CountAttribute = "StolenCount"
Coveted.TierAttribute = "StolenTier"
-- V0 : voleurs gardés par objet et par jour ; au-delà, un nouveau voleur ne compte plus ce jour-là (borne du profil, environ
-- 400 octets par objet). Le dernier palier est déjà atteint bien avant.
Coveted.MaxThieves = 20
-- Client (CovetedFxController) : ReplicatedStorage/Assets/FX/FX_Coveted_<palier>, noms proposés à Clément.
Coveted.FxPrefix = "FX_Coveted_"
Coveted.MaxFires = 4 -- Clément 23/12 : au plus 4 feux à la fois, les plus proches ; les autres gardent le texte seul
-- V0 : un objet ne prend la place d'un feu allumé que s'il est plus proche de FireSwapMargin studs (le flottement des objets,
-- ±0,3 stud, ferait sinon clignoter deux objets aussi proches).
Coveted.FireSwapMargin = 1

function Coveted.On(): boolean
	local ok, on = pcall(function(): any
		return ((require :: any)(script.Parent.Parent:FindFirstChild("LiveFeatures"))).On("CovetedItems")
	end)
	return ok and on == true
end

function Coveted.CountOf(item: any): number
	local mark = if type(item) == "table" then item.Coveted else nil
	local count = if type(mark) == "table" then mark.Count else nil
	return if type(count) == "number" and count >= 1 and count < math.huge then math.floor(count) else 0
end

function Coveted.TierOf(count: number): number
	local tier = 0
	for index, needed in Coveted.Tiers do
		if count >= needed then
			tier = index
		end
	end
	return tier
end

function Coveted.Mark(model: Instance, item: any)
	local count = Coveted.CountOf(item)
	if count > 0 and Coveted.On() then
		model:SetAttribute(Coveted.CountAttribute, count)
		model:SetAttribute(Coveted.TierAttribute, Coveted.TierOf(count))
	end
end

return DeepFreeze(Coveted)
