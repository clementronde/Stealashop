--!strict
-- Potions (liaison L-085 et L-097 point 4). Décision de Clément du 2026-11-08 : « trouvées par terre dans les
-- zones : Speed ×2 pendant quelques minutes, Invisibility, Money ×2… », validée le jour même. Modèles :
-- ReplicatedStorage/Assets/Potions/POT_<Id> (Root en PrimaryPart, Glass, Liquid avec Glow et Bubbles, Cork,
-- Emblem ; attribut Idle = "SpinBob"). Tout le reste est V0 proposé, absent du doc, à valider avec Clément.
--
-- Contrat partagé entre le serveur (PotionService) et le client (PotionController) :
--   - potions PERSONNELLES (V0) : chaque joueur a les siennes dans le couloir des zones, vues de lui seul ; le
--     serveur tire le type et la place, le client montre le modèle et détecte le contact ;
--   - remotes PotionSpawned(uid, potionId, position) et PotionRemoved(uid), du serveur vers ce joueur seul ;
--     PickPotion(uid), du client vers le serveur (le serveur vérifie la distance) ;
--   - effet actif : attribut du joueur AttributePrefix .. Id (« Potion_Money »…) = heure serveur de fin
--     (workspace:GetServerTimeNow()), retiré à la fin ; une potion du même type ajoute sa durée à ce qui reste.
--   - vague 33 (demande de Cantin du 2026-11-13) : une potion ramassée va dans l'INVENTAIRE (champ facultatif
--     PotionStock du profil, [Id] = nombre, MaxStock au plus par type) ; le joueur la boit quand il veut par le
--     remote UsePotion(potionId), qui lance l'effet ci-dessus. Stock montré au client par l'attribut du Player
--     StockAttributePrefix .. Id (« PotionStock_Money » = nombre, 0 compris, posé au chargement du profil).
-- Arbre de compétences (Config/SkillTree) : PotionLuck rapproche les apparitions, PotionTime allonge les durées.

local DeepFreeze = require(script.Parent.DeepFreeze)

-- Rééquilibrage v2 (Cantin, 2026-11-14) : la potion de vitesse (Speed, ×2 sur la marche) est retirée du jeu.
-- Un stock « Speed » resté dans un profil (PotionStock) est ignoré : il ne se montre pas et ne se boit pas.
export type PotionId = "Money" | "Strength" | "Invisibility"

export type Potion = {
	Id: PotionId,
	Model: string, -- modèle de Clément dans Assets/Potions
	DisplayName: string, -- texte du jeu (anglais)
	Multiplier: number?, -- revenu ou dégâts ; nil pour l'invisibilité
	Duration: number, -- secondes (avant PotionTime)
	Weight: number, -- poids du tirage du type
}

local List: { Potion } = {
	-- ×2 : Clément (L-085). Durée V0.
	{ Id = "Money", Model = "POT_Money", DisplayName = "Money", Multiplier = 2, Duration = 120, Weight = 25 },
	-- Dégâts d'un coup ×1,5 (Cantin, 2026-11-14 ; avant ×2). Elle n'entre dans aucun calcul de seuil ni de PV
	-- (Config/Zones) : avec elle, un joueur seul ne casse toujours pas une vitrine de la dernière zone.
	{ Id = "Strength", Model = "POT_Strength", DisplayName = "Strength", Multiplier = 1.5, Duration = 120, Weight = 25 },
	-- Effet V0 : les autres joueurs ne te voient presque plus et les vigiles de nuit ne te repèrent pas.
	{ Id = "Invisibility", Model = "POT_Invisibility", DisplayName = "Invisibility", Duration = 60, Weight = 15 },
}

local ById: { [string]: Potion } = {}
for _, potion in List do
	ById[potion.Id] = potion
end

-- L-738 (Clément « Potion retiré du v1 », Cantin 10/12) : Features.Potions, valeur EN VIGUEUR pour ce serveur (dans un jeu
-- lancé, Config/Features est la table vivante de Shared/LiveFeatures, profil V1Candidate compris), lue une fois ici, au
-- chargement (pris au prochain serveur). Seul false éteint : interrupteur absent ou Features illisible (bancs à liste
-- de modules fixe) = potions allumées, comme avant.
local ON_HERE: boolean = (function(): boolean
	local ok, value = pcall(function(): any
		return (require(script.Parent.Features) :: any).Potions
	end)
	return not ok or value ~= false
end)()

local Potions = {
	-- false : potions retirées de ce serveur (PotionService, PotionController, InventoryController, Config/SkillTree,
	-- Config/Quests ; voir Features.Potions).
	On = ON_HERE,
	List = List,
	ById = ById,
	AttributePrefix = "Potion_",
	MaxPerPlayer = 3, -- V0 : potions à lui en même temps dans le couloir
	SpawnEvery = 45, -- V0 : secondes entre deux apparitions pour un joueur (× l'effet de PotionLuck)
	Lifetime = 180, -- V0 : une potion pas ramassée disparaît au bout de ce temps
	PickupRadius = 4, -- V0 : studs, contact détecté par le client
	PickupMaxDistance = 10, -- V0 : studs, vérifié par le serveur (latence comprise)
	-- Vague 33 (inventaire des potions) :
	StockAttributePrefix = "PotionStock_", -- attribut du Player : potions de ce type dans l'inventaire
	MaxStock = 5, -- V0 : potions d'un même type dans l'inventaire ; au plafond, la potion reste par terre
	-- V0 proposé (Cantin, 23/11 ; audit a271 point 13) : sans rue « Street » dans la map, PotionService arrête de
	-- parcourir le Workspace après ce nombre de recherches vaines d'affilée (une toutes les 10 s).
	StreetScanTries = 3,
}

export type Potions = typeof(Potions)

return DeepFreeze(Potions)
