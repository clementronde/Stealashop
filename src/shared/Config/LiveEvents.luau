--!strict
-- Événements live du samedi (MAJ 0 ; docs/claude/notes/feuille-de-route-maj.md, section 3 ; vague 51, a167).
-- Lu par EventService (serveur : planning, effets, panel admin), AdminLists (choix du panel) et
-- EventBannerController (client : bannière UI_EventBanner). Toutes les valeurs sont V0 proposées, absentes du
-- doc, sauf le rendez-vous de chaque samedi à 16 h (Paris) et les formats de la section 3.
--
-- Formats : un événement = Id, nom affiché, effet en une ligne (textes du jeu, en anglais), durée par défaut (s)
-- et effets. Un effet = un facteur (> 0, fini) ; absent = 1. Effets connus (EffectIds) et où ils jouent :
--   Income        × revenus des présentoirs, tout le serveur (DisplayService.GetIncomeMultiplier ; exclu des
--                 gains hors ligne comme les boosts : MonetizationService.GetTemporaryIncomeMultiplier)
--   ShelfLuck     × chance tirée à l'ouverture d'un colis de rayon (StoreHeistService.startOpening) : les
--                 raretés au-dessus du seuil sortent plus souvent, « ×N LUCK » affiché monte plus haut ; colis des
--                 magasins PNJ (startReveal) seulement avec Config/ShelfOpen.Reveal.EventLuck (Features.LuckRushEffect,
--                 Cantin 13/12, décision n° 10), sinon camion et fourgon seuls
--   TruckDelay    × délai entre deux camions (TruckEventService : tirage et attente en cours)
--   PotionDelay   × délai entre deux potions (PotionService.spawnInterval)
--   WindowHealth  × PV des vitrines PNJ (WindowService.computeMaxHP, recalculé à chaque tick)
--   TrainingGain  × gains du tapis (TrainingService.GetGainMultiplier)
-- Les effets s'ajoutent aux gamepasses et aux potions (multiplicateurs), jamais entre événements : un seul à la
-- fois (EventService).
--
-- Pas encore en format (section 3) : Pluie de colis (plus de colis au sol depuis a158 : elle attend une pluie
-- d'objets à décider), Nuit éternelle (la nuit ferme le couloir et se raccourcit dès qu'il est vide : règle à
-- décider), Fortune garantie (Fortune Tower coupée jusqu'à la MAJ 2).
--
-- Planning : deux listes. Weekly = les rendez-vous de chaque semaine (Cantin, 15/11 : pas de date fixe) : Event,
-- Weekday (0 = dimanche … 6 = samedi), Time = « HH:MM », Zone facultative (absente = UTC ; « Paris » = heure de
-- Paris, calculée : UTC + 1 l'hiver, UTC + 2 du dernier dimanche de mars au dernier dimanche d'octobre, 01:00 UTC),
-- Duration facultative. Vague 72 (a245, L-216 point 6) : le rendez-vous du samedi reste à 16 h à Paris toute
-- l'année, et le compte à rebours de la MAJ (Config/Codes.NextUpdateAt, UpdateCountdown d'UI_Rewards) vise ce
-- même rendez-vous (NextWeeklyStart) : une seule heure à régler, ici.
-- Schedule = les créneaux datés, ponctuels : Event = Id d'un format, Start = « AAAA-MM-JJ HH:MM » en UTC,
-- Duration facultative (s, sinon celle du format). Tous les serveurs lisent la même heure (horloge du serveur,
-- Workspace:GetServerTimeNow) : l'événement part partout à la même seconde, sans admin ; un serveur qui démarre
-- pendant le créneau le rejoint avec le temps qui reste. Slots = les créneaux datés calculés (début et fin en
-- secondes Unix), triés par début ; SlotsAt(t) = Slots plus, pour chaque rendez-vous de Weekly, le dernier créneau
-- commencé à t et le suivant (Key « <Event>@<début Unix> »). Une ligne fausse (format inconnu, date ou heure
-- illisible, durée nulle) arrête le chargement.
--
-- État répliqué (attributs du Workspace, posés par EventService seul) : IdAttribute (Id du format, absent hors
-- événement), EndsAtAttribute (fin, heure du serveur), et un attribut EffectPrefix .. <effet> par effet ≠ 1
-- (« LiveEventIncome » = 2…), que les services lisent en une ligne (absent = 1).

local DeepFreeze = require(script.Parent.DeepFreeze)

-- L-644 (Clément, 07/12 : « il n'y a plus de training, c'est seulement speed ») : avec Features.TrainingTiers (ou
-- TrainingTiersDev dans le jeu DEV, Config/ProductIds.IsDev), le week-end ×2 du tapis s'appelle « SPEED WEEKEND » ;
-- coupé : « TRAINING WEEKEND », comme avant. Config/Features et Config/ProductIds cherchés sans erreur (bancs à liste de
-- modules fixe : sans Config/Features, coupé ; sans Config/ProductIds, PROD).
local SPEED_NAMES: boolean = (function(): boolean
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
	end
	if features.TrainingTiers == true then
		return true
	elseif features.TrainingTiersDev ~= true then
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

export type Format = {
	Id: string,
	DisplayName: string, -- titre de la bannière (Title)
	Effect: string, -- effet en une ligne (Effect)
	Duration: number, -- s, durée par défaut (lancement par un admin, ligne du planning sans Duration)
	Effects: { [string]: number },
}

export type Planned = {
	Event: string,
	Start: string, -- UTC, « AAAA-MM-JJ HH:MM »
	Duration: number?,
}

export type Weekly = {
	Event: string,
	Weekday: number, -- 0 = dimanche … 6 = samedi
	Time: string, -- « HH:MM », dans Zone
	Zone: string?, -- nil = UTC, « Paris » = heure de Paris (été compris)
	Duration: number?,
}

export type Slot = {
	Key: string, -- « <Event>@<Start> » : un créneau n'est lancé qu'une fois par serveur
	Event: string,
	StartsAt: number, -- secondes Unix (UTC)
	EndsAt: number,
}

local EffectIds = { "Income", "ShelfLuck", "TruckDelay", "PotionDelay", "WindowHealth", "TrainingGain" }

local Formats: { Format } = {
	-- Le rendez-vous du samedi 16 h : ×2 revenus pour tous, camion toutes les 2 à 3 min (8 à 12 min × 0,25).
	-- Un admin distribue des colis dans le hub avec le panel (GiveBox), rien d'automatique.
	{ Id = "AdminAbuse", DisplayName = "ADMIN ABUSE", Effect = "×2 cash for everyone, trucks every 2-3 min", Duration = 30 * 60, Effects = { Income = 2, TruckDelay = 0.25 } },
	-- Chance ×3 : la chance tirée à chaque ouverture de colis de rayon est triplée.
	{ Id = "LuckRush", DisplayName = "LUCK ×3", Effect = if LUCK_P3_TEXTS then "×3 luck on every shelf box · adds up with your Luck" else "×3 luck on every shelf box", Duration = 15 * 60, Effects = { ShelfLuck = 3 } },
	-- Nuit des soldes (Partie 2, section 5) : vitrines PNJ à −50 % de PV.
	{ Id = "SaleNight", DisplayName = "SALE NIGHT", Effect = "Store windows at half health", Duration = 10 * 60, Effects = { WindowHealth = 0.5 } },
	-- Pluie d'objets (vague 58, a188 ; L-170 Q7, Clément : à la place de la pluie de colis) : aucun facteur, des objets
	-- tombent dans la rue du couloir. ItemRainService lit l'attribut LiveEvent ; valeurs : Config/ItemRain. Lancée
	-- par un admin (StartEvent), jamais au planning.
	{ Id = "ItemRain", DisplayName = "ITEM RAIN", Effect = "Items fall from the sky in the street: grab them!", Duration = 15 * 60, Effects = {} },
	-- Week-end ×2 entraînement : samedi et dimanche. L-644 : « SPEED WEEKEND » avec les paliers Speed (SPEED_NAMES plus haut).
	{ Id = "TrainingWeekend", DisplayName = if SPEED_NAMES then "SPEED WEEKEND" else "TRAINING WEEKEND", Effect = "×2 treadmill gains", Duration = 48 * 3600, Effects = { TrainingGain = 2 } },
}

-- Pluie de potions : 5 fois plus fréquentes. Lot menage-2212 (22/12) : le format n'existe que si les potions sont en jeu sur ce
-- serveur (Config/Potions.On, Features.Potions, lu au chargement) : coupées, ni proposé au panel admin, ni lancé ; rallumées, il
-- revient à sa place, après SALE NIGHT. Config/Potions absent (bancs à liste de modules fixe) : là, comme avant.
local POTIONS_ON: boolean = (function(): boolean
	local ok, potions = pcall(function(): any
		local module: any = script.Parent:FindFirstChild("Potions")
		return (require :: any)(module)
	end)
	return not (ok and type(potions) == "table" and potions.On == false)
end)()
if POTIONS_ON then
	table.insert(Formats, 4, { Id = "PotionRain", DisplayName = "POTION RAIN", Effect = "Potions spawn 5× more often", Duration = 10 * 60, Effects = { PotionDelay = 0.2 } } :: Format)
end

-- Roi de la colline (Cantin 21/12 ; HillService, Config/Hill) : le format n'existe qu'avec Features.HillEvent (ou HillEventDev
-- dans le jeu DEV), lu au chargement. Shared/LiveFeatures absent (bancs à liste de modules fixe) : coupé.
local HILL_EVENT: boolean = (function(): boolean
	local ok, on = pcall(function(): any
		return (require(script.Parent.Parent.LiveFeatures) :: any).On("HillEvent")
	end)
	return ok and on == true
end)()
if HILL_EVENT then
	table.insert(Formats, { Id = "HillKing", DisplayName = "KING OF THE HILL", Effect = "Stay alone at the flag the longest to win an item", Duration = 3 * 60, Effects = {} } :: Format)
end

-- Compte à rebours de fête (idée 8 du 22/12 ; CountdownService, Config/Countdown) : le format n'existe qu'avec
-- Features.CelebrationCountdown (ou …Dev dans le jeu DEV), lu au chargement. Lancé au panneau admin ou à une heure lue à chaud, jamais
-- par Weekly ni Schedule (NextWeeklyStart pilote l'heure de la MAJ). Module absent (bancs à liste de modules fixe) : coupé.
type CountdownConfig = { EventId: string, Party: string, Seconds: number, Messages: { Effect: string } }
local COUNTDOWN: CountdownConfig? = (function(): CountdownConfig?
	local ok, countdown = pcall(function(): any
		if (require(script.Parent.Parent.LiveFeatures) :: any).On("CelebrationCountdown") ~= true then
			return nil
		end
		return (require :: any)(script.Parent:FindFirstChild("Countdown"))
	end)
	return if ok and type(countdown) == "table" then countdown :: any else nil
end)()
if COUNTDOWN then
	table.insert(Formats, { Id = COUNTDOWN.EventId, DisplayName = `{COUNTDOWN.Party} COUNTDOWN`, Effect = COUNTDOWN.Messages.Effect, Duration = COUNTDOWN.Seconds, Effects = {} } :: Format)
end

-- Le rendez-vous du samedi, 16 h à Paris (L-216 point 6), 30 min (V0), chaque semaine ; c'est aussi l'heure de la MAJ.
local Weekly: { Weekly } = {
	{ Event = "AdminAbuse", Weekday = 6, Time = "16:00", Zone = "Paris", Duration = 30 * 60 },
}

-- Créneaux datés ponctuels : aucun (les autres formats se lancent au panel admin, StartEvent).
local Schedule: { Planned } = {}

-- Jours depuis le 1970-01-01 pour une date du calendrier grégorien (algorithme « days from civil »).
local function daysFromCivil(year: number, month: number, day: number): number
	local y = if month <= 2 then year - 1 else year
	local era = (if y >= 0 then y else y - 399) // 400
	local yoe = y - era * 400
	local mp = (month + 9) % 12
	local doy = (153 * mp + 2) // 5 + day - 1
	local doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
	return era * 146097 + doe - 719468
end

-- « AAAA-MM-JJ HH:MM » (UTC) → secondes Unix ; nil si illisible.
local function parseUtc(text: string): number?
	local ys, mos, ds, hs, mis = string.match(text, "^(%d%d%d%d)%-(%d%d)%-(%d%d) (%d%d):(%d%d)$")
	if ys == nil then
		return nil
	end
	local year, month, day = tonumber(ys) :: number, tonumber(mos) :: number, tonumber(ds) :: number
	local hour, minute = tonumber(hs) :: number, tonumber(mis) :: number
	if month < 1 or month > 12 or day < 1 or day > 31 or hour > 23 or minute > 59 then
		return nil
	end
	return daysFromCivil(year, month, day) * 86400 + hour * 3600 + minute * 60
end

local function isFactor(value: any): boolean
	return type(value) == "number" and value > 0 and value < math.huge
end

local ById: { [string]: Format } = {}
for _, format in Formats do
	assert(ById[format.Id] == nil, `Config.LiveEvents : format en double {format.Id}`)
	assert(format.Duration > 0 and format.Duration < math.huge, `Config.LiveEvents : durée de {format.Id} invalide`)
	for effect, factor in format.Effects do
		assert(table.find(EffectIds, effect) ~= nil, `Config.LiveEvents : effet inconnu {effect} ({format.Id})`)
		assert(isFactor(factor), `Config.LiveEvents : facteur de {effect} invalide ({format.Id})`)
	end
	ById[format.Id] = format
end

local Slots: { Slot } = {}
for _, planned in Schedule do
	local format = ById[planned.Event]
	assert(format ~= nil, `Config.LiveEvents : planning, format inconnu {planned.Event}`)
	local startsAt = parseUtc(planned.Start)
	assert(startsAt ~= nil, `Config.LiveEvents : planning, date illisible « {planned.Start} » (AAAA-MM-JJ HH:MM, UTC)`)
	local duration = planned.Duration or format.Duration
	assert(duration > 0 and duration < math.huge, `Config.LiveEvents : planning, durée invalide ({planned.Event} {planned.Start})`)
	table.insert(Slots, { Key = `{planned.Event}@{planned.Start}`, Event = planned.Event, StartsAt = startsAt, EndsAt = startsAt + duration })
end
table.sort(Slots, function(a: Slot, b: Slot): boolean
	return a.StartsAt < b.StartsAt
end)

-- Heure de Paris (vague 72, a245) : décalage (s) sur UTC à l'instant `t` (secondes Unix). Heure d'été du dernier
-- dimanche de mars, 01:00 UTC, au dernier dimanche d'octobre, 01:00 UTC (règle européenne). L'année est estimée
-- à un jour près, sans effet : aucun changement d'heure n'est près du 1er janvier.
local function lastSunday(year: number, month: number): number
	local nextMonthFirst = if month == 12 then daysFromCivil(year + 1, 1, 1) else daysFromCivil(year, month + 1, 1)
	local last = nextMonthFirst - 1
	return last - (last + 4) % 7 -- jour Unix 0 = jeudi, (d + 4) % 7 = 0 le dimanche
end
local function parisOffset(t: number): number
	local year = 1970 + math.floor(t / (365.2425 * 86400))
	local summerFrom = lastSunday(year, 3) * 86400 + 3600
	local summerTo = lastSunday(year, 10) * 86400 + 3600
	return if t >= summerFrom and t < summerTo then 7200 else 3600
end
local ZONES: { [string]: (number) -> number } = { Paris = parisOffset }

-- Rendez-vous de chaque semaine : premier début en heure locale de sa zone (semaine Unix 0, le jour 3 = dimanche
-- 1970-01-04), durée et décalage de la zone (nil = UTC).
local WEEK = 7 * 86400
local weeklyRules: { { Event: string, First: number, Duration: number, Offset: ((number) -> number)? } } = {}
for _, rule in Weekly do
	local format = ById[rule.Event]
	assert(format ~= nil, `Config.LiveEvents : rendez-vous, format inconnu {rule.Event}`)
	local hs, mis = string.match(rule.Time, "^(%d%d):(%d%d)$")
	local hour, minute = tonumber(hs), tonumber(mis)
	assert(hour ~= nil and minute ~= nil and hour <= 23 and minute <= 59, `Config.LiveEvents : rendez-vous, heure illisible « {rule.Time} » (HH:MM, UTC)`)
	assert(rule.Weekday == math.floor(rule.Weekday) and rule.Weekday >= 0 and rule.Weekday <= 6, `Config.LiveEvents : rendez-vous, jour invalide ({rule.Event})`)
	local duration = rule.Duration or format.Duration
	assert(duration > 0 and duration < WEEK, `Config.LiveEvents : rendez-vous, durée invalide ({rule.Event})`)
	local offset = if rule.Zone then ZONES[rule.Zone] else nil
	assert(rule.Zone == nil or offset ~= nil, `Config.LiveEvents : rendez-vous, zone inconnue « {rule.Zone} » ({rule.Event})`)
	table.insert(weeklyRules, { Event = rule.Event, First = (3 + rule.Weekday) * 86400 + hour * 3600 + minute * 60, Duration = duration, Offset = offset })
end

-- Débuts (UTC) des rendez-vous `rule` autour de `t` : le dernier commencé (en heure locale) et le suivant. Une heure
-- locale L vaut L - décalage en UTC ; le décalage est lu une heure avant L : un rendez-vous ne doit donc pas tomber
-- dans l'heure qui suit un changement d'heure (dimanche 01:00 UTC ; le samedi 16 h en est loin).
local function weeklyStarts(rule: { First: number, Offset: ((number) -> number)? }, t: number): { number }
	local offset = rule.Offset
	local localNow = if offset then t + offset(t) else t
	local last = rule.First + math.floor((localNow - rule.First) / WEEK) * WEEK
	if offset == nil then
		return { last, last + WEEK }
	end
	return { last - offset(last - 3600), last + WEEK - offset(last + WEEK - 3600) }
end

-- Créneaux à regarder à l'heure `t` : les datés, plus le dernier commencé et le suivant de chaque rendez-vous.
local function slotsAt(t: number): { Slot }
	local list = table.clone(Slots)
	for _, rule in weeklyRules do
		for _, startsAt in weeklyStarts(rule, t) do
			table.insert(list, { Key = `{rule.Event}@{startsAt}`, Event = rule.Event, StartsAt = startsAt, EndsAt = startsAt + rule.Duration })
		end
	end
	table.sort(list, function(a: Slot, b: Slot): boolean
		return a.StartsAt < b.StartsAt
	end)
	return list
end

-- Début (UTC) du prochain rendez-vous de la semaine strictement après `t`, tous rendez-vous confondus ; nil sans
-- rendez-vous. C'est l'heure de la MAJ (Config/Codes.NextUpdateAt).
local function nextWeeklyStart(t: number): number?
	local best: number? = nil
	for _, rule in weeklyRules do
		for _, startsAt in weeklyStarts(rule, t) do
			local current = best
			if startsAt > t and (current == nil or startsAt < current) then
				best = startsAt
			end
		end
	end
	return best
end

-- Chrono de la bannière : « 29:59 », « 1:05:00 ».
local function formatTimer(seconds: number): string
	local total = math.max(0, math.ceil(seconds))
	local hours = total // 3600
	local minutes = (total % 3600) // 60
	local secs = total % 60
	if hours > 0 then
		return string.format("%d:%02d:%02d", hours, minutes, secs)
	end
	return string.format("%d:%02d", minutes, secs)
end

-- L-851 (Features.EventPillsV4) : ruban et pastille de chaque format et de la chance du serveur. Id du format (ou « ServerLuck »)
-- → Factor (« ×3 » ; absent : pas de ×N, le facteur de la chance du serveur vient de l'attribut), Short (« LUCK »),
-- Color (« #RRGGBB »), Icon (rbxassetid de l'image du décor) ou Glyph (signe de repli sans image). Valeurs V0.
local Pills: { [string]: { Factor: string?, Short: string, Color: string, Icon: string?, Glyph: string? } } = {
	AdminAbuse = { Factor = "×2", Short = "CASH", Color = "#5CFF4A", Icon = "rbxassetid://70607106051026" },
	LuckRush = { Factor = "×3", Short = "LUCK", Color = "#5CFF4A", Icon = "rbxassetid://115034674544322" },
	SaleNight = { Factor = "×2", Short = "WEAK GLASS", Color = "#6FD6FF", Glyph = "💥" },
	ItemRain = { Short = "ITEM RAIN", Color = "#FFD23F", Glyph = "🎁" },
	TrainingWeekend = { Factor = "×2", Short = "SPEED", Color = "#FFD23F", Glyph = "⚡" },
	ServerLuck = { Short = "LUCK", Color = "#5CFF4A", Icon = "rbxassetid://115034674544322" },
}
if POTIONS_ON then
	Pills.PotionRain = { Factor = "×5", Short = "POTIONS", Color = "#C77DFF", Glyph = "🧪" }
end
if HILL_EVENT then
	Pills.HillKing = { Short = "KING OF THE HILL", Color = "#FFD23F", Glyph = "👑" }
end
if COUNTDOWN then
	Pills[COUNTDOWN.EventId] = { Short = COUNTDOWN.Party, Color = "#FFD23F", Glyph = "🎆" }
end
for id in Pills do
	assert(ById[id] ~= nil or id == "ServerLuck", `Config.LiveEvents : pastille sur un format inconnu {id}`)
end

-- L-851, fin (Features.EventPillsV4Finish / …Dev) : icônes de Clément des pastilles qui n'avaient qu'un signe de repli.
-- Clé de la pastille → Sources (essayées dans l'ordre : Decal de ce nom sous ReplicatedStorage/Assets, ou, pour un nom
-- « Pill_<Clé> », l'Icon de cette pastille dans son écran converti UI_EventPills_F2R) et Icon (image donnée par Clément,
-- L-871 : la basket rouge UI_Icon_SpeedBoost pour Speed). Rien trouvé : l'icône ou le signe d'avant.
local SPEED_IMAGE = "rbxassetid://114903617420676" -- L-871 : UI_Icon_SpeedBoost, image du HUD (Clément)
local PillSources: { [string]: { Sources: { string }, Icon: string? } } = {
	Abuse_Speed = { Sources = { "UI_Icon_SpeedBoost" }, Icon = SPEED_IMAGE }, -- L-871 : la basket rouge de Clément, pas UI_Icon_Event_Speed (jaune)
	Live_TrainingWeekend = { Sources = { "UI_Icon_SpeedBoost" }, Icon = SPEED_IMAGE },
	Abuse_Glass = { Sources = { "UI_Icon_Event_WeakGlass", "Pill_Abuse_Glass" } },
	Live_SaleNight = { Sources = { "UI_Icon_Event_WeakGlass", "Pill_Abuse_Glass" } },
	Abuse_Trucks = { Sources = { "UI_Icon_Event_Trucks", "Pill_Abuse_Trucks" } },
	Live_ItemRain = { Sources = { "UI_Icon_Event_ItemRain", "Pill_Live_ItemRain" } },
}

-- L-875 (Cantin 14/12 ; Features.BoostPillsAll / …Dev) : chaque boost acheté qui dure a sa pastille (et son ruban de
-- 10 s) tant qu'il dure. Holder : « Workspace » (tout le serveur) ou « Player » (le joueur local). EndsAt : attribut de
-- l'heure de fin (heure serveur, secondes depuis 1970 : Workspace:GetServerTimeNow ou os.time) ; absent ou passé = rien.
-- FactorAttribute : attribut du facteur (×N), sinon Factor fixe. Name : nom de la bulle (%s = ×N). Textes V0 de L-875.
-- Attributs posés par : Guard/Sleep (Config/Boosts.SleepGuards.EndsAtAttribute), MonetizationService (Luck3 :
-- Config/ShelfOpen.LuckV2.PersonalAttribute / PersonalEndsAtAttribute), GroupGiftService (OpenLuck.GiftAttribute /
-- GiftEndsAtAttribute), boutique Robux (×2 Cash et ×2 Speed de 30 min : CashX2Until, SpeedX2Until, os.time).
export type BoostPill = {
	Key: string,
	Holder: string,
	EndsAt: string,
	FactorAttribute: string?,
	Factor: string?,
	Name: string,
	Line: string,
	Short: string,
	Color: string,
	Sources: { string }?,
	Icon: string?,
	Glyph: string?,
}
local CLOVER = "rbxassetid://115034674544322" -- FX_Clover_Single, comme la pastille LUCK
local BoostPills: { BoostPill } = {
	{ Key = "Boost_SleepGuards", Holder = "Workspace", EndsAt = "GuardsSleepEndsAt", Name = "GUARDS ASLEEP", Line = "Guards and police won't chase you", Short = "GUARDS ASLEEP", Color = "#5B4BE0", Sources = { "UI_Icon_Sleep" }, Glyph = "zZz" },
	{ Key = "Boost_Luck3", Holder = "Player", EndsAt = "PersonalLuckEndsAt", FactorAttribute = "PersonalLuck", Name = "%s LUCK", Line = if LUCK_P3_TEXTS then "Better items for you" else "Rarer boxes for you", Short = "LUCK", Color = "#5CFF4A", Icon = CLOVER },
	{ Key = "Boost_GiftLuck", Holder = "Player", EndsAt = "GiftLuckEndsAt", FactorAttribute = "GiftLuck", Name = "%s LUCK (GIFT)", Line = "Rarer boxes for you", Short = "LUCK", Color = "#5CFF4A", Icon = CLOVER },
	{ Key = "Boost_CashX2", Holder = "Player", EndsAt = "CashX2Until", Factor = "×2", Name = "%s CASH", Line = "Double cash for you", Short = "CASH", Color = "#5CFF4A", Icon = "rbxassetid://70607106051026" },
	{ Key = "Boost_SpeedX2", Holder = "Player", EndsAt = "SpeedX2Until", Factor = "×2", Name = "%s SPEED", Line = "Double speed for you", Short = "SPEED", Color = "#FFD23F", Sources = { "UI_Icon_SpeedBoost" }, Icon = SPEED_IMAGE, Glyph = "⚡" },
}

local LiveEvents = {
	EffectIds = EffectIds,
	Pills = Pills,
	PillSources = PillSources,
	BoostPills = BoostPills,
	Formats = Formats,
	ById = ById,
	Weekly = Weekly,
	Schedule = Schedule,
	Slots = Slots,
	SlotsAt = slotsAt,
	NextWeeklyStart = nextWeeklyStart,
	ParisOffset = parisOffset,
	-- Attributs du Workspace (voir l'en-tête).
	IdAttribute = "LiveEvent",
	EndsAtAttribute = "LiveEventEndsAt",
	EffectPrefix = "LiveEvent",
	-- Luck P3 additive (Cantin 18/12) : l'effet ShelfLuck de l'événement live SEUL (Luck Rush ×3), sans la surcouche de
	-- l'admin abuse que EffectPrefix .. "ShelfLuck" comprend déjà : les deux s'additionnent (Shared/OpenLuck.P3Event, qui
	-- porte le même nom). Absent : ×1.
	OwnShelfLuckAttribute = "LiveEventOwnShelfLuck",
	-- V0 : relecture du planning toutes les TickInterval s.
	TickInterval = 1,
	-- V0 : lignes gardées dans le journal (qui, quoi, quand).
	JournalSize = 50,
	-- Écran facultatif de Clément (Contract/UI) : Title, Timer, Effect.
	BannerScreen = "UI_EventBanner",
	-- Textes du jeu (anglais), réponses au panel admin.
	Messages = {
		Started = "%s started for %s",
		Stopped = "%s stopped",
		Running = "%s is already running: stop it first.",
		NoneRunning = "No live event running.",
		Unknown = "Unknown live event.",
	},
	ParseUtc = parseUtc,
	FormatTimer = formatTimer,
}

export type LiveEvents = typeof(LiveEvents)

return DeepFreeze(LiveEvents)
