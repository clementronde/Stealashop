--!strict
-- NewZoneItems (L-1028, Clément 23/12) : les objets des zones 7 à 12, et lesquels sont livrés (modèle ITM_<Id> dans
-- ReplicatedStorage/Assets/Items). Lu par Config/Rarities (chances du rayon) et par Config/Items (catalogue v3), seuls lecteurs.
--
-- Règle : dans ces zones, un objet sans modèle n'est ni tiré, ni montré, ni donné, ni compté dans l'Index. Les autres objets de
-- sa rareté se partagent sa part ; une rareté sans aucun objet livré passe à celle du dessous (Rarities) ; une zone sans aucun
-- objet livré reste fermée, ainsi que les suivantes. Un modèle posé plus tard entre tout seul au prochain serveur. Le rang d'un
-- objet (son revenu) compte aussi les absents : il ne bouge pas quand les autres arrivent. Zones 1 à 6 : pas concernées.
--
-- Le serveur regarde la place une fois, au chargement, et écrit les absents dans l'attribut Missing de ce module ; le client lit
-- cet attribut, arrivé avec le module (ses Assets peuvent arriver après ce code). Sans dossier Assets/Items (bancs) : rien ne
-- manque.
--   NewZoneItems.Zones[zone] = { Id, Name, Items = { { Id, Name, Rarity } } }   ordre : dans chaque rareté, du moins cher au plus cher
--   NewZoneItems.Missing[itemId] = true                                       objet pas livré

local DeepFreeze = require(script.Parent.DeepFreeze)

export type Entry = { Id: string, Name: string, Rarity: string }
export type Category = { Id: string, Name: string, Items: { Entry } }

local ATTRIBUTE = "Missing"

local ZONES: { [number]: Category } = {
	[7] = {
		Id = "Japan",
		Name = "Japan",
		Items = {
			{ Id = "Z7_Eventail", Name = "Folding Fan", Rarity = "Epic" },
			{ Id = "Z7_BolDeRamen", Name = "Ramen Bowl", Rarity = "Epic" },
			{ Id = "Z7_Shuriken", Name = "Shuriken", Rarity = "Epic" },
			{ Id = "Z7_ChatPorteBonheur", Name = "Lucky Cat", Rarity = "Epic" },
			{ Id = "Z7_MasqueDOni", Name = "Oni Mask", Rarity = "Legendary" },
			{ Id = "Z7_BonsaiCerisier", Name = "Cherry Blossom Bonsai", Rarity = "Legendary" },
			{ Id = "Z7_CarpeKoi", Name = "Koi Carp", Rarity = "Legendary" },
			{ Id = "Z7_Katana", Name = "Katana", Rarity = "Legendary" },
			{ Id = "Z7_ArmureDeSamourai", Name = "Samurai Armor", Rarity = "Mythic" },
			{ Id = "Z7_TempleMiniature", Name = "Miniature Temple", Rarity = "Mythic" },
			{ Id = "Z7_DragonJaponais", Name = "Eastern Dragon", Rarity = "Mythic" },
			{ Id = "Z7_RenardANeufQueues", Name = "Nine-Tailed Fox", Rarity = "Secret" }, -- gros lot : le Secret de la zone
		},
	},
	[8] = {
		Id = "PetShop",
		Name = "Pet Shop",
		Items = {
			{ Id = "Z8_Hamster", Name = "Hamster", Rarity = "Epic" },
			{ Id = "Z8_Lapin", Name = "Bunny", Rarity = "Epic" },
			{ Id = "Z8_Fennec", Name = "Fennec Fox", Rarity = "Epic" },
			{ Id = "Z8_Chiot", Name = "Puppy", Rarity = "Epic" },
			{ Id = "Z8_Husky", Name = "Husky", Rarity = "Legendary" },
			{ Id = "Z8_PandaRoux", Name = "Red Panda", Rarity = "Legendary" },
			{ Id = "Z8_Paon", Name = "Peacock", Rarity = "Legendary" },
			{ Id = "Z8_Cameleon", Name = "Chameleon", Rarity = "Legendary" },
			{ Id = "Z8_BebeTigreBlanc", Name = "White Tiger Cub", Rarity = "Mythic" },
			{ Id = "Z8_BebePanda", Name = "Baby Panda", Rarity = "Mythic" },
			{ Id = "Z8_AxolotlDore", Name = "Golden Axolotl", Rarity = "Mythic" },
			{ Id = "Z8_BebeLicorne", Name = "Baby Unicorn", Rarity = "Secret" },
		},
	},
	[9] = {
		Id = "Viking",
		Name = "Viking",
		Items = {
			{ Id = "Z9_ChopeDHydromel", Name = "Mead Tankard", Rarity = "Epic" },
			{ Id = "Z9_CorneABoire", Name = "Drinking Horn", Rarity = "Epic" },
			{ Id = "Z9_PierreRunique", Name = "Rune Stone", Rarity = "Epic" },
			{ Id = "Z9_BouclierRond", Name = "Round Shield", Rarity = "Epic" },
			{ Id = "Z9_CasqueViking", Name = "Viking Helmet", Rarity = "Legendary" },
			{ Id = "Z9_Hache", Name = "Bearded Axe", Rarity = "Legendary" },
			{ Id = "Z9_CorbeauDOdin", Name = "Odin's Raven", Rarity = "Legendary" },
			{ Id = "Z9_SerpentDeMer", Name = "Sea Serpent", Rarity = "Legendary" },
			{ Id = "Z9_Drakkar", Name = "Longship", Rarity = "Mythic" },
			{ Id = "Z9_LoupGeant", Name = "Giant Wolf", Rarity = "Mythic" },
			{ Id = "Z9_Valkyrie", Name = "Valkyrie Statue", Rarity = "Mythic" },
			{ Id = "Z9_MarteauDeThor", Name = "Thor's Hammer", Rarity = "Secret" },
		},
	},
	[10] = {
		Id = "Egypt",
		Name = "Ancient Egypt",
		Items = {
			{ Id = "Z10_Ankh", Name = "Ankh", Rarity = "Epic" },
			{ Id = "Z10_ScarabeeSacre", Name = "Sacred Scarab", Rarity = "Epic" },
			{ Id = "Z10_OeilDHorus", Name = "Eye of Horus", Rarity = "Epic" },
			{ Id = "Z10_ChatEgyptien", Name = "Egyptian Cat", Rarity = "Epic" },
			{ Id = "Z10_Cobra", Name = "Cobra", Rarity = "Legendary" },
			{ Id = "Z10_Chameau", Name = "Camel", Rarity = "Legendary" },
			{ Id = "Z10_SceptreDuPharaon", Name = "Pharaoh's Scepter", Rarity = "Legendary" },
			{ Id = "Z10_Momie", Name = "Mummy", Rarity = "Legendary" },
			{ Id = "Z10_Sarcophage", Name = "Sarcophagus", Rarity = "Mythic" },
			{ Id = "Z10_Sphinx", Name = "Sphinx", Rarity = "Mythic" },
			{ Id = "Z10_PyramideDOr", Name = "Golden Pyramid", Rarity = "Mythic" },
			{ Id = "Z10_MasqueDeToutankhamon", Name = "Mask of Tutankhamun", Rarity = "Secret" },
		},
	},
	[11] = {
		Id = "Knights",
		Name = "Knights",
		Items = {
			{ Id = "Z11_Bouclier", Name = "Knight's Shield", Rarity = "Epic" },
			{ Id = "Z11_Epee", Name = "Knight's Sword", Rarity = "Epic" },
			{ Id = "Z11_Grimoire", Name = "Spellbook", Rarity = "Epic" },
			{ Id = "Z11_Couronne", Name = "Royal Crown", Rarity = "Epic" },
			{ Id = "Z11_Armure", Name = "Knight's Armor", Rarity = "Legendary" },
			{ Id = "Z11_ChevalEnArmure", Name = "Armored Horse", Rarity = "Legendary" },
			{ Id = "Z11_Graal", Name = "Holy Grail", Rarity = "Legendary" },
			{ Id = "Z11_ChateauMiniature", Name = "Miniature Castle", Rarity = "Legendary" },
			{ Id = "Z11_Trone", Name = "Royal Throne", Rarity = "Mythic" },
			{ Id = "Z11_Princesse", Name = "Princess", Rarity = "Mythic" },
			{ Id = "Z11_DragonDeGlace", Name = "Ice Dragon", Rarity = "Mythic" },
			{ Id = "Z11_DragonDeFeu", Name = "Fire Dragon", Rarity = "Secret" },
		},
	},
	[12] = {
		Id = "Atlantis",
		Name = "Atlantis",
		Items = {
			{ Id = "Z12_Corail", Name = "Coral", Rarity = "Epic" },
			{ Id = "Z12_CoquillageAPerle", Name = "Pearl Shell", Rarity = "Epic" },
			{ Id = "Z12_Meduse", Name = "Jellyfish", Rarity = "Epic" },
			{ Id = "Z12_Hippocampe", Name = "Seahorse", Rarity = "Epic" },
			{ Id = "Z12_Tortue", Name = "Sea Turtle", Rarity = "Legendary" },
			{ Id = "Z12_Scaphandre", Name = "Diving Suit", Rarity = "Legendary" },
			{ Id = "Z12_Requin", Name = "Shark", Rarity = "Legendary" },
			{ Id = "Z12_EpaveDeBateau", Name = "Shipwreck", Rarity = "Legendary" },
			{ Id = "Z12_SousMarin", Name = "Submarine", Rarity = "Mythic" },
			{ Id = "Z12_Sirene", Name = "Mermaid", Rarity = "Mythic" },
			{ Id = "Z12_TempleEnglouti", Name = "Sunken Temple", Rarity = "Mythic" },
			{ Id = "Z12_TridentDePoseidon", Name = "Poseidon's Trident", Rarity = "Divine" },
		},
	},
}

local function readPlace(): { string }
	local missing: { string } = {}
	local assets = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
	local folder = if assets then assets:FindFirstChild("Items") else nil
	if folder == nil then
		return missing
	end
	for _, category in ZONES do
		for _, entry in category.Items do
			if folder:FindFirstChild(`ITM_{entry.Id}`, true) == nil then
				table.insert(missing, entry.Id)
			end
		end
	end
	table.sort(missing)
	return missing
end

local missingIds: { string } = {}
pcall(function() -- faux Roblox des bancs sans ces fonctions : rien ne manque
	local RunService = game:GetService("RunService")
	if RunService:IsServer() then
		missingIds = readPlace()
		if RunService:IsRunning() or not RunService:IsStudio() then -- jamais en Edit : l'attribut resterait dans la place
			script:SetAttribute(ATTRIBUTE, table.concat(missingIds, ","))
		end
	elseif RunService:IsClient() then
		local text = script:GetAttribute(ATTRIBUTE)
		if type(text) == "string" then
			missingIds = string.split(text, ",")
		else
			warn("[NewZoneItems] attribut Missing absent : les zones 7 à 12 sont lues complètes chez ce joueur")
		end
	end
end)

local MISSING: { [string]: boolean } = {}
for _, id in missingIds do
	if id ~= "" then
		MISSING[id] = true
	end
end

return DeepFreeze({
	Zones = ZONES,
	Missing = MISSING,
})
