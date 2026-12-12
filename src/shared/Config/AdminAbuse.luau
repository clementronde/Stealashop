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

export type Boost = {
	Id: string,
	Effect: string,
	Invert: boolean,
	Label: string,
	Short: string,
	Line: string,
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
	{ Id = "Luck", Effect = "ShelfLuck", Invert = false, Label = "Luck", Short = "%s LUCK", Line = "%s luck on every box!" },
	-- Revenus des présentoirs (Income), hors gains hors ligne.
	{ Id = "Cash", Effect = "Income", Invert = false, Label = "Cash", Short = "%s CASH", Line = "%s cash for everyone!" },
	-- Gains de vitesse du tapis (TrainingGain ; L-644 : « il n'y a plus de training, c'est seulement speed »). Pas la
	-- vitesse de marche.
	{ Id = "Speed", Effect = "TrainingGain", Invert = false, Label = "Speed", Short = "%s SPEED", Line = "%s speed from treadmills!" },
	-- PV des vitrines PNJ divisés par N (WindowHealth = 1 / N).
	{ Id = "Glass", Effect = "WindowHealth", Invert = true, Label = "Weak glass", Short = "%s WEAK GLASS", Line = "Store windows %s weaker!" },
	-- Camions N fois plus fréquents (TruckDelay = 1 / N).
	{ Id = "Trucks", Effect = "TruckDelay", Invert = true, Label = "Trucks", Short = "%s TRUCKS", Line = "Trucks %s more often!" },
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
