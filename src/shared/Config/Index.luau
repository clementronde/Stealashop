--!strict
-- Index des objets (DEV-111 ; Partie 2, section 3.4, avancé avant la MAJ 2 : liaison L-071, point 1).
-- Un objet du catalogue (Config/Items) est découvert la première fois que le joueur le possède
-- (IndexService). Règles communes au serveur (IndexService ; DataService pour la migration des
-- profils en v4) et au client (IndexController, écran UI_Index de Clément).
--
--   Récompense d'une zone complète (décisions de Clément, 2026-11-15, liaison L-183 puis L-192 ; vagues 59
--   et 61) : UN OBJET SEULEMENT, donné une seule fois quand le joueur la réclame (IndexService) ; ni argent,
--   ni vitesse, ni diamants (la prime et la Vitesse d'a191 sont retirées, comme les pourcentages d'avant) :
--   Index.ZoneRewards[zone]  { Item = { Kind, Id } } : un objet de boutique donné
--                            (Kind = "Weapon" : Config/Tools ; "Aura" ou "Trail" : Config/Cosmetics),
--                            ou { Cash = montant } : de l'argent (zones 7 à 12, Cantin 22/12)
--   Index.ZoneReward(zone) -> ZoneReward?       la ligne de ZoneRewards (nil pour une zone inconnue)
--   Index.ZoneRewardName(zone) -> string        nom de l'objet donné (« Wrench »), "" sans récompense
--   Index.ZoneRewardIcon(zone) -> string?       nom à passer à Contract/Icons.get pour l'icône de boutique
--                                               de l'objet (« TOOL_Wrench », « Aura_Flamme »), nil sans
--   Index.ZoneRewardText(zone) -> string        la récompense écrite pour le joueur (anglais, L-036) :
--                                               « +WRENCH » (RewardLabel, ClaimButton.RewardCaption)
--   Index.ZoneRewardCash(zone) -> number?       L-645 (Features.AurasRemoved, Config/AuraMerge, relu à chaque appel) :
--                                               une aura donnée par la zone est remplacée par son prix en argent (table
--                                               active) : ce montant, ou celui d'une récompense en argent (Cash, AuraMerge
--                                               là ou non) ; nil sinon (l'objet est donné). Nom, icône et
--                                               texte suivent : « $4.7K », l'icône d'argent de la roue (CashIcon), « +$4.7K »
--   Index.Attribute    « IndexDiscovered » : attribut du Player posé par IndexService, lu par
--                       IndexController (texte d'Index.Encode)
--   Index.ZoneCount     les zones ouvertes du couloir (Config/Zones), onglets Zone1Tab à Zone6Tab
--   Index.Total         objets rangés dans une zone, gros lots compris : le compteur « 23 / 144 »
--                       (a497 : sans les objets hors tirage, Items.Item.OutOfDraw ; Cantin 26/12 : sans les objets sans
--                       zone, qui n'ont de carte dans aucune, les Toilettes en or ; Index.Listed = ces objets)
--   Index.ByZone[zone]  objets de la zone, dans l'ordre du catalogue, objet du tuto compris (le Pot de
--                       nouilles compte en zone 1 : 13 objets, comme la maquette « MINI MART 9 / 13 »)
--   Index.Secrets       les Secrets sans zone (onglet SecretsTab des vieux écrans) : hors des zones et du total
--   Index.CountZone(discovered, zone) -> (trouvés, total)
--   Index.CountSecrets(discovered) -> (trouvés, total)
--   Index.CountAll(discovered) -> number                 objets d'Index.Listed découverts
--   Index.IsZoneComplete(discovered, zone) -> boolean    tous les objets de la zone (les Secrets n'en
--                                                        font partie d'aucune)
--   Index.CompletedZones(discovered) -> { number }       zones complètes, dans l'ordre
--   Index.Encode(discovered) -> string                   ItemId découverts du catalogue, dans son ordre,
--                                                        séparés par des virgules
--   Index.Decode(text) -> { [ItemId]: true }             l'inverse ; ItemId inconnus du catalogue ignorés
--   Prime réclamée (L-127 point 2, vague 34) : elle n'est plus versée toute seule, le joueur la réclame
--   (remote ClaimIndexReward, IndexService) :
--   Index.ClaimedAttribute  « IndexClaimed » : attribut du Player, les zones dont la prime est réclamée
--   Index.EncodeZones(zones) -> string                   « 1,3 » : zones 1 à ZoneCount présentes dans
--                                                        `zones` (clé « 3 » du profil ou 3)
--   Index.DecodeZones(text) -> { [number]: true }        l'inverse ; zone hors de 1..ZoneCount ignorée
--   Index.ClaimableZones(discovered, claimed) -> { number }  zones complètes pas encore réclamées
--   Première rareté rapportée d'une zone (Cantin 22/12, L-995 point 4 ; Features.RarityDiscoverySpeed, IndexService) :
--   Index.RarityFinds   { Speed = { [zone ouverte] = Speed de base versée }, Message }
--   Index.FindZone(item, storeZone) -> number            zone du couple : celle de l'objet, au plus celle du magasin
--                                                        (colis « zone suivante », Secret sans zone : celle du magasin)
--   Index.FindKey(zone, rarity) -> string                clé du profil (RarityFinds), « 3:Rare »
--   Index.FindsFromIndex(discovered) -> { [clé]: true }  couples d'un Index d'avant la règle (un Secret sans zone : dans
--                                                        chaque zone qui n'en range pas un à elle ; ni objet de la caisse Robux, ni objet hors tirage, donné en cadeau)
-- discovered : table [ItemId] = valeur vraie (dans le profil : os.time() de la découverte).
-- Index complet (les 83) : l'aura « Collectionneur » du doc 3.4 est abandonnée (Clément, 2026-11-10,
-- L-083 point 7) ; ce sont les zones complètes qui récompensent (un objet chacune, L-192).
-- Écran UI_Index_v4 (L-183) : Index.View.PageSize cartes par page (grille 4 × 2 de Cards).

local DeepFreeze = require(script.Parent.DeepFreeze)
local Cosmetics = require(script.Parent.Cosmetics)
local Items = require(script.Parent.Items)
local Tools = require(script.Parent.Tools)
local Zones = require(script.Parent.Zones)

type Item = Items.Item
export type Discovered = { [string]: any }
export type RewardKind = "Weapon" | "Aura" | "Trail"
-- Récompense d'une zone complète : Item, l'objet donné (L-192 : rien d'autre), ou Cash, l'argent donné (Cantin 22/12).
export type ZoneReward = {
	Item: { Kind: RewardKind, Id: string }?,
	Cash: number?,
}

local ZONE_COUNT = #Zones

local byZone: { [number]: { Item } } = {}
for zone = 1, ZONE_COUNT do
	byZone[zone] = {}
end
-- Objets sans zone : les Secrets, et aussi les Divins quand le catalogue en aura (L-106 ; même
-- section SecretsSection tant que Clément n'en ajoute pas une à UI_Index_v3).
-- a497 (Cantin, 26/11) : un objet hors tirage (Items.Item.OutOfDraw) n'est pas dans l'Index : ni dans une zone, ni
-- dans le total, ni dans une zone complète (on ne peut plus le trouver). S'il est dans un profil, il y reste découvert
-- (Encode, Decode le gardent).
local secrets: { Item } = {}
local listed: { Item } = {}
for _, item in Items.List do
	if item.OutOfDraw then
		continue
	end
	local zone = item.Zone
	if zone == nil then
		table.insert(secrets, item) -- Cantin 26/12 : pas dans le total (aucune page ne le montre) ; il reste gagnable et gardé au profil
	else
		table.insert(listed, item)
		local list = byZone[zone]
		assert(list ~= nil, `Config.Index : {item.Id} en zone {zone}, hors des {ZONE_COUNT} zones de Config/Zones`)
		table.insert(list, item)
	end
end

-- Cantin 22/12 (zone 7) : le gros lot qu'une zone range elle-même (Secret ou Divin) est montré dans la zone et compte dans
-- le total, mais n'est jamais demandé pour la compléter (V0 : zone 7 complète à 11 sur 11).
local function isJackpot(item: Item): boolean
	return item.Zone ~= nil and (item.Rarity == "Secret" or item.Rarity == "Divine")
end
local needed: { [number]: { Item } } = {}
for zone, list in byZone do
	needed[zone] = {}
	for _, item in list do
		if not isJackpot(item) then
			table.insert(needed[zone], item)
		end
	end
end

local function count(list: { Item }, discovered: Discovered): (number, number)
	local found = 0
	for _, item in list do
		if discovered[item.Id] then
			found += 1
		end
	end
	return found, #list
end

local function countZone(discovered: Discovered, zone: number): (number, number)
	local list = needed[zone]
	if list == nil then
		return 0, 0
	end
	return count(list, discovered)
end

local function isZoneComplete(discovered: Discovered, zone: number): boolean
	local found, total = countZone(discovered, zone)
	return total > 0 and found == total
end

local function completedZones(discovered: Discovered): { number }
	local zones: { number } = {}
	for zone = 1, ZONE_COUNT do
		if isZoneComplete(discovered, zone) then
			table.insert(zones, zone)
		end
	end
	return zones
end

-- Objets gardés par Clément (L-192, 2026-11-15) ; choisis par a191 (V0) : un objet visé par la zone suivante
-- (Kit de Config/Zones ou TargetZones), deux de chaque sorte : Wrench (300 $), Flame (120 K$), Turbo (4 M$),
-- Sledgehammer (120 M$), Galaxy (1,5 B$), Hyperspace (3 B$) (prix de la vague 68). Déjà possédé : rien de plus (ni doublon, ni
-- argent à la place). Une zone de plus = une ligne de plus : obligatoire pour chaque zone ouverte (assert ci-dessous) ; la
-- ligne d'une zone fermée est ignorée.
local REWARDS: { ZoneReward } = {
	{ Item = { Kind = "Weapon", Id = "Wrench" } },
	{ Item = { Kind = "Aura", Id = "Flame" } },
	{ Item = { Kind = "Trail", Id = "Turbo" } },
	{ Item = { Kind = "Weapon", Id = "Sledgehammer" } },
	{ Item = { Kind = "Aura", Id = "Galaxy" } },
	{ Item = { Kind = "Trail", Id = "Hyperspace" } },
	{ Cash = 6e15 }, -- zone 7 « Japan » : 6 Qa (Cantin 22/12 au soir ; avant : la traînée Void, toujours en boutique)
}
-- Zones 8 à 12 : de l'argent aussi (Cantin 22/12 : le trail de la zone est déjà acheté). V0, même règle que les 6 Qa de la zone 7 :
-- environ 4 minutes du revenu médian à l'ouverture de la zone (sim-v1/etudes/tapis-2212 : 24,2 T $/s en zone 7, puis 3,7 Qa,
-- 64,8 Qa, 581 Qa, 6,7 Qi et 80,4 Qi).
for index, cash in { 900e15, 15e18, 150e18, 1.5e21, 20e21 } do
	REWARDS[index + 7] = { Cash = cash }
end
local ZONE_REWARDS: { [number]: ZoneReward } = {}
for zone = 1, ZONE_COUNT do
	local reward = REWARDS[zone]
	assert(reward ~= nil, `Config.Index : pas de récompense pour la zone {zone}`)
	ZONE_REWARDS[zone] = reward
	local item = reward.Item
	if item == nil then
		assert((reward.Cash or 0) > 0, `Config.Index : récompense vide pour la zone {zone}`)
	elseif item.Kind == "Weapon" then
		assert(Tools.ById[item.Id] ~= nil, `Config.Index : arme {item.Id} (zone {zone}) absente de Config/Tools`)
	else
		local cosmetic = Cosmetics.ById[item.Id]
		assert(cosmetic ~= nil and cosmetic.Kind == item.Kind, `Config.Index : {item.Kind} {item.Id} (zone {zone}) absent de Config/Cosmetics`)
	end
end

local Index = {
	ZoneRewards = ZONE_REWARDS,
	Attribute = "IndexDiscovered", -- V0 proposé, absent du doc : nom de l'attribut du Player
	ClaimedAttribute = "IndexClaimed", -- V0 proposé, absent du doc : zones dont la prime est réclamée (L-127)
	ZoneCount = ZONE_COUNT,
	Total = #listed, -- a497 : sans les objets hors tirage
	Listed = listed, -- a497 : les objets de l'Index (Items.List sans les hors tirage), dans l'ordre du catalogue
	ByZone = byZone,
	Secrets = secrets,
	-- Écran UI_Index_v3 (L-095 point 1 ; IndexController, client seulement). Valeurs du prototype de
	-- Clément tools/clement/index_v3.luau, validé le 2026-11-10, et du tableau docs/claude/notes/
	-- ui-motion-skilltree.md (T.29 Swap, T.45 DetailPop, T.46 RewardsSwap), sauf les lignes « V0 ».
	View = {
		ClipDarken = 0.55, -- prototype : fond Clip d'un objet pas trouvé = couleur de la rareté vers le noir à 55 %
		SilhouetteDarken = 0.82, -- prototype : silhouette (Icon.ImageColor3) = couleur de la rareté vers le noir à 82 %
		RarityLighten = 0.3, -- prototype : DetailRarity.TextColor3 = couleur de la rareté vers le blanc à 30 %
		ViewMargin = 30, -- prototype : une section est « visible » quand son haut passe 30 px sous le haut de la liste
		-- T.45 : DetailIcon 0,82 → 1 en 0,16 à chaque clic sur une carte, Back Out.
		DetailPop = { From = 0.82, Time = 0.16, Style = Enum.EasingStyle.Back, Direction = Enum.EasingDirection.Out },
		-- T.46 : Rewards 0,92 → 1 en 0,18 quand la zone visible change, Back Out.
		RewardsSwap = { From = 0.92, Time = 0.18, Style = Enum.EasingStyle.Back, Direction = Enum.EasingDirection.Out },
		-- T.29 Swap, entrée (comme OpenStagger) : chaque carte 0 → 1 en 0,14, départ à 0,08, 0,035 entre
		-- deux, 14 au plus, Back Out. La sortie (cartes à 0 avant le changement) n'est pas faite (V0).
		CardsIn = { Time = 0.14, Start = 0.08, Gap = 0.035, Max = 14, Style = Enum.EasingStyle.Back, Direction = Enum.EasingDirection.Out },
		-- Prototype : les onglets de mutation entrent à 0,05 s d'écart, 0 → 1 en 0,14, Back Out.
		TabsIn = { Time = 0.14, Gap = 0.05, Style = Enum.EasingStyle.Back, Direction = Enum.EasingDirection.Out },
		-- Prototype : « Claim » sur une zone pas complète, son UI_Deny et le bouton tremble (décalages en
		-- part de la largeur de son parent, un toutes les 0,04 s, puis retour à sa place).
		Deny = { Sound = "UI_Deny", Offsets = { -0.03, 0.03, -0.02, 0.02 }, Step = 0.04 },
		-- UI_Index_v4 (L-183, vague 59) : grille Cards de 4 × 2 cartes, Footer.Pager pour les pages suivantes.
		PageSize = 8,
	},
}

-- Vrai pour le gros lot d'une zone (montré, jamais demandé pour la compléter).
function Index.IsJackpot(item: Item): boolean
	return isJackpot(item)
end

function Index.CountZone(discovered: Discovered, zone: number): (number, number)
	return countZone(discovered, zone)
end

function Index.CountSecrets(discovered: Discovered): (number, number)
	return count(secrets, discovered)
end

function Index.CountAll(discovered: Discovered): number
	return (count(listed, discovered))
end

function Index.IsZoneComplete(discovered: Discovered, zone: number): boolean
	return isZoneComplete(discovered, zone)
end

function Index.CompletedZones(discovered: Discovered): { number }
	return completedZones(discovered)
end

function Index.ZoneReward(zone: number): ZoneReward?
	return ZONE_REWARDS[zone]
end

-- L-645 : Config/AuraMerge (retrait des auras), lu s'il est là (bancs à liste de modules fixe : les objets d'avant).
local auraMerge: any = (function(): any
	local found, module = pcall(function(): any
		return script.Parent:FindFirstChild("AuraMerge")
	end)
	if found and module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return result
		end
	end
	return nil
end)()
-- V0 (L-645) : icône d'une récompense en argent, celle de l'argent de la roue (Config/Wheel, ICON_WHEEL_Cash de Clément).
local CASH_ICON = "WHEEL_Cash"

function Index.ZoneRewardCash(zone: number): number?
	local reward = ZONE_REWARDS[zone]
	if reward == nil then
		return nil
	end
	local item = reward.Item
	if item == nil then
		return reward.Cash
	end
	return if item.Kind == "Aura" and auraMerge ~= nil then auraMerge.AuraCash(item.Id) else nil
end

-- « $4.7K » (Shared/Format.money, lu au besoin ; sans lui : le nombre entier).
local function cashText(amount: number): string
	local ok, text = pcall(function(): any
		return (require(script.Parent.Parent:FindFirstChild("Format") :: any) :: any).money(amount)
	end)
	return if ok and type(text) == "string" then text else `${math.floor(amount)}`
end

function Index.ZoneRewardName(zone: number): string
	local reward = ZONE_REWARDS[zone]
	if reward == nil then
		return ""
	end
	local cash = Index.ZoneRewardCash(zone)
	if cash ~= nil then
		return cashText(cash)
	end
	local item = reward.Item
	if item == nil then
		return ""
	end
	local def: any = if item.Kind == "Weapon" then Tools.ById[item.Id] else Cosmetics.ById[item.Id]
	return if def then def.DisplayName else item.Id
end

function Index.ZoneRewardIcon(zone: number): string?
	local reward = ZONE_REWARDS[zone]
	if reward == nil then
		return nil
	end
	if Index.ZoneRewardCash(zone) ~= nil then
		return CASH_ICON
	end
	local item = reward.Item
	if item == nil then
		return nil
	end
	if item.Kind == "Weapon" then
		return "TOOL_" .. item.Id -- ICON_TOOL_<Id>, comme la boutique d'armes (L-090)
	end
	local cosmetic = Cosmetics.ById[item.Id]
	local texture = if cosmetic then cosmetic.Texture else nil
	if type(texture) ~= "string" then
		return nil
	end
	-- FX_Aura_Flamme → ICON_Aura_Flamme, comme la boutique d'auras (L-171)
	return if string.sub(texture, 1, 3) == "FX_" then string.sub(texture, 4) else texture
end

-- V0 proposé, absent du doc : texte de la récompense (RewardLabel, ClaimButton.RewardCaption, Notify).
function Index.ZoneRewardText(zone: number): string
	if ZONE_REWARDS[zone] == nil then
		return ""
	end
	local name = Index.ZoneRewardName(zone)
	return `+{if Index.ZoneRewardCash(zone) ~= nil then name else string.upper(name)}` -- « +$6Qa » : le suffixe garde sa casse
end

function Index.Encode(discovered: Discovered): string
	local ids: { string } = {}
	for _, item in Items.List do
		if discovered[item.Id] then
			table.insert(ids, item.Id)
		end
	end
	return table.concat(ids, ",")
end

function Index.Decode(text: any): { [string]: boolean }
	local set: { [string]: boolean } = {}
	if type(text) == "string" then
		for id in string.gmatch(text, "[^,]+") do
			if Items.ById[id] ~= nil then
				set[id] = true
			end
		end
	end
	return set
end

function Index.EncodeZones(zones: { [any]: any }): string
	local list: { string } = {}
	for zone = 1, ZONE_COUNT do
		if zones[tostring(zone)] ~= nil or zones[zone] ~= nil then
			table.insert(list, tostring(zone))
		end
	end
	return table.concat(list, ",")
end

function Index.DecodeZones(text: any): { [number]: boolean }
	local set: { [number]: boolean } = {}
	if type(text) == "string" then
		for word in string.gmatch(text, "[^,]+") do
			local zone = tonumber(word)
			if zone ~= nil and zone == math.floor(zone) and zone >= 1 and zone <= ZONE_COUNT then
				set[zone] = true
			end
		end
	end
	return set
end

function Index.ClaimableZones(discovered: Discovered, claimed: { [number]: boolean }): { number }
	local zones: { number } = {}
	for _, zone in completedZones(discovered) do
		if not claimed[zone] then
			table.insert(zones, zone)
		end
	end
	return zones
end

-- Montants de Cantin (22/12), environ une minute de tapis au moment de la zone ; zone absente : rien.
-- V0 zones 7 à 12 (même règle : 1 min du tapis de la zone, niveaux 26 à 31, Config/Upgrades.TreadmillLevelGains) : 33 B, 192 B,
-- 1,08 T, 6 T, 36 T, 240 T, arrondis à un chiffre.
local FIND_SPEED: { number } = { 150, 15_000, 300_000, 3_000_000, 250_000_000, 6_000_000_000, 30e9, 200e9, 1e12, 6e12, 40e12, 200e12 }
Index.RarityFinds = {
	Speed = table.move(FIND_SPEED, 1, math.min(#FIND_SPEED, ZONE_COUNT), 1, {} :: { number }), -- zones ouvertes seulement
	Message = "NEW RARITY! +%s Speed", -- V0 : la Speed ajoutée au HUD, trail compris (Format.short)
}

function Index.FindZone(item: Item, storeZone: number): number
	return if item.Zone ~= nil then math.min(item.Zone, storeZone) else storeZone
end

function Index.FindKey(zone: number, rarity: string): string
	return `{zone}:{rarity}`
end

function Index.FindsFromIndex(discovered: Discovered): { [string]: boolean }
	local finds: { [string]: boolean } = {}
	for id in discovered do
		local item = Items.ById[id]
		if item ~= nil and not item.Exclusive and not item.OutOfDraw then
			for zone in Index.RarityFinds.Speed do
				-- Un Secret sans zone ne tombe pas dans une zone qui range le sien (Items.PoolFor) : couple pas trouvé.
				local own = Items.ByZone[zone][item.Rarity]
				if item.Zone == zone or (item.Zone == nil and (own == nil or #own == 0)) then
					finds[Index.FindKey(zone, item.Rarity)] = true
				end
			end
		end
	end
	return finds
end

export type Index = typeof(Index)

return DeepFreeze(Index)
