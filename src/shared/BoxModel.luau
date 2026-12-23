--!strict
-- BoxModel (L-758, BOX-001) : colis propres à chaque zone. Pour une zone n et une rareté r, le modèle de Clément
-- BOX_Z<n>_<r> (ReplicatedStorage/Assets/Boxes, avec les BOX_<r>) est pris s'il existe, sinon BOX_<r> comme avant (repli
-- silencieux). Même choix côté serveur (StoreHeistService.makeBoxModel) et côté client (Reveal/Unbox : colis qui grandit
-- et s'ouvre, L-725). Interrupteur Config/Features.BoxPerZone (partout) et BoxPerZoneDev (jeu DEV et TEST,
-- Config/ProductIds.IsDev), lu à chaque appel (Shared/LiveFeatures peut le changer). Coupé : toujours BOX_<r>.
--
-- API :
--   BoxModel.Prefix = "BOX_"
--   BoxModel.ZoneAttribute = "BoxModelZone"     posé par le serveur sur le colis quand un modèle de zone est pris
--   BoxModel.ByZone                              { [zone] = { raretés livrées } } (les 20 modèles du contrat)
--   BoxModel.Enabled() -> boolean
--   BoxModel.NameFor(zone, rarity) -> string     "BOX_Z3_Rare"
--   BoxModel.Names() -> { string }                les 20 noms du contrat (facultatifs) ; 23 avec la zone 7 (L-771), 41 avec les 12
--   BoxModel.Pick(source, zone, rarity) -> (Instance?, number?)
--       source : un dossier (cherché en profondeur) ou une fonction nom -> Instance?. Rend le modèle et la zone prise
--       (nil si c'est le BOX_<rareté> de repli), ou nil, nil si aucun des deux n'existe.

local Config = script.Parent:WaitForChild("Config")
local Features = require(Config:WaitForChild("Features")) :: any

-- Config/ProductIds chargé s'il est là ; sans lui, IsDev faux (PROD), comme BoxZoneTag.
local isDev = (function(): boolean
	local module = Config:FindFirstChild("ProductIds")
	if module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return (result :: any).IsDev == true
		end
	end
	return false
end)()

local BoxModel = {}

BoxModel.Prefix = "BOX_"
BoxModel.ZoneAttribute = "BoxModelZone"

-- Raretés livrées par Clément pour chaque zone (11/12, Config/Items).
BoxModel.ByZone = {
	[1] = { "Common", "Rare" },
	[2] = { "Common", "Uncommon", "Rare" },
	[3] = { "Common", "Uncommon", "Rare" },
	[4] = { "Common", "Uncommon", "Rare", "Epic" },
	[5] = { "Uncommon", "Rare", "Epic", "Legendary" },
	[6] = { "Rare", "Epic", "Legendary", "Mythic" },
	-- L-771 (12/12) : zone 7 « Japan », lue seulement si elle est allumée (Features.Zone7 : Config/Rarities.ZoneOdds[7]).
	[7] = { "Epic", "Legendary", "Mythic" },
	-- Zones 8 à 12 (22/12, L-1009) : pareil, lues seulement ouvertes ; BOX_Z<n>_Secret livré pour 8, 10 et 11 (son Tint porte
	-- une texture arc-en-ciel : ni CarryService, ni CarryController, ni Reveal/Unbox ne la recolorent, banc zones8a12).
	[8] = { "Epic", "Legendary", "Mythic", "Secret" },
	[9] = { "Epic", "Legendary", "Mythic" },
	[10] = { "Epic", "Legendary", "Mythic", "Secret" },
	[11] = { "Epic", "Legendary", "Mythic", "Secret" },
	[12] = { "Epic", "Legendary", "Mythic" },
} :: { [number]: { string } }

-- L-771 : zones allumées (Config/Rarities.ZoneOdds ; 6 sans la zone 7). Module absent ou illisible (bancs) : les 6 d'avant.
local ZONE_COUNT: number = (function(): number
	local module = Config:FindFirstChild("Rarities")
	if module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" and type((result :: any).ZoneOdds) == "table" and (result :: any).ZoneOdds[7] ~= nil then
			return #(result :: any).ZoneOdds
		end
	end
	return 6
end)()

function BoxModel.Enabled(): boolean
	return Features.BoxPerZone == true or (Features.BoxPerZoneDev == true and isDev)
end

function BoxModel.NameFor(zone: number, rarity: string): string
	return `{BoxModel.Prefix}Z{math.floor(zone)}_{rarity}`
end

function BoxModel.Names(): { string }
	local names: { string } = {}
	for zone = 1, ZONE_COUNT do
		for _, rarity in BoxModel.ByZone[zone] do
			table.insert(names, BoxModel.NameFor(zone, rarity))
		end
	end
	return names
end

local function isBox(found: Instance?): boolean
	return found ~= nil and (found:IsA("Model") or found:IsA("BasePart"))
end

function BoxModel.Pick(source: Instance | (string) -> Instance?, zone: any, rarity: string): (Instance?, number?)
	local function find(name: string): Instance?
		local found: Instance? = if type(source) == "function" then (source :: any)(name) else (source :: Instance):FindFirstChild(name, true)
		return if isBox(found) then found else nil
	end
	if type(zone) == "number" and zone == zone and zone >= 1 and zone < ZONE_COUNT + 1 and BoxModel.Enabled() then
		local whole = math.floor(zone)
		local model = find(BoxModel.NameFor(whole, rarity))
		if model then
			return model, whole
		end
	end
	return find(BoxModel.Prefix .. rarity), nil
end

return BoxModel
