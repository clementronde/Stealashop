--!strict
-- Admin abuse (Clément, validé par Cantin, 11/12, jeu public) : des boosts choisis par un admin dans l'onglet ADMIN ABUSE
-- du panneau admin, lancés sur TOUS les serveurs du jeu à la fois (décision de Cantin), pour une durée choisie.
-- Lu par AdminAbuseService (serveur : validation, MessagingService, MemoryStore), AdminService (commande AdminAbuse),
-- AdminController (onglet) et EventBannerController (bannière). Derrière Features.AdminAbuse (partout) / AdminAbuseDev
-- (jeu DEV, TEST, LAB). Toutes les valeurs sont V0 proposées (Cantin, 11/12 et 12/12), absentes du doc.
--
-- 12/12 (Cantin : « on doit pouvoir être hyper libre sur tout ») : plusieurs boosts en même temps (un par effet ; le même
-- effet relancé remplace l'ancien, facteur et fin, sans se multiplier à lui) ; facteur tapé à la main (nombre décimal,
-- de MinFactor à MaxFactor, ≠ 1 : ×0,5 ralentit), plus de Max par boost ; durée tapée à la main (ParseMinutes, de
-- MinMinutes à MaxMinutes) ; arrêt d'un seul boost (StopOneId) ou de tous (StopId). Potions retiré de la liste (potions
-- retirées du jeu). Chaque boost se multiplie toujours à l'événement live en cours : ×2 CASH pendant le ×2 du samedi = ×4.
--
-- Un boost = un effet de Config/LiveEvents (mêmes accroches, voir son en-tête) : Id (envoyé par le panneau), Effect
-- (effet de LiveEvents, un seul boost par effet), Invert (le facteur appliqué est 1 / N : « ×N plus souvent », « ×N plus
-- fragile »), Label (bouton du panneau), Short (« ×3 LUCK ») et Line (bannière, une ligne) ; %s = « ×3 ». Un effet de
-- plus = une ligne de Boosts (l'effet doit déjà jouer dans le jeu : LiveEvents.EffectIds).

local DeepFreeze = require(script.Parent.DeepFreeze)

-- L-871 (Features.AdminBoostDecors, ou AdminBoostDecorsDev dans le jeu DEV, TEST, LAB : Config/ProductIds.IsDev) : les 5 décors
-- validés branchés (Themes, BoostThemes et icône de Speed plus bas). Lu au chargement, comme EVENT_CLEANUP de Config/Admin ;
-- Config/Features et Config/ProductIds cherchés sans erreur (bancs à liste de modules fixe : sans Config/Features, coupé ;
-- sans Config/ProductIds, PROD).
local BOOST_DECORS: boolean = (function(): boolean
	local function sibling(name: string): any
		local found, module = pcall(function(): any
			return script.Parent:FindFirstChild(name)
		end)
		if not found or module == nil then
			return nil
		end
		local ok, result = pcall(require, module :: any)
		return if ok and type(result) == "table" then result else nil
	end
	local features = sibling("Features")
	if features == nil then
		return false
	elseif features.AdminBoostDecors == true then
		return true
	elseif features.AdminBoostDecorsDev ~= true then
		return false
	end
	local ids = sibling("ProductIds")
	return ids ~= nil and ids.IsDev == true
end)()

-- Luck P3 additive (validation finale de Cantin, 18/12 nuit : « les informations commerciales doivent être parfaitement
-- exactes » ; étude luck-1812/ADDITIF.md, section 6) : Features.LuckP3, ou LuckP3Dev dans le jeu DEV (Config/ProductIds.IsDev),
-- lu au chargement : les textes de Luck Rush et des boosts d'admin disent « shelf box » (colis de rayon, magasins et rayons
-- d'événement : ces deux bonus ne comptent ni pour la roue, ni pour la caisse exclusive, ni pour les colis offerts ; la dose,
-- le gamepass et la Server Luck, eux, comptent aussi pour la roue et la caisse) et que les bonus s'additionnent. Config/Features ou Config/ProductIds absents (bancs à liste de modules fixe) : coupé, textes d'avant.
local LUCK_P3_TEXTS: boolean = (function(): boolean
	local function sibling(name: string): any
		local found, module = pcall(function(): any
			return script.Parent:FindFirstChild(name)
		end)
		if not found or module == nil then
			return nil
		end
		local ok, result = pcall(require, module :: any)
		return if ok and type(result) == "table" then result else nil
	end
	local features = sibling("Features")
	if features == nil then
		return false
	elseif features.LuckP3 == true then
		return true
	elseif features.LuckP3Dev ~= true then
		return false
	end
	local ids = sibling("ProductIds")
	return ids ~= nil and ids.IsDev == true
end)()

export type Boost = {
	Id: string,
	Effect: string,
	Invert: boolean,
	Label: string,
	Short: string,
	Line: string,
	-- L-851 (Features.EventPillsV4) : pastille et ruban. Name = nom dans la bulle ; Color = « #RRGGBB » du ruban et du nom ;
	-- Icon = image de l'événement (rbxassetid), Glyph = signe de repli quand il n'y a pas encore d'image.
	Name: string,
	Color: string,
	Icon: string?,
	Glyph: string?,
}

-- Un boost en cours, lu dans les attributs du Workspace (ReadActive, client) : temps qui reste en secondes.
export type Running = {
	Boost: Boost,
	Factor: number,
	EndsAt: number,
	Remaining: number,
}

local Boosts: { Boost } = {
	-- Chance tirée à l'ouverture d'un colis de rayon (ShelfLuck ; comptée même quand ShelfOpen.Reveal.EventLuck est
	-- coupé, par l'attribut LuckAttribute plus bas).
	{ Id = "Luck", Effect = "ShelfLuck", Invert = false, Label = "Luck", Short = "%s LUCK", Line = if LUCK_P3_TEXTS then "%s luck on every shelf box! Luck bonuses add up." else "%s luck on every box!", Name = "LUCK", Color = "#5CFF4A", Icon = "rbxassetid://115034674544322" },
	-- Revenus des présentoirs (Income), hors gains hors ligne.
	{ Id = "Cash", Effect = "Income", Invert = false, Label = "Cash", Short = "%s CASH", Line = "%s cash for everyone!", Name = "CASH", Color = "#5CFF4A", Icon = "rbxassetid://70607106051026" },
	-- Gains de vitesse du tapis (TrainingGain ; L-644 : « il n'y a plus de training, c'est seulement speed »). Pas la
	-- vitesse de marche.
	-- L-871 (AdminBoostDecors) : la basket rouge UI_Icon_SpeedBoost de Clément à la place de ⚡ ; coupé : ⚡ comme avant.
	{ Id = "Speed", Effect = "TrainingGain", Invert = false, Label = "Speed", Short = "%s SPEED", Line = "%s speed from treadmills!", Name = "SPEED", Color = "#FFD23F", Icon = if BOOST_DECORS then "rbxassetid://114903617420676" else nil, Glyph = "⚡" },
	-- PV des vitrines PNJ divisés par N (WindowHealth = 1 / N).
	{ Id = "Glass", Effect = "WindowHealth", Invert = true, Label = "Weak glass", Short = "%s WEAK GLASS", Line = "Store windows %s weaker!", Name = "WEAK GLASS", Color = "#6FD6FF", Glyph = "💥" },
	-- Camions N fois plus fréquents (TruckDelay = 1 / N).
	{ Id = "Trucks", Effect = "TruckDelay", Invert = true, Label = "Trucks", Short = "%s TRUCKS", Line = "Trucks %s more often!", Name = "TRUCKS", Color = "#FF9A3C", Glyph = "🚚" },
}

local ById: { [string]: Boost } = {}
local byEffect: { [string]: boolean } = {}
for _, boost in Boosts do
	assert(ById[boost.Id] == nil, `Config.AdminAbuse : boost en double {boost.Id}`)
	assert(not byEffect[boost.Effect], `Config.AdminAbuse : deux boosts sur l'effet {boost.Effect}`)
	assert(not string.find(boost.Id, "[^%w]"), `Config.AdminAbuse : Id {boost.Id} pas en lettres et chiffres`)
	ById[boost.Id] = boost
	byEffect[boost.Effect] = true
end

local MIN_FACTOR = 0.1
local MAX_FACTOR = 100

-- L-791 (EVT-001, EVT-002 ; Features.AdminAbuseThemes / AdminAbuseThemesDev) : admin abuse À THÈME. Un thème = des boosts
-- de la liste plus haut (lancés comme à la main, indépendants ensuite) et un décor joué chez chaque client
-- (EventThemeController : fondu de la lumière locale, pluie d'icônes, musique), lu sur le modèle Fx de
-- ReplicatedStorage/Assets/FX (« FX_Event_<Id> » de Clément : TOUTES les valeurs de lumière, de pluie et de musique sont
-- ses attributs, le code ne les recopie pas). Un seul thème à la fois : le dernier lancé remplace l'autre (ses boosts à
-- lui restent jusqu'à leur fin). Ajouter un thème = une ligne ici (Id en lettres et chiffres, boosts connus) + l'objet
-- FX_Event_<Id> de Clément ; rien d'autre. Seul CLOVERFALL est validé (Clément 12/12, V2 « bien dosé ») ; MONEY RAIN,
-- METEOR SHOWER et DISCO attendent la validation de leurs boosts (EVT-001).
--   Id, DisplayName (bannière, bouton), Label (bouton du panneau), Boosts ({ Boost = Id de boost, Factor = N }),
--   DefaultMinutes (durée quand la case du panneau est vide), Line (bannière, une ligne), Fx (nom du modèle de décor).
export type ThemeBoost = { Boost: string, Factor: number }
export type Theme = {
	Id: string,
	DisplayName: string,
	Label: string,
	Boosts: { ThemeBoost },
	DefaultMinutes: number,
	Line: string,
	Fx: string,
}

local Themes: { Theme } = {
	-- Demande de Clément (12/12) : « x2 luck, trèfles qui tombent, ciel vert » ; 6 min (EVT-001, V0).
	{ Id = "Cloverfall", DisplayName = "CLOVERFALL", Label = "Cloverfall", Boosts = { { Boost = "Luck", Factor = 2 } }, DefaultMinutes = 6, Line = if LUCK_P3_TEXTS then "Clovers are falling: ×2 luck on every shelf box!" else "Clovers are falling: ×2 luck on every box!", Fx = "FX_Event_Cloverfall" },
}
-- L-871 (Features.AdminBoostDecors) : les 4 autres décors validés par Clément le 14/12 (EVT-002, modèles FX_Event_<Id> posés dans
-- le DEV v2469). Boosts et durée : propositions d'EVT-002 (« à caler avec Clément ») : MONEY RAIN = Cash ×2, SPEED STORM = Speed ×2,
-- DISCO = Speed ×1,5 et Cash ×1,5, METEOR SHOWER = Luck ×1,5 ; 6 min. La chance de mutation prévue pour DISCO et METEOR SHOWER
-- n'existe pas encore dans le jeu : décor et boosts seulement.
if BOOST_DECORS then
	table.insert(Themes, { Id = "MoneyRain", DisplayName = "MONEY RAIN", Label = "Money Rain", Boosts = { { Boost = "Cash", Factor = 2 } }, DefaultMinutes = 6, Line = "It's raining money: ×2 cash for everyone!", Fx = "FX_Event_MoneyRain" })
	table.insert(Themes, { Id = "SpeedStorm", DisplayName = "SPEED STORM", Label = "Speed Storm", Boosts = { { Boost = "Speed", Factor = 2 } }, DefaultMinutes = 6, Line = "Speed storm: ×2 speed from treadmills!", Fx = "FX_Event_SpeedStorm" })
	table.insert(Themes, { Id = "Disco", DisplayName = "DISCO", Label = "Disco", Boosts = { { Boost = "Speed", Factor = 1.5 }, { Boost = "Cash", Factor = 1.5 } }, DefaultMinutes = 6, Line = "Disco time: ×1.5 speed and ×1.5 cash!", Fx = "FX_Event_Disco" })
	table.insert(Themes, { Id = "MeteorShower", DisplayName = "METEOR SHOWER", Label = "Meteor Shower", Boosts = { { Boost = "Luck", Factor = 1.5 } }, DefaultMinutes = 6, Line = if LUCK_P3_TEXTS then "Meteor shower: ×1.5 luck on every shelf box!" else "Meteor shower: ×1.5 luck on every box!", Fx = "FX_Event_MeteorShower" })
end

local ThemeById: { [string]: Theme } = {}
for _, theme in Themes do
	assert(ThemeById[theme.Id] == nil, `Config.AdminAbuse : thème en double {theme.Id}`)
	assert(not string.find(theme.Id, "[^%w]"), `Config.AdminAbuse : Id de thème {theme.Id} pas en lettres et chiffres`)
	for _, entry in theme.Boosts do
		assert(ById[entry.Boost] ~= nil, `Config.AdminAbuse : thème {theme.Id}, boost inconnu {entry.Boost}`)
		assert(entry.Factor >= MIN_FACTOR and entry.Factor <= MAX_FACTOR and entry.Factor ~= 1, `Config.AdminAbuse : thème {theme.Id}, facteur hors bornes`)
	end
	ThemeById[theme.Id] = theme
end

-- L-857, préréglages (Clément 13/12, maquette UI-019 v6 ; Features.AdminAbusePresets / AdminAbusePresetsDev) : un appui sur un
-- préréglage de l'onglet ABUSE remplit les lignes (× et minutes), puis LAUNCH EVENT les lance comme à la main (aucune commande de
-- plus : AdminAbuseService revalide tout). Rien n'est sauvegardé (SAVE d'un préréglage : pas encore). Valeurs V0 : WEEKEND de la
-- maquette (LUCK ×2 et CASH ×2 pendant 1 h) ; CLOVERFALL = LUCK ×2 pendant 6 min (le décor part avec Luck ×2, BoostThemes) ;
-- SPEED HOUR = SPEED ×2 pendant 1 h.
export type PresetBoost = { Boost: string, Factor: number, Minutes: number }
export type Preset = { Id: string, Label: string, Boosts: { PresetBoost } }
local BoostPresets: { Preset } = {
	{ Id = "Weekend", Label = "WEEKEND", Boosts = { { Boost = "Luck", Factor = 2, Minutes = 60 }, { Boost = "Cash", Factor = 2, Minutes = 60 } } },
	{ Id = "Cloverfall", Label = "CLOVERFALL", Boosts = { { Boost = "Luck", Factor = 2, Minutes = 6 } } },
	{ Id = "SpeedHour", Label = "SPEED HOUR", Boosts = { { Boost = "Speed", Factor = 2, Minutes = 60 } } },
}
for _, preset in BoostPresets do
	for _, entry in preset.Boosts do
		assert(ById[entry.Boost] ~= nil, `Config.AdminAbuse : préréglage {preset.Id}, boost inconnu {entry.Boost}`)
		assert(entry.Factor >= MIN_FACTOR and entry.Factor <= MAX_FACTOR and entry.Factor ~= 1, `Config.AdminAbuse : préréglage {preset.Id}, facteur hors bornes`)
		assert(entry.Minutes >= 1 / 60 and entry.Minutes <= 1440, `Config.AdminAbuse : préréglage {preset.Id}, durée hors bornes`)
	end
end

local THEME_ATTRIBUTE = "AdminAbuseTheme"
local THEME_ENDS_AT_ATTRIBUTE = "AdminAbuseThemeEndsAt"

-- L-791 : thème en cours d'après les attributs du Workspace (posés par AdminAbuseService seul) ; nil sans thème, thème
-- inconnu ou fini. `now` = heure du serveur.
local function readTheme(workspace: Instance, now: number): { Theme: Theme, EndsAt: number, Remaining: number }?
	local id = workspace:GetAttribute(THEME_ATTRIBUTE)
	local endsAt = workspace:GetAttribute(THEME_ENDS_AT_ATTRIBUTE)
	local theme = if type(id) == "string" then ThemeById[id] else nil
	if theme == nil or type(endsAt) ~= "number" or endsAt ~= endsAt or endsAt <= now then
		return nil
	end
	return { Theme = theme, EndsAt = endsAt, Remaining = endsAt - now }
end

local function finite(value: any): number?
	return if type(value) == "number" and value == value and value > -math.huge and value < math.huge then value else nil
end

-- Facteur arrondi au centième (×2.5, ×0.25, ×1.05).
local function roundFactor(factor: number): number
	return math.round(factor * 100) / 100
end

-- « ×3 », « ×2.5 », « ×0.25 ».
local function factorText(factor: number): string
	local text = string.format("%.2f", roundFactor(factor))
	text = (string.gsub(text, "0+$", ""))
	text = (string.gsub(text, "%.$", ""))
	return "×" .. text
end

-- Nombre décimal tapé (« 2.5 », « 2,5 », « .5 ») ; nil si illisible.
local function decimal(text: string): number?
	local clean = (string.gsub(text, ",", "."))
	if string.match(clean, "^%d+%.?%d*$") == nil and string.match(clean, "^%.%d+$") == nil then
		return nil
	end
	return finite(tonumber(clean))
end

-- Facteur tapé dans le panneau (« 3 », « ×2,5 », « x0.5 ») ou nombre reçu ; nil si illisible. Bornes : FactorOk.
local function parseFactor(value: any): number?
	if type(value) == "number" then
		return finite(value)
	end
	if type(value) ~= "string" then
		return nil
	end
	local text = (string.gsub(value, "%s", ""))
	text = (string.gsub(text, "×", ""))
	text = (string.gsub(text, "^[xX]", ""))
	text = (string.gsub(text, "[xX]$", ""))
	return if text ~= "" then decimal(text) else nil
end

-- Facteur permis : fini, de MinFactor à MaxFactor, et pas ×1 (sans effet) une fois arrondi.
local function factorOk(factor: number?): boolean
	return factor ~= nil and finite(factor) ~= nil and factor >= MIN_FACTOR and factor <= MAX_FACTOR and roundFactor(factor) ~= 1
end

-- Durée tapée, en minutes : « 15 », « 2.5 », « 2,5 », « 90m », « 45s », « 2h », « 1h30 », « 1h 30min » (un nombre sans
-- unité compte en minutes ; un nombre qui suit « m » ou « min » compte en secondes : « 1m30 » = 1 min 30 s ; après « h » il compte en minutes : « 1h30 ») ; ou un nombre de minutes. nil si illisible. Bornes : MinMinutes à MaxMinutes (à vérifier).
local UNITS: { [string]: number } = { [""] = 1, m = 1, mn = 1, min = 1, h = 60, s = 1 / 60, sec = 1 / 60 }
local function parseMinutes(value: any): number?
	if type(value) == "number" then
		return finite(value)
	end
	if type(value) ~= "string" then
		return nil
	end
	local text = string.lower((string.gsub(value, "%s", "")))
	if text == "" or #text > 20 then
		return nil
	end
	local total, used = 0, 0
	local previous = ""
	for rawDigits, rawUnit in string.gmatch(text, "([%d%.,]+)(%a*)") do
		local digits, unit = tostring(rawDigits), tostring(rawUnit)
		local number = decimal(digits)
		-- « 1m30 » : le nombre nu qui suit des minutes compte en secondes.
		local scale = if unit == "" and (previous == "m" or previous == "mn" or previous == "min") then 1 / 60 else UNITS[unit]
		previous = unit
		if number == nil or scale == nil then
			return nil
		end
		total += number * scale
		used += #digits + #unit
	end
	if used ~= #text then
		return nil -- autre chose que des nombres et des unités
	end
	return finite(total)
end

-- « 45 s », « 15 min », « 2.5 min », « 1 h », « 1 h 30 ».
local function minutesText(minutes: number): string
	if minutes < 1 then
		return `{math.round(minutes * 60)} s`
	end
	local function short(value: number): string
		local rounded = math.round(value * 10) / 10
		return if rounded == math.floor(rounded) then string.format("%d", rounded) else string.format("%.1f", rounded)
	end
	if minutes < 60 then
		return `{short(minutes)} min`
	end
	local hours = math.floor(minutes / 60)
	local rest = minutes - hours * 60
	return if rest < 0.05 then `{hours} h` else `{hours} h {short(rest)}`
end

-- Facteurs appliqués aux effets de LiveEvents pour ce boost à N.
local function effectsOf(boost: Boost, factor: number): { [string]: number }
	return { [boost.Effect] = if boost.Invert then 1 / factor else factor }
end

local LIST_ATTRIBUTE = "AdminAbuseList"
local FACTOR_PREFIX = "AdminAbuseFactor_"
local ENDS_AT_PREFIX = "AdminAbuseEndsAt_"

-- Boosts en cours d'après les attributs du Workspace (posés par AdminAbuseService seul), dans l'ordre de lancement ;
-- `now` = heure du serveur (Workspace:GetServerTimeNow). Un attribut faux ou un boost fini est sauté.
local function readActive(workspace: Instance, now: number): { Running }
	local list: { Running } = {}
	local ids = workspace:GetAttribute(LIST_ATTRIBUTE)
	if type(ids) ~= "string" then
		return list
	end
	for _, id in string.split(ids, ",") do
		local boost = ById[id]
		local factor = if boost then finite(workspace:GetAttribute(FACTOR_PREFIX .. id)) else nil
		local endsAt = if boost then finite(workspace:GetAttribute(ENDS_AT_PREFIX .. id)) else nil
		if boost and factor and endsAt and endsAt > now then
			table.insert(list, { Boost = boost, Factor = factor, EndsAt = endsAt, Remaining = endsAt - now })
		end
	end
	return list
end

local AdminAbuse = {
	Boosts = Boosts,
	ById = ById,
	-- Raccourcis du panneau (FactorList) ; la case FactorBox accepte n'importe quel facteur permis.
	Presets = { 2, 3, 5 } :: { number },
	-- 12/12 (V0) : garde-fou contre les fautes de frappe et l'overflow, le même pour tous les boosts ; ×1 refusé.
	MinFactor = MIN_FACTOR,
	MaxFactor = MAX_FACTOR,
	-- 12/12 (V0) : durée en minutes, décimales permises (1 s à 24 h ; Cantin 12/12 : « très libre sur la durée »), et celle du panneau quand la case est vide.
	MinMinutes = 1 / 60,
	MaxMinutes = 1440,
	DefaultMinutes = 15,
	-- Text de la commande AdminAbuse : StopId arrête tous les boosts sur tous les serveurs ; StopOneId arrête le seul
	-- boost dont l'Id est en text2. Jamais un Id de boost.
	StopId = "StopAll",
	StopOneId = "Stop",
	-- MessagingService : sujet des messages (Start, Stop) ; version du format envoyé, versions comprises à la réception
	-- (1 = format du 11/12, un seul boost : son Stop arrête tout).
	Topic = "AdminAbuse_v1",
	Version = 2,
	Versions = { 1, 2 } :: { number },
	-- MemoryStore (SortedMap StoreName) : une clé par boost (StoreKeyPrefix .. Id : son dernier Start ou Stop) et une
	-- clé StopAllKey (le dernier STOP ALL), pour un serveur qui démarre pendant les boosts et pour rattraper un message
	-- perdu ; toutes relues (StoreRange clés au plus) toutes les PollSeconds s. La clé StoreKey du format 1 est relue
	-- aussi, jamais écrite. Expiration : fin du boost + StoreMargin s (un Stop : MaxMinutes min + StoreMargin s).
	StoreName = "AdminAbuse_v1",
	StoreKey = "Active",
	StoreKeyPrefix = "Boost_",
	StopAllKey = "StopAll",
	StoreRange = 50,
	StoreMargin = 120,
	PollSeconds = 30,
	-- Écart d'horloge toléré entre deux serveurs (s) : un message daté de plus tard que maintenant + ClockSkew est refusé.
	ClockSkew = 60,
	-- Longueur maximale d'un nom ou d'un nonce reçu.
	MaxTextLength = 40,
	-- Attributs du Workspace posés par AdminAbuseService seul (le client les lit, il n'en décide rien) : ListAttribute =
	-- Ids des boosts en cours séparés par des virgules (ordre de lancement), et pour chacun FactorPrefix .. Id (N) et
	-- EndsAtPrefix .. Id (fin, heure du serveur, Workspace:GetServerTimeNow) ; LuckAttribute = la chance du boost Luck
	-- seule (lue par StoreHeistService.startReveal quand le bonus des événements y est coupé).
	ListAttribute = LIST_ATTRIBUTE,
	FactorPrefix = FACTOR_PREFIX,
	EndsAtPrefix = ENDS_AT_PREFIX,
	LuckAttribute = "AdminAbuseShelfLuck",
	-- Attribut posé sur chaque admin de UserIds quand l'interrupteur est allumé : l'onglet ADMIN ABUSE n'est montré qu'alors.
	OnAttribute = "AdminAbuseOn",
	-- L-791 (Features.AdminAbuseThemes / …Dev) : admin abuse à thème (voir Themes plus haut).
	Themes = Themes,
	ThemeById = ThemeById,
	-- Text de la commande AdminAbuse qui lance un thème : ThemePrefix .. Id (« Theme:Cloverfall » ; jamais un Id de boost,
	-- qui n'a que des lettres et des chiffres), text2 = durée tapée (vide : DefaultMinutes du thème), value ignorée.
	-- Arrêt du seul thème : StopOneId avec text2 = ThemeStopId (ses boosts restent) ; STOP ALL arrête aussi le thème.
	ThemePrefix = "Theme:",
	ThemeStopId = "Theme",
	-- Messages MessagingService du thème : format 3 (Kind « Theme » ou « ThemeStop »), lus seulement thèmes allumés ; les
	-- boosts d'un thème partent en format 2 (Version), compris aussi par un serveur plus ancien. Clé ThemeKey du MemoryStore.
	ThemeVersion = 3,
	ThemeKey = "Theme",
	-- Attributs du Workspace posés par AdminAbuseService seul : Id du thème en cours et sa fin (heure du serveur).
	ThemeAttribute = THEME_ATTRIBUTE,
	ThemeEndsAtAttribute = THEME_ENDS_AT_ATTRIBUTE,
	-- Attribut posé sur chaque admin de UserIds quand les thèmes sont allumés : boutons de ThemeList montrés seulement alors.
	ThemesOnAttribute = "AdminAbuseThemesOn",
	-- Décor : dossier des modèles FX_Event_<Id> sous ReplicatedStorage (Assets/FX).
	FxPath = "Assets/FX",
	-- Point 7 de L-791 : un événement live de Config/LiveEvents qui porte un thème (même décor, même contrôleur), Id de
	-- l'événement → Id du thème. V0 : aucun (ITEM RAIN sans thème tant que Clément n'en a pas choisi un) ; exemple :
	-- ItemRain = "Cloverfall". Un thème d'admin abuse en cours passe devant.
	-- Cantin 14/12 : l'événement LUCK ×3 (LuckRush) prend le décor CLOVERFALL de Clément (décor seul : son ×3 reste celui
	-- de Config/LiveEvents, les boosts du thème ne sont pas lancés). Montré seulement thèmes allumés (AdminAbuseThemes).
	LiveEventThemes = { LuckRush = "Cloverfall" } :: { [string]: string },
	-- L-880 point 3 (Clément ; Features.AdminL880) : un admin abuse (boost lancé à la main, sans thème) qui porte aussi un décor :
	-- Id du boost → { Theme = Id du thème, MinFactor = facteur à partir duquel le décor part }. Décor seul (les boosts du thème
	-- ne sont pas lancés). Un thème d'admin abuse en cours passe devant. V0 : Luck ×2 ou plus → CLOVERFALL.
	-- L-871 (Features.AdminBoostDecors) : aussi Cash ×2 ou plus → MONEY RAIN, Speed ×2 ou plus → SPEED STORM (même seuil V0 que Luck).
	BoostThemes = (if BOOST_DECORS
		then {
			Luck = { Theme = "Cloverfall", MinFactor = 2 },
			Cash = { Theme = "MoneyRain", MinFactor = 2 },
			Speed = { Theme = "SpeedStorm", MinFactor = 2 },
		}
		else { Luck = { Theme = "Cloverfall", MinFactor = 2 } }) :: { [string]: { Theme: string, MinFactor: number } },
	-- L-871 : vrai quand Features.AdminBoostDecors (ou …Dev dans le jeu DEV) était allumé au chargement (bancs, panneau).
	BoostDecorsOn = BOOST_DECORS,
	ReadTheme = readTheme,
	BoostPresets = BoostPresets, -- L-857 (voir plus haut)
	-- Écran facultatif de Clément (Contract/UI) : Title, Boost, Timer, Effect (un boost), List.Template (RowBoost,
	-- RowTimer : un rang par boost quand il y en a plusieurs ; absent, le code dessine son repli au même endroit).
	-- Absent : UI_EventBanner (Title, Timer, Effect), où les boosts passent devant l'événement live.
	BannerScreen = "UI_AdminAbuseBanner",
	BannerTitle = "ADMIN ABUSE",
	-- Textes du jeu (anglais), réponses au panneau admin.
	Messages = {
		Off = "Admin abuse is off (Features.AdminAbuse).",
		NotListed = "Admin abuse: listed admins only.",
		UnknownBoost = "Unknown boost.",
		BadFactor = "Multiplier must be %s to %s, not ×1 (e.g. 2, 2.5, 0.5).",
		BadMinutes = "Duration must be %s to %s (e.g. 15, 90m, 2h, 1h30, 45s).",
		Started = "ADMIN ABUSE %s for %s on all servers",
		Replaced = "ADMIN ABUSE %s for %s on all servers (replaces %s)",
		StartedLocal = "ADMIN ABUSE %s for %s on THIS server only (%s)",
		Stopped = "Admin abuse stopped on all servers",
		StoppedLocal = "Admin abuse stopped on THIS server only (%s)",
		StoppedOne = "%s stopped on all servers",
		StoppedOneLocal = "%s stopped on THIS server only (%s)",
		-- L-791 : thèmes.
		ThemesOff = "Themed admin abuse is off (Features.AdminAbuseThemes).",
		UnknownTheme = "Unknown theme.",
		ThemeStarted = "%s (%s) for %s on all servers",
		ThemeStartedLocal = "%s (%s) for %s on THIS server only (%s)",
		ThemeStopped = "Theme stopped on all servers (boosts keep running)",
		ThemeStoppedLocal = "Theme stopped on THIS server only (%s)",
	},
	FactorText = factorText,
	RoundFactor = roundFactor,
	ParseFactor = parseFactor,
	FactorOk = factorOk,
	ParseMinutes = parseMinutes,
	MinutesText = minutesText,
	EffectsOf = effectsOf,
	ReadActive = readActive,
}

export type AdminAbuse = typeof(AdminAbuse)

return DeepFreeze(AdminAbuse)
