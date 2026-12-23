--!strict
-- Mutations des objets (DEV-131, MOD-131 ; décision de Clément du 2026-11-08, liaison L-084 point 3,
-- qui remplace « Or, Diamant, Néon » seuls). Lu par le serveur (StoreHeistService et TruckEventService :
-- tirage ; UnboxService, PvPService : suivi ; DisplayService, CarryService : revenu, étiquettes,
-- échelle du modèle exposé) et par le client (écran d'ouverture).
--
-- Deux familles cumulables, une mutation par famille au plus :
--   - Taille : le modèle exposé change vraiment d'échelle (Model:ScaleTo, DisplayService) ;
--   - Effet : aucun changement du modèle par le code. Les effets visuels sont à Clément (MOD-131) :
--     il les accroche aux attributs MutationSize et MutationEffect du modèle exposé.
-- Revenu d'un objet = revenu de base (Formulas.ItemIncome) × multiplicateur de taille ×
-- multiplicateur d'effet ; les bonus globaux (Premium, Index, ×2) restent par-dessus.
--
-- Tirage (serveur seulement) : à la mise en rayon, comme la rareté (L-031), et pour chaque colis du
-- camion ; jamais pour le colis du tuto (Pot de nouilles, accroche du tuto de StoreHeistService) ni
-- pour un objet TutorialOnly. Les deux familles sont tirées l'une après l'autre, indépendamment, et
-- indépendamment de la rareté.
--
-- Stockage (profil, Types/Profile) : champ facultatif Mutation = { Size = "Big", Effect = "Gold" } de
-- l'objet (Items[uid]) et du colis posé (Boxes[n], BoxQueue) ; un champ absent = aucune mutation dans
-- cette famille, un objet sans champ = aucune mutation. Des chaînes seulement (DataStore).
--
-- Origine de chaque valeur, notée en commentaire :
--   L-084   décision de Clément écrite dans la liaison (multiplicateurs : décidés) ;
--   L-084c  chance « de départ » proposée par Clément, équilibrage à la main d'Ironix ;
--   V0      V0 proposé, absent du doc, à régler en jeu.
-- Chances en pour cent (comme Rarities.BoxOdds) ; le reste = aucune mutation dans la famille.
--
-- API :
--   Mutations.Sizes, Mutations.Effects: { Entry }      dans l'ordre, du plus courant au plus rare
--   Mutations.SizeById, Mutations.EffectById: { [Id]: Entry }
--   Mutations.Roll(rng, luck?) -> Mutation?            un tirage des deux familles ; nil = aucune (a486 : luck = chance
--                                                      du serveur du modèle R2, chances d'effet × luck)
--   Mutations.EventEffects: { Entry }                  mutations d'événement (Disco, Meteor), hors des tirages ordinaires
--   Mutations.WithEvent(rng, mutation?) -> Mutation?   mutation tirée, puis celle de l'événement en cours (StoreHeistService)
--   Mutations.EventReplaces(event, effectId?) -> boolean   l'événement remplace-t-il cet effet (pas s'il rapporte plus)
--   Mutations.Sanitize(value) -> Mutation?             copie propre d'une mutation lue (profil,
--                                                      payload) : Id inconnus retirés ; nil si vide
--   Mutations.IsValid(value) -> boolean                nil, ou table aux seuls champs Size/Effect connus
--   Mutations.IncomeMultiplier(mutation?, weight?) -> number   taille × effet (1 sans mutation ou mal formée) ;
--                                                      vague 62, avec le poids : ItemWeight.IncomeFactor × effet
--   Mutations.Scale(mutation?, weight?) -> number      échelle du modèle exposé (1 sans taille ; avec le poids :
--                                                      ItemWeight.ScaleFor, au plus Weight.DisplayMaxScale)
--   Mutations.Label(mutation?) -> string?              étiquette en capitales : « BIG · GOLD » ; nil sans
--   Mutations.ItemName(name, mutation?) -> string      nom précédé de la mutation : « Big Gold Soda Can »

local DeepFreeze = require(script.Parent.DeepFreeze)
local ItemWeight = require(script.Parent.Parent.ItemWeight)
local Weight = require(script.Parent.Weight)

export type SizeId = "Tiny" | "Big" | "Huge" | "Colossal" | "Titan" | "Cosmic" -- a528 : Titan, Cosmic
export type EffectId = "Shiny" | "Gold" | "Neon" | "Diamond" | "Glitch" | "Hacked" | "Rainbow" | "Disco" | "Meteor"

-- Mutation d'un objet ou d'un colis, telle qu'elle est sauvegardée (Types/Profile, Types/Carry).
export type Mutation = {
	Size: string?, -- SizeId, absent = taille normale
	Effect: string?, -- EffectId, absent = aucun effet
}

export type Entry = {
	Id: string,
	DisplayName: string, -- texte affiché, en anglais (L-036)
	DisplayNameUpper: string, -- étiquette BB_Box (comme les raretés)
	IncomeMultiplier: number,
	Scale: number, -- échelle du modèle exposé (1 pour un effet)
	Chance: number, -- pour cent
	Theme: string?, -- mutation d'événement : Id du thème (Config/AdminAbuse.Themes) pendant lequel elle se tire
}

local SIZES: { Entry } = {
	{ Id = "Tiny", DisplayName = "Tiny", DisplayNameUpper = "TINY", Scale = 0.6, IncomeMultiplier = 0.5, Chance = 10 }, -- L-084 ; chance L-084c
	{ Id = "Big", DisplayName = "Big", DisplayNameUpper = "BIG", Scale = 1.5, IncomeMultiplier = 2, Chance = 10 }, -- L-084 ; chance L-084c
	{ Id = "Huge", DisplayName = "Huge", DisplayNameUpper = "HUGE", Scale = 2, IncomeMultiplier = 5, Chance = 4 }, -- L-084 ; chance L-084c
	{ Id = "Colossal", DisplayName = "Colossal", DisplayNameUpper = "COLOSSAL", Scale = 3, IncomeMultiplier = 10, Chance = 1 }, -- L-084 ; chance L-084c
	-- a528 (Cantin, 28/11) : paliers de poids au-dessus de Colossal (Weight.TitanFrom, CosmicFrom ;
	-- ItemWeight.SizeMutationFor). Comme Huge et Colossal : étiquette et effet « Size » de Clément, jamais tirés ici
	-- (Chance = 0), aucun revenu en plus (le poids le fait) ; Scale et IncomeMultiplier ne sont plus lus. Cantin (07/12 :
	-- poids sans plafond) : toujours connus, avec ou sans Config/Weight.Tail, pour qu'un objet de 50 000 kg ou plus garde
	-- son étiquette partout (profil, objet porté, présentoir) ; sans Tail, aucun tirage ne les donne.
	{ Id = "Titan", DisplayName = "Titan", DisplayNameUpper = "TITAN", Scale = 3, IncomeMultiplier = 1, Chance = 0 },
	{ Id = "Cosmic", DisplayName = "Cosmic", DisplayNameUpper = "COSMIC", Scale = 3, IncomeMultiplier = 1, Chance = 0 },
}

local EFFECTS: { Entry } = {
	{ Id = "Shiny", DisplayName = "Shiny", DisplayNameUpper = "SHINY", Scale = 1, IncomeMultiplier = 1.5, Chance = 6 }, -- L-084 ; chance L-084c
	{ Id = "Gold", DisplayName = "Gold", DisplayNameUpper = "GOLD", Scale = 1, IncomeMultiplier = 2, Chance = 3 }, -- L-084 ; chance L-084c
	{ Id = "Neon", DisplayName = "Neon", DisplayNameUpper = "NEON", Scale = 1, IncomeMultiplier = 2.5, Chance = 2 }, -- L-084 ; chance L-084c
	{ Id = "Diamond", DisplayName = "Diamond", DisplayNameUpper = "DIAMOND", Scale = 1, IncomeMultiplier = 3, Chance = 1.5 }, -- L-084 ; chance L-084c
	{ Id = "Glitch", DisplayName = "Glitch", DisplayNameUpper = "GLITCH", Scale = 1, IncomeMultiplier = 4, Chance = 1 }, -- L-084 ; chance L-084c
	{ Id = "Hacked", DisplayName = "Hacked", DisplayNameUpper = "HACKED", Scale = 1, IncomeMultiplier = 6, Chance = 0.5 }, -- L-084 ; chance L-084c
	{ Id = "Rainbow", DisplayName = "Rainbow", DisplayNameUpper = "RAINBOW", Scale = 1, IncomeMultiplier = 10, Chance = 0.2 }, -- L-084 ; chance L-084c
}

-- Cantin 21/12 : mutations d'événement (Features.EventMutations ; tirage et vue des chances : Shared/EventMutations). À part
-- d'Effects : les tirages ordinaires, l'index et Shared/LuckP3 ne les voient pas. Toujours connues d'EffectById, même
-- interrupteur coupé : un objet qui en porte une garde son étiquette et son revenu. V0, à côté de Diamond (×3, 1,5 %) et de
-- Glitch (×4, 1 %) : plus fréquentes, parce qu'elles n'existent que pendant les 6 min de leur événement.
local EVENT_EFFECTS: { Entry } = {
	{ Id = "Disco", DisplayName = "Disco", DisplayNameUpper = "DISCO", Scale = 1, IncomeMultiplier = 3, Chance = 5, Theme = "Disco" }, -- V0
	{ Id = "Meteor", DisplayName = "Lava", DisplayNameUpper = "LAVA", Scale = 1, IncomeMultiplier = 4, Chance = 4, Theme = "MeteorShower" }, -- V0 ; L-1023 (Clément, 23/12) : nom affiché LAVA, l'Id reste Meteor
}

-- V0 : séparateur des deux familles sur l'étiquette BB_Box (« BIG · GOLD »), comme l'exemple de la
-- consigne ; ordre affiché : taille, puis effet.
local LABEL_SEPARATOR = " · "

local function byId(list: { Entry }): { [string]: Entry }
	local map: { [string]: Entry } = {}
	for _, entry in list do
		map[entry.Id] = entry
	end
	return map
end

local SIZE_BY_ID = byId(SIZES)
local EFFECT_BY_ID = byId(EFFECTS)
for _, entry in EVENT_EFFECTS do
	EFFECT_BY_ID[entry.Id] = entry
end

-- Une mutation de la famille `list`, ou nil (pour cent ; le reste de 100 = aucune).
local function rollFamily(list: { Entry }, rng: Random): string?
	local roll = rng:NextNumber() * 100
	for _, entry in list do
		if roll < entry.Chance then
			return entry.Id
		end
		roll -= entry.Chance
	end
	return nil
end

-- a486 (chance « R2 », Features.LuckModelV2 ; note d'a479, 5.0 point 4) : la même famille, chaque chance × `luck` (chance du
-- serveur), prise sur « aucune » (100 − total) ; « aucune » vide : le total ramené à 100 %. Sans plafond. Un seul
-- NextNumber, comme rollFamily.
local function rollFamilyLuck(list: { Entry }, rng: Random, luck: number): string?
	local boosted = 0
	for _, entry in list do
		boosted += entry.Chance * luck
	end
	local total = boosted + math.max(0, 100 - boosted)
	local roll = rng:NextNumber() * total
	for _, entry in list do
		local chance = entry.Chance * luck
		if roll < chance then
			return entry.Id
		end
		roll -= chance
	end
	return nil
end

-- Vague 62 (a203, Cantin) : avec le poids, les tailles sont des paliers de poids
-- (ItemWeight.SizeMutationFor) : seules Huge et Colossal existent encore ; Tiny et Big, gardées dans les vieux
-- profils, ne sont plus ni lues, ni écrites, ni tirées (leur revenu passe par le poids, Config/Weight.Legacy).
-- a528 : aussi Titan et Cosmic (Cantin, 07/12 : avec ou sans Weight.Tail).
local WEIGHT_SIZES: { [string]: boolean } = { Huge = true, Colossal = true, Titan = true, Cosmic = true }

-- Id de taille tel qu'il est écrit (même Tiny ou Big), pour le poids d'un objet d'avant le poids.
local function rawSizeId(value: any): string?
	if type(value) ~= "table" then
		return nil
	end
	local id = value.Size
	return if type(id) == "string" and SIZE_BY_ID[id] ~= nil then id else nil
end

local function sizeOf(value: any): Entry?
	local id = rawSizeId(value)
	if id == nil or not WEIGHT_SIZES[id] then
		return nil
	end
	return SIZE_BY_ID[id]
end

local function effectOf(value: any): Entry?
	if type(value) ~= "table" then
		return nil
	end
	local id = value.Effect
	return if type(id) == "string" then EFFECT_BY_ID[id] else nil
end

local Mutations = {
	Sizes = SIZES,
	Effects = EFFECTS,
	EventEffects = EVENT_EFFECTS,
	SizeById = SIZE_BY_ID,
	EffectById = EFFECT_BY_ID,
}

-- Tirage des deux familles (serveur). nil quand aucune ne sort : rien à sauvegarder.
-- Vague 62 : avec le poids, la taille n'est plus tirée ici (l'appelant pose Size = ItemWeight.SizeMutationFor(poids)).
-- a486 : `luck` (facultatif) = chance du serveur du modèle R2 (StoreHeistService, avec OpenLuck.V2) ; absent, illisible ou
-- ≤ 1 : le tirage d'avant, à l'identique.
function Mutations.Roll(rng: Random, luck: number?): Mutation?
	local boost = if type(luck) == "number" and luck == luck and luck > 1 and luck < math.huge then luck else nil
	local effect = if boost then rollFamilyLuck(EFFECTS, rng, boost) else rollFamily(EFFECTS, rng)
	if effect == nil then
		return nil
	end
	return { Effect = effect }
end

-- La mutation d'événement `event` prend-elle la place de l'effet ordinaire `effectId` (ou d'aucun : nil, « None ») ? Oui
-- sauf si cet effet rapporte plus.
function Mutations.EventReplaces(event: Entry, effectId: string?): boolean
	local current = if effectId ~= nil then EFFECT_BY_ID[effectId] else nil
	return current == nil or current.IncomeMultiplier <= event.IncomeMultiplier
end

-- `mutation` tirée, puis celle de l'événement en cours (Shared/EventMutations.Roll) ; coupé, sans événement ou module
-- absent : `mutation` telle quelle.
function Mutations.WithEvent(rng: Random, mutation: Mutation?): Mutation?
	local module = script.Parent.Parent:FindFirstChild("EventMutations")
	return if module then (require :: any)(module).Roll(rng, mutation) else mutation
end

-- Copie propre d'une mutation venue du profil ou d'un payload : seuls les Id connus restent. nil si
-- rien ne reste (aucune mutation). Ne lève jamais d'erreur.
function Mutations.Sanitize(value: any): Mutation?
	local size = sizeOf(value)
	local effect = effectOf(value)
	if size == nil and effect == nil then
		return nil
	end
	return { Size = if size then size.Id else nil, Effect = if effect then effect.Id else nil }
end

-- nil, ou une table dont les seuls champs sont Size et Effect, chacun absent ou connu.
function Mutations.IsValid(value: any): boolean
	if value == nil then
		return true
	end
	if type(value) ~= "table" then
		return false
	end
	for key, id in value do
		if key == "Size" then
			if type(id) ~= "string" or SIZE_BY_ID[id] == nil then
				return false
			end
		elseif key == "Effect" then
			if type(id) ~= "string" or EFFECT_BY_ID[id] == nil then
				return false
			end
		else
			return false
		end
	end
	return true
end

-- Multiplicateur de revenu : taille × effet ; 1 sans mutation (Id inconnu : 1 pour sa famille).
-- Vague 62 (a203) : avec le poids, poids × effet : ItemWeight.IncomeFactor(weight) (champ Weight de l'objet ; absent :
-- celui de sa taille d'avant, ItemWeight.LegacyFor) ; Huge et Colossal ne multiplient plus rien (le poids compte déjà).
function Mutations.IncomeMultiplier(mutation: any, weight: number?): number
	local effect = effectOf(mutation)
	local effectFactor = if effect then effect.IncomeMultiplier else 1
	return ItemWeight.IncomeFactor(ItemWeight.Effective(weight, rawSizeId(mutation))) * effectFactor
end

-- Échelle du modèle exposé : celle de la taille, 1 sinon.
-- Vague 62 (a203) : avec le poids, ItemWeight.ScaleFor(weight) (même repli que IncomeMultiplier), au plus
-- Config/Weight.DisplayMaxScale.
-- Cantin 28/11, variante A : `cap` (facultatif) remplace ce plafond (CarryService, Weight.CarryMaxScale avec
-- Weight.HugeSize) ; absent : Weight.DisplayMaxScale, comme avant.
function Mutations.Scale(mutation: any, weight: number?, cap: number?): number
	return ItemWeight.CappedScale(ItemWeight.Effective(weight, rawSizeId(mutation)), cap or Weight.DisplayMaxScale)
end

-- Étiquette en capitales (BB_Box, champ Mutation de BB_Item ou BB_Carry s'il existe) : « BIG · GOLD »,
-- « HUGE », « RAINBOW » ; nil sans mutation (ligne cachée).
function Mutations.Label(mutation: any): string?
	local parts: { string } = {}
	local size = sizeOf(mutation)
	local effect = effectOf(mutation)
	if size then
		table.insert(parts, size.DisplayNameUpper)
	end
	if effect then
		table.insert(parts, effect.DisplayNameUpper)
	end
	if #parts == 0 then
		return nil
	end
	return table.concat(parts, LABEL_SEPARATOR)
end

-- Le premier mot de `name` est-il `word` (sans tenir compte des majuscules) ?
local function startsWithWord(name: string, word: string): boolean
	local first = string.match(name, "^%S+")
	return first ~= nil and string.lower(first) == string.lower(word)
end

-- Nom de l'objet précédé de sa mutation (V0 : BB_Item, BB_Carry et écran d'ouverture n'ont pas de
-- champ à eux) : « Big Gold Soda Can », « Rainbow Soda Can » ; le nom seul sans mutation.
-- a273 : un mot de mutation déjà en tête du nom n'est pas répété (« Gold Bar Pyramid » muté Gold, pas « Gold Gold… ») ;
-- mot entier seulement (« Gold Golden Throne » reste).
function Mutations.ItemName(name: string, mutation: any): string
	local size = sizeOf(mutation)
	local effect = effectOf(mutation)
	local result = name
	if effect and not startsWithWord(result, effect.DisplayName) then
		result = effect.DisplayName .. " " .. result
	end
	if size and not startsWithWord(result, size.DisplayName) then
		result = size.DisplayName .. " " .. result
	end
	return result
end

export type Mutations = typeof(Mutations)

return DeepFreeze(Mutations)
