--!strict
-- LaunchProfile (Cantin, 07/12 : mode « V1 candidate » sur le DEV) : la logique des profils de fonctions. Réglages et
-- mode d'emploi : Config/LaunchMode ; contenu du profil : Config/LaunchProfile (généré par
-- tools/ironix/profil-lancement.pl depuis le tableau de lancement) ; rapport de démarrage : LaunchProfileService
-- (serveur) et LaunchProfileController (client).
--
-- Ce module est lu par Shared/LiveFeatures PENDANT le premier require de Config/Features : il ne lit donc ni
-- Config/Features ni aucun module qui le lit (ProductIds, Balance, Economy…), seulement Config/LaunchMode,
-- Config/LaunchProfile et Config/GameEnv (modules feuilles). Les fonctions du rapport (Readings, Shop) chargent les
-- autres modules de Config à l'appel, donc après le démarrage.
--
-- API
--   LaunchProfile.Settings, LaunchProfile.Data, LaunchProfile.Default
--   LaunchProfile.Names() -> { string }                  profils connus (sans le profil par défaut), triés
--   LaunchProfile.Named(text) -> string?                 nom exact d'un profil (casse ignorée ; le défaut compris)
--   LaunchProfile.Allowed() -> (boolean, string?)        ce jeu peut-il charger un profil ? (Config/LaunchMode.Games)
--   LaunchProfile.StudioChoice() -> (string?, string?)   serveur en Studio : l'attribut de ServerScriptService, un problème
--   LaunchProfile.ConfigChoice(snapshot) -> (string?, string?)   la clé distante de ConfigService, un problème
--   LaunchProfile.Layer(name, raw) -> ({ [string]: boolean }?, string?)
--       les valeurs du profil `name` à poser sur la table `raw` de Config/Features (nil et la raison : profil inconnu)
--   LaunchProfile.Fingerprint() -> string                empreinte recalculée du contenu de Config/LaunchProfile
--   LaunchProfile.FlagNames(features) -> { string }      interrupteurs booléens, triés
--   LaunchProfile.Encode(features, names) -> string      une lettre par interrupteur (« 1 » allumé, « 0 » éteint)
--   LaunchProfile.Gaps(name, features, sourceOf) -> { Gap }
--       interrupteurs dont la valeur en vigueur n'est pas celle du profil (clé distante, commande d'admin)
--   LaunchProfile.Structure(features) -> Structure       ce qui ne correspond plus entre le tableau et Config/Features
--   LaunchProfile.Readings() -> { [string]: string }     valeurs réellement lues par les modules de Config
--   LaunchProfile.Expected(name, features) -> { [string]: string }   les mêmes, telles que le profil les veut
--   LaunchProfile.Shop() -> Shop                         état des offres de la boutique Robux sur ce serveur ou ce client
--   LaunchProfile.PurchasesBlocked() -> (boolean, string?)   achats Robux fermés maintenant, et pourquoi (Config/ProductIds)
--   LaunchProfile.Pack(map) -> string, LaunchProfile.Unpack(text) -> map     pour un attribut

local Config = script.Parent.Config
local Settings = require(Config.LaunchMode)
local Data = require(Config.LaunchProfile)
local GameEnv = require(Config.GameEnv)

export type Gap = { Switch: string, Want: boolean, Have: any, Source: string }
export type Structure = {
	NoSwitch: { string }, -- fonctions du profil ou du tableau sans interrupteur dans Config/Features
	NotInTable: { string }, -- interrupteurs absents du profil généré (ajoutés après lui) : lus comme en PROD, profil à régénérer
	DevVariants: number, -- variantes XDev que le profil éteint
}
export type Shop = {
	Live: boolean, -- Features.RobuxShop en vigueur
	PurchasesOff: boolean, -- aucun achat sur ce serveur (jeu TEST ou LAB, ou séance V1 candidate du DEV publié : Cut)
	Cut: boolean, -- achats coupés par Features.V1CandidatePurchases (jeu DEV publié) : la boutique s'ouvre, rien ne s'achète
	Studio: boolean, -- dans Studio : un achat Robux est un achat de test (aucun Robux pris)
	StudioTest: boolean, -- le profil coupe les achats, mais Studio les garde : achats de test (Cantin, 07/12)
	Blocked: boolean, -- achats fermés MAINTENANT (PurchasesOff, ou client du DEV publié sans l'état du serveur)
	Why: string?, -- pourquoi : "Test", "Cut", "Pending" (état du serveur pas reçu), "LateCut" (profil reçu en retard)
	Sale: { string }, -- en vente (effet codé, produit créé) ; avec Cut : celles qui se vendraient si les achats étaient permis
	Soon: { string }, -- visible, « Soon » (produit pas créé, effet pas codé, ou en attente de décision)
	Hold: { string }, -- parmi Soon : en attente d'une décision explicite (×3 Luck)
	Hidden: { string }, -- ni montrée ni vendue
}

local LaunchProfile = {}

LaunchProfile.Settings = Settings
LaunchProfile.Data = Data
LaunchProfile.Default = Settings.Default

local function sorted(list: { string }): { string }
	local copy = table.clone(list)
	table.sort(copy)
	return copy
end

function LaunchProfile.Names(): { string }
	local names: { string } = {}
	for name in Data.Profiles do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end

function LaunchProfile.Named(text: any): string?
	if type(text) ~= "string" then
		return nil
	end
	local wanted = string.lower((string.gsub(text, "^%s*(.-)%s*$", "%1")))
	if wanted == string.lower(Settings.Default) then
		return Settings.Default
	end
	for name in Data.Profiles do
		if string.lower(name) == wanted then
			return name
		end
	end
	return nil
end

-- Ce jeu peut-il charger un profil ? La PROD et tout autre jeu : jamais.
function LaunchProfile.Allowed(): (boolean, string?)
	if Settings.Enabled ~= true then
		return false, "Config/LaunchMode.Enabled = false"
	end
	local games = Settings.Games
	if GameEnv.IsDev then
		return games.Dev == true, if games.Dev == true then nil else "jeu DEV exclu par Config/LaunchMode.Games"
	elseif GameEnv.IsLab then
		return games.Lab == true, if games.Lab == true then nil else "jeu LAB : seul le jeu DEV charge un profil (Config/LaunchMode.Games)"
	elseif GameEnv.IsTest then
		return games.Test == true, if games.Test == true then nil else "jeu TEST : seul le jeu DEV charge un profil (Config/LaunchMode.Games)"
	end
	return false, "ce jeu n'est pas le jeu DEV (PROD, Studio hors ligne ou autre jeu) : jamais de profil"
end

-- Serveur lancé dans Studio : le profil demandé par l'attribut de ServerScriptService (texte), ou nil.
function LaunchProfile.StudioChoice(): (string?, string?)
	local ok, value = pcall(function(): any
		local RunService = game:GetService("RunService")
		if not RunService:IsStudio() or not RunService:IsServer() then
			return nil
		end
		return game:GetService("ServerScriptService"):GetAttribute(Settings.StudioAttribute)
	end)
	if not ok or value == nil or value == "" then
		return nil, nil
	end
	if type(value) ~= "string" then
		return nil, `attribut {Settings.StudioAttribute} de ServerScriptService = {tostring(value)} ({typeof(value)}) : un texte est attendu ("V1Candidate" ou "{Settings.Default}"), ignoré`
	end
	local name = LaunchProfile.Named(value)
	if name == nil then
		return value, nil -- profil inconnu : gardé tel quel, Layer dira pourquoi il n'est pas chargé
	end
	return name, nil
end

-- La clé distante : le premier profil (ordre des noms) dont la clé booléenne KeyPrefix .. nom vaut true.
function LaunchProfile.ConfigChoice(snapshot: any): (string?, string?)
	local chosen: string? = nil
	local problems: { string } = {}
	for _, name in LaunchProfile.Names() do
		local key = Settings.KeyPrefix .. name
		local ok, value = pcall(function(): any
			return snapshot:GetValue(key)
		end)
		if not ok then
			table.insert(problems, `{key} illisible ({tostring(value)})`)
		elseif value == true then
			if chosen == nil then
				chosen = name
			else
				table.insert(problems, `{key} = true aussi : {chosen} gardé`)
			end
		elseif value ~= nil and value ~= false then
			table.insert(problems, `{key} = {tostring(value)} n'est pas un booléen : ignoré`)
		end
	end
	return chosen, if #problems > 0 then table.concat(problems, " ; ") else nil
end

-- Une variante XDev : un nom en « Dev » dont la base X est aussi un interrupteur.
local function isVariant(key: any, raw: { [string]: any }): boolean
	return type(key) == "string" and #key > 3 and string.sub(key, -3) == "Dev" and type(raw[string.sub(key, 1, -4)]) == "boolean"
end

-- Les valeurs du profil à poser sur `raw` : X = true pour On, X = false pour Off, toute variante XDev = false.
function LaunchProfile.Layer(name: string, raw: { [string]: any }): ({ [string]: boolean }?, string?)
	local profile = Data.Profiles[name]
	if profile == nil then
		return nil, `profil inconnu « {tostring(name)} » (connus : {Settings.Default}, {table.concat(LaunchProfile.Names(), ", ")})`
	end
	local values: { [string]: boolean } = {}
	for _, fn in profile.On do
		if type(raw[fn]) == "boolean" then
			values[fn] = true
		end
	end
	for _, fn in profile.Off do
		if type(raw[fn]) == "boolean" then
			values[fn] = false
		end
	end
	for key, value in raw do
		if type(value) == "boolean" and isVariant(key, raw) then
			values[key] = false
		end
	end
	return values, nil
end

-- FNV-1a 32 bits (le même calcul que tools/ironix/profil-lancement.pl), sans dépasser 2^53.
local function hash(text: string): string
	local h = 2166136261
	for i = 1, #text do
		h = bit32.bxor(h, string.byte(text, i))
		local lo = h % 65536
		local hi = (h - lo) / 65536
		h = (lo * 16777619 + ((hi * 16777619) % 65536) * 65536) % 4294967296
	end
	return string.format("%08x", h)
end
LaunchProfile.Hash = hash

function LaunchProfile.Fingerprint(): string
	local parts: { string } = {}
	for _, name in LaunchProfile.Names() do
		local profile = Data.Profiles[name]
		table.insert(parts, name .. "\n")
		for _, fn in sorted(profile.On) do
			table.insert(parts, fn .. "=1\n")
		end
		for _, fn in sorted(profile.Off) do
			table.insert(parts, fn .. "=0\n")
		end
	end
	return hash(table.concat(parts))
end

function LaunchProfile.FlagNames(features: any): { string }
	local names: { string } = {}
	for key, value in features do
		if type(key) == "string" and type(value) == "boolean" then
			table.insert(names, key)
		end
	end
	table.sort(names)
	return names
end

function LaunchProfile.Encode(features: any, names: { string }): string
	local letters = table.create(#names)
	for index, name in names do
		letters[index] = if features[name] == true then "1" else "0"
	end
	return table.concat(letters)
end

-- Interrupteurs dont la valeur en vigueur n'est pas celle du profil, triés ; sourceOf(nom) dit d'où vient la valeur.
function LaunchProfile.Gaps(name: string, features: any, sourceOf: ((flag: string) -> string)?): { Gap }
	local raw: { [string]: any } = {}
	for key, value in features do
		raw[key] = value
	end
	local values = LaunchProfile.Layer(name, raw)
	local gaps: { Gap } = {}
	if values == nil then
		return gaps
	end
	local flags: { string } = {}
	for flag in values do
		table.insert(flags, flag)
	end
	table.sort(flags)
	for _, flag in flags do
		if raw[flag] ~= values[flag] then
			table.insert(gaps, { Switch = flag, Want = values[flag], Have = raw[flag], Source = if sourceOf then sourceOf(flag) else "?" })
		end
	end
	return gaps
end

-- Ce qui ne correspond plus entre le module généré et Config/Features d'aujourd'hui.
function LaunchProfile.Structure(features: any): Structure
	local raw: { [string]: any } = {}
	for key, value in features do
		raw[key] = value
	end
	local known: { [string]: boolean } = {}
	local noSwitch: { string } = {}
	local function take(list: { string })
		for _, fn in list do
			known[fn] = true
			if type(raw[fn]) ~= "boolean" and table.find(noSwitch, fn) == nil then
				table.insert(noSwitch, fn)
			end
		end
	end
	for _, name in LaunchProfile.Names() do
		take(Data.Profiles[name].On)
		take(Data.Profiles[name].Off)
	end
	take(Data.Untouched)
	for _, fn in Data.NoSwitch do
		if type(raw[fn]) ~= "boolean" and table.find(noSwitch, fn) == nil then
			table.insert(noSwitch, fn)
		end
	end
	local notInTable: { string } = {}
	local variants = 0
	for key, value in raw do
		if type(key) == "string" and type(value) == "boolean" then
			if isVariant(key, raw) then
				variants += 1
			elseif not known[key] then
				table.insert(notInTable, key)
			end
		end
	end
	table.sort(noSwitch)
	table.sort(notInTable)
	return { NoSwitch = noSwitch, NotInTable = notInTable, DevVariants = variants }
end

-- Module de Config chargé à l'appel (après le démarrage), ou nil.
local function config(name: string): any
	local found, module = pcall(function(): any
		return Config:FindFirstChild(name)
	end)
	if not found or module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end

local function text(value: any): string
	return if value == nil then "nil" else tostring(value)
end

-- Dans Studio : un achat Robux est un achat de test (Cantin, 07/12), la coupure d'une séance candidate n'y joue pas.
local function inStudio(): boolean
	local ok, studio = pcall(function(): any
		return game:GetService("RunService"):IsStudio()
	end)
	return ok and studio == true
end

-- Achats Robux fermés MAINTENANT sur ce serveur ou ce client, et pourquoi (Config/ProductIds.PurchasesBlocked : côté
-- client, aussi sans l'état du serveur dans le jeu DEV publié).
function LaunchProfile.PurchasesBlocked(): (boolean, string?)
	local ProductIds = config("ProductIds")
	if ProductIds == nil then
		return false, nil
	elseif type(ProductIds.PurchasesBlocked) == "function" then
		local blocked, why = ProductIds.PurchasesBlocked()
		return blocked == true, why
	end
	return ProductIds.PurchasesDisabled == true, nil
end

-- État de la dose ×3 Luck : "hidden" (pas montrée), "hold" (visible, en attente de décision), "soon" (visible, produit
-- pas créé dans ce jeu) ou "sale" (en vente).
local function luck3State(Monetization: any): string
	local product = if Monetization then Monetization.ProductByKey.Luck3 else nil
	if product == nil or product.Ready ~= true then
		return "hidden"
	elseif Monetization.Luck3OnHold == true then
		return "hold"
	elseif product.Id == 0 then
		return "soon"
	end
	return "sale"
end

-- Valeurs réellement lues par les modules de Config de ce côté (serveur ou client), en texte.
function LaunchProfile.Readings(): { [string]: string }
	local out: { [string]: string } = {}
	local Features = config("Features")
	local Economy = config("Economy")
	local Rebirths = config("Rebirths")
	local Items = config("Items")
	local ProductIds = config("ProductIds")
	local Monetization = config("Monetization")
	if Economy then
		out.Economy = text(Economy.Version)
		out.WeightV2 = text(Economy.WeightIncomeV2)
		out.RebirthAllowed = text(Economy.RebirthAllowed)
	end
	if Rebirths then
		out.Rebirth = text(Rebirths.Enabled)
		out.RebirthZone = text(Rebirths.RequiredHeistZone or 0)
		local first = Rebirths.Tiers[1]
		out.Rebirth1Cash = text(if first then first.Cash else nil)
	end
	if Items then
		out.Items = text(Items.Version)
	end
	if ProductIds then
		out.IsDev = text(ProductIds.IsDev)
		-- Achats fermés maintenant : côté serveur, PurchasesDisabled ; côté client, aussi sans l'état du serveur.
		out.PurchasesOff = text((LaunchProfile.PurchasesBlocked()))
	end
	if Features then
		out.Shop = text(Features.RobuxShop == true)
	end
	if Monetization then
		out.Crate = text(Monetization.Crate.Live == true)
		out.ServerLuck = text(Monetization.ServerLuck.Enabled == true)
		out.Luck3 = luck3State(Monetization)
		local ladder = Monetization.TrainingTiers.Ladder
		out.TrainingFirst = text(if Monetization.TrainingTiers.Enabled and ladder[1] then ladder[1].Multiplier else 0)
	end
	return out
end

-- Les mêmes valeurs, telles que le profil `name` les veut (règles recopiées des modules : un contrôle croisé). Une
-- fonction absente du profil : son X en vigueur.
function LaunchProfile.Expected(name: string, features: any): { [string]: string }
	local out: { [string]: string } = {}
	local profile = Data.Profiles[name]
	if profile == nil then
		return out
	end
	local function on(fn: string): boolean
		if table.find(profile.On, fn) ~= nil then
			return true
		elseif table.find(profile.Off, fn) ~= nil then
			return false
		end
		return features[fn] == true
	end
	local version = if on("EconomyBT") then 2 else 1
	local rebirthAllowed = version ~= 2 or on("RebirthBT")
	out.Economy = text(version)
	out.WeightV2 = text(version == 2 and on("WeightIncomeV2"))
	out.RebirthAllowed = text(rebirthAllowed)
	out.Rebirth = text(on("Rebirth") and rebirthAllowed)
	local Economy = config("Economy")
	local economyTable = if Economy then Economy.Tables[version] else nil
	if economyTable then
		out.RebirthZone = text(economyTable.RebirthRequiredHeistZone or 0)
	end
	out.Items = text(if on("ItemsV3") then 3 else 2)
	out.Shop = text(on("RobuxShop"))
	out.Crate = text(on("RobuxCrate"))
	out.ServerLuck = text(on("ServerLuck"))
	local ProductIds = config("ProductIds")
	-- Achats coupés : jeu TEST ou LAB, ou Features.V1CandidatePurchases à false (le profil V1Candidate) hors de Studio
	-- (dans Studio : achats de test, jamais coupés ; Cantin, 07/12).
	out.PurchasesOff = text(GameEnv.IsTest or (not on("V1CandidatePurchases") and not inStudio()))
	local testGame = ProductIds ~= nil and ProductIds.PurchasesDisabled == true
	out.Luck3 = if not on("LuckModelV2") then "hidden" elseif on("Luck3OnHold") then "hold" elseif testGame then "soon" else "sale"
	-- L-644 (07/12) : l'échelle commence toujours à ×2 Speed (TrainingTiersNoX2, L-634, retiré).
	out.TrainingFirst = text(if on("TrainingTiers") then 2 else 0)
	return out
end

-- État des offres de la boutique Robux sur ce serveur ou ce client (Config/Monetization, Config/Boosts déjà chargés).
function LaunchProfile.Shop(): Shop
	local shop: Shop = { Live = false, PurchasesOff = false, Cut = false, Studio = false, StudioTest = false, Blocked = false, Sale = {}, Soon = {}, Hold = {}, Hidden = {} }
	local Features = config("Features")
	local Monetization = config("Monetization")
	local ProductIds = config("ProductIds")
	if Monetization == nil then
		return shop
	end
	shop.Live = Features ~= nil and Features.RobuxShop == true
	shop.PurchasesOff = Monetization.PurchasesDisabled == true
	shop.Cut = ProductIds ~= nil and ProductIds.PurchasesCut == true
	shop.Studio = inStudio()
	shop.StudioTest = shop.Studio and GameEnv.IsDev and Features ~= nil and Features.V1CandidatePurchases == false
	shop.Blocked, shop.Why = LaunchProfile.PurchasesBlocked()
	-- Achats coupés par Features.V1CandidatePurchases : tous les Ids sont lus 0. « Produit créé » se lit alors dans la
	-- table des Ids du jeu DEV (ProductIds.Dev), pour dire quelles offres se vendraient si les achats étaient permis.
	local devIds: any = if shop.Cut and ProductIds ~= nil and type(ProductIds.Dev) == "table" then ProductIds.Dev else nil
	local function created(key: string, id: any): boolean
		if devIds ~= nil then
			local devId = devIds[key]
			return type(devId) == "number" and devId ~= 0
		end
		return id ~= 0
	end
	local function place(key: string, ready: boolean, created: boolean, shownWhenNotReady: boolean)
		if ready and created then
			table.insert(shop.Sale, key)
		elseif ready or shownWhenNotReady then
			table.insert(shop.Soon, key)
		else
			table.insert(shop.Hidden, key)
		end
	end
	for _, pass in Monetization.Passes do
		place(pass.Key, pass.Ready == true, created(pass.Key, pass.Id), false)
	end
	for _, product in Monetization.Products do
		local exists = created(product.Key, product.Id)
		if product.Tiers then
			exists = false
			for index, tier in product.Tiers do
				exists = exists or created(`{product.Key}{index}`, tier.Id)
			end
		end
		local held = product.Key == "Luck3" and luck3State(Monetization) == "hold"
		place(product.Key, product.Ready == true, exists and not held, false)
		if held then
			table.insert(shop.Hold, product.Key)
		end
	end
	-- Boosts du HUD : montrés même pas codés (« Soon » au clic, RobuxShopController).
	for _, entry in Monetization.ShopBoosts do
		place(entry.Key, entry.Boost.Ready == true, created(entry.Key, entry.Boost.Id), true)
	end
	local crate = Monetization.Crate
	for _, pack in crate.Packs do
		local key = `{crate.KeyPrefix}{pack.Count}`
		if crate.Live ~= true then
			table.insert(shop.Hidden, key)
		else
			place(key, crate.Ready == true, created(key, pack.Id), true)
		end
	end
	table.sort(shop.Sale)
	table.sort(shop.Soon)
	table.sort(shop.Hold)
	table.sort(shop.Hidden)
	return shop
end

-- « clé=valeur;clé=valeur », clés triées : pour un attribut, et pour comparer serveur et client.
function LaunchProfile.Pack(map: { [string]: string }): string
	local keys: { string } = {}
	for key in map do
		table.insert(keys, key)
	end
	table.sort(keys)
	local parts: { string } = {}
	for _, key in keys do
		table.insert(parts, `{key}={map[key]}`)
	end
	return table.concat(parts, ";")
end

function LaunchProfile.Unpack(packed: any): { [string]: string }
	local map: { [string]: string } = {}
	if type(packed) ~= "string" then
		return map
	end
	for key, value in string.gmatch(packed, "([^=;]+)=([^;]*)") do
		map[key :: string] = value :: string
	end
	return map
end

return LaunchProfile
