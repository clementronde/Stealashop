--!strict
-- TelemetryService (DEV-054) : télémétrie du jeu envoyée à AnalyticsService (Partie 1, sections 9.3,
-- 14.1 et 14.2 ; noms et réglages : Config/Telemetry). Le funnel d'onboarding reste dans
-- TutorialService (DEV-046), qui l'envoie lui-même et suit l'interrupteur de Config/Telemetry.
--
-- Interrupteur : Telemetry.Enabled = false → rien n'est branché ni envoyé (une ligne dans la sortie).
--
-- Économie : AnalyticsService:LogEconomyEvent(joueur, sens, Telemetry.Currency (« Cash »), montant,
-- solde après l'opération, type de transaction, SKU, champs). Sens (Enum.AnalyticsEconomyFlowType) et
-- type (Enum.AnalyticsEconomyTransactionType, ou un type à nous) : Telemetry.Economy[genre]. Le solde
-- est le Cash du profil lu juste après l'opération (DataService.Get), dans la même exécution. Champ 1
-- = « Kind - <genre> » pour tous les envois ; champ 2 = « Level - <n> » pour une amélioration.
--   Gain (Source) :
--     Income   revenus encaissés : DisplayService.OnCashOut (plaques CollectPad_xx, départ du joueur,
--              DisplayService.CashOut). Gameplay, SKU « Income ». Regroupés par joueur (plus bas).
--     Offline  part d'un encaissement qui vient des gains hors ligne (DEV-102) : OfflineService la
--              donne par l'accroche ClaimOfflineShare (plus bas) ; le reste part en Income. TimedReward,
--              SKU « Offline », regroupés comme Income.
--   Dépenses (Sink), ShopService.OnPurchase (achat payé et donné ; un achat refusé, ou rendu parce
--   que l'octroi a échoué, ne part pas), type Shop, SKU = Id du catalogue :
--     Tool     outil (« Wrench ») ;
--     Upgrade  amélioration (« Treadmill »), champ 2 = niveau atteint ;
--     Aura, Trail (« Spark », « Dust »).
--   Robux (argent acheté en Robux, MAJ 1) : appelé par MonetizationService (DEV-100, LogEconomy plus
--   bas ; packs d'argent et pack de départ, SKU = clé du produit), seulement quand Features.RobuxShop
--   est vrai.
--   DailyReward et PlaytimeReward (récompenses, DEV-101) : appelés par RewardService pour les gains en
--   argent (« X min de revenus »), SKU Day1 à Day7, Playtime1 à Playtime60.
--   IndexReward (prime d'une zone complète de l'Index, L-083 point 7) : appelé par IndexService, SKU
--   IndexZone1 à IndexZone6.
--   a414 (vague GC7, avec Features.Analytics) : Fence (receleur et vente depuis l'écran Display, PawnShopService, SKU =
--   rareté ou Bulk), Code (CodeService, SKU = le code), TutorialGift (dons du tuto, TutorialService), HeistBonus (prime
--   au complice, StoreHeistService) ; WeeklyReward (coffre hebdomadaire, RewardService) a enfin son genre.
--   Pas encore codés, genres déjà dans la config (points d'accroche : LogEconomy, plus bas) : Fence
--   (receleur, DEV-034), Code (codes cadeaux), Defense (défenses, MAJ 2). Une défense achetée par
--   ShopService (OnPurchase avec kind « Defense ») partirait aussi en DefenseBought.
--
-- Regroupement des revenus (limite de Roblox : 120 + 20 × joueurs requêtes par minute et par
-- serveur, 240 à 6 joueurs) : un joueur qui fait des allers-retours sur une plaque de ramassage
-- encaisserait jusqu'à 10 fois par seconde (DisplayService le contrôle 10 fois par seconde). Les genres
-- Aggregate (Income) s'additionnent donc par joueur et par SKU : un envoi au plus toutes les
-- Telemetry.FlushInterval s (60), avec la somme des encaissements et le solde après le dernier. Le
-- cumul part plus tôt avant tout autre envoi d'économie du même joueur (l'ordre des soldes reste
-- juste), à l'encaissement automatique du départ, et au départ (DataService.OnProfileReleasing). Un
-- cumul ne porte pas de champ 2 ni 3. Les achats partent un par un : BuyItem est limité à 4 par
-- seconde et un profil ne peut faire que 76 achats (6 outils, 59 niveaux, 11 auras et trails).
--
-- Événements custom : AnalyticsService:LogCustomEvent(joueur, nom, 1, champs), noms dans
-- Telemetry.Events (clé → nom envoyé) :
--   TheftSuccess (PvPTheftSuccess)  le voleur dépose l'objet volé chez lui (PvPService.OnTheftEnded,
--       « Stolen ») ; joueur = le voleur ; champs : Rarity, Zone de l'objet (absent pour un Secret).
--   TheftFail (PvPTheftFail)  vol raté (« Returned » : l'objet revient à son présentoir) ; joueur = le
--       voleur ; champs : Reason (raison du portage : Bat, Died, Left, CharacterRemoved, VictimLeft,
--       NoRoom, Anomaly, Caught…), Rarity, Zone de l'objet.
--   BatBoxKnock (BatBoxKnockdown)  un coup de batte fait tomber l'objet sorti d'un colis PNJ (NPCItem ;
--       vague 50, a158 : le colis porté fermé n'existe plus, le nom de l'événement reste) d'un porteur, hors
--       zone safe (BatService.OnHit, usage « Box ») ; joueur = le frappeur ; champs : Zone du magasin,
--       Rarity de l'objet, Source (Store : magasin ; Truck : camion, StoreId « Truck_<n> » ;
--       Fortune : vitrine de la Fortune Tower, StoreId « Truck_Fortune_<n> », vague 39 ; Rain : pluie
--       d'objets, StoreId « Truck_ItemRain », vague 58).
--   ItemRainPickup, ItemRainBanked  pluie d'objets (ItemRainService, vague 58, par LogEvent) : 1re prise d'un
--       objet tombé, puis objet rangé en base ; champs : Zone, Rarity.
--   GuardCatch  un vigile rattrape le porteur d'un objet sorti d'un colis PNJ (NPCItem, vague 50 ;
--       CarryService.OnCarryEnded, raison « Caught », que GuardService donne de jour comme de nuit : résultat
--       « Dropped », l'objet tombe, ou « Failed », il revole sur son rayon ; pas un objet volé à un joueur : un
--       voleur d'objet attrapé la nuit part en TheftFail « Caught ») ; joueur = le porteur ; champs :
--       Zone du magasin, Phase (Day, Warning ou Night : NightCycleService.GetPhase), Rarity. Un joueur
--       attrapé la nuit sans rien porter ne passe pas par CarryService : il est compté par
--       GuardService.OnCatch, avec la Zone du vigile, Phase Night et Rarity None.
--   RewardClaim (RewardClaimed)  chaque récompense réclamée (RewardService, DEV-101), argent, colis ou
--       boost ; champs : Source (Daily, Playtime), Sku (Day1 à Day7, Playtime1…), Gift (Cash, Box, Boost).
--   DefenseBought  pas encore codé (défenses, MAJ 2) : point d'accroche LogEvent.
--   PotionPicked  potion ramassée (PotionService, vague 28) ; champ : Potion (Money, Strength, Invisibility ; Speed retirée le 2026-11-14).
--   Vague 41 (audit de sécurité du 14/11) :
--   RemoteRefused  demandes refusées par Net (rappel Net.OnViolation, posé ici : débit, forme des arguments,
--       mauvais sens ; un refus de débit est déjà un signalement espacé par Net) ; cumulées par joueur, remote et
--       raison, envoyées au plus RefusalFlushInterval s (60, V0) après la première du cumul et au départ ;
--       valeur = nombre ; champs Remote, Reason. Compteur de la session : GetRefusalCount ; en Studio, une ligne
--       par refus. Aucune sanction ni expulsion. Le rappel qui était déjà sur Net.OnViolation est appelé après.
--   DuplicateItem  au chargement d'un profil, un uid de ses objets (Items) déjà chez un autre joueur du serveur
--       (plantage entre les deux sauvegardes de PvPService.deposit) : avertissement dans la sortie et événement ;
--       joueur = celui qui arrive ; champs Rarity, Zone. Rien n'est retiré.
--   ZoneReached  1re entrée d'un profil dans une zone 1 à 6 (mesure de la bêta) : relevé toutes les
--       ZoneCheckInterval s (0,5, V0) de la position de chaque joueur, zone calculée comme ZoneGateController
--       (arches ZoneGate le long du couloir), jamais dans une zone safe ; valeur = temps de jeu cumulé en s
--       (Lifetime.PlaySeconds + session) ; champ Zone. Gardé dans le champ facultatif ZonesReached du profil
--       (une fois par zone et par profil) ; les zones sautées entre deux relevés comptent avec le même temps.
--   Ces trois mesures n'envoient rien quand Telemetry.Enabled est false ; le compteur, les lignes de la sortie
--   et l'avertissement des doublons restent ; ZoneReached ne note alors rien dans le profil.
--   a414 (vague GC7), seulement avec Features.Analytics :
--   WindowBroken  vitrine de magasin PNJ cassée (WindowService.OnBroken, Kind NPC ; ni porte de boutique ni cible
--       d'événement) ; joueur = le casseur ; champs Zone (attribut Zone du magasin ou de ses parents), Phase (Day,
--       Warning, Night).
--   HighRarityOpened  objet d'une rareté de Telemetry.HighRarities sorti d'un colis PNJ et porté
--       (CarryService.OnCarryStarted, NPCItem ; un objet ramassé après une chute ne compte pas deux fois : même
--       payload) ; champs Rarity, Zone, Source (Store, Truck, Fortune, Rain, comme BatBoxKnock).
--   ItemSold (PawnShopService) et LoadingTime (FunnelService) passent par LogEvent.
--   a598 (Features.RetryAfterCatch / RetryAfterCatchDev) :
--   RetryAfterCatch  après une capture comptée en GuardCatch (les deux cas plus haut), le premier coup accepté sur une
--       vitrine de magasin PNJ (WindowService.OnHit, Kind NPC), une seule fois par capture ; joueur = l'attrapé ; valeur =
--       secondes entières depuis la capture ; champs Zone (vitrine frappée), CaughtZone (capture).
--   HeistSecured (RewardService, par LogEvent) : voir Config/Telemetry.
--   Cantin 12/12 : FirstHeistZone (RewardService, par LogEvent ; voir Config/Telemetry et RewardService) ;
--   ToolBought (Features.ToolBoughtEvent / ToolBoughtEventDev) : outil acheté (ShopService.OnPurchase, genre Tool) ;
--       valeur = temps de jeu cumulé (s, comme ZoneReached) ; champs Tool, Zone (plus haute de ZonesReached, 0 sans zone),
--       Rebirths. Le prix reste dans la dépense d'économie Tool (même SKU) ; coupé : rien envoyé.
--   Les entonnoirs sont dans FunnelService (Config/Funnels).
--   L-811 (Clément 12/12, fiche ANA-001 ; Features.QuitAnalytics / QuitAnalyticsDev) : quand et pourquoi le joueur quitte,
--       module Telemetry/Quit (son en-tête dit tout) : SessionEnd, QuitAfter, TutorialStepTime, FirstUnbox, ReturnVisit et le
--       battement SessionPulse ; champs LastLeaveAt, LastMoment, LastPhase, FirstUnboxAt du profil. Branché ici : départ
--       (DataService.OnProfileReleasing, Players.PlayerRemoving, game:BindToClose), zones du relevé (ZoneEnter), événement
--       Rebirth (action Rebirth), étapes du tuto (TutorialService.OnStepChanged remplacé). Module absent (bancs) : rien.
--   L-1048 (Clément et Cantin 24/12 ; Features.FrictionMeasures / FrictionMeasuresDev) : ce qui bloque un joueur, ce qu'il
--       abandonne et d'où il part, module Telemetry/Friction (son en-tête dit tout) : Blocked, GaveUp, Lost, EscMenu, LeaveSpot,
--       SessionTech, FirstSession. Il lit l'état de Telemetry/Quit : sans lui, rien.
--
-- Noms et champs : texte sans virgule, guillemet ni apostrophe, droits ou typographiques (Roblox refuse
-- l'événement sinon, « Event field … is invalid », vu en Studio le 2026-11-07 pour le funnel). Au
-- démarrage, les noms de Config/Telemetry, les Id du catalogue (SKU) et les étapes du funnel
-- (Config/Tutorial) sont vérifiés : un avertissement par nom fautif. À l'envoi, ces caractères sont
-- retirés de tout ce que ce service envoie (noms, monnaie, types, SKU, champs) ; le funnel, envoyé
-- par TutorialService, ne l'est pas : seul l'avertissement du démarrage le protège.
--
-- Refus de Roblox : chaque appel à AnalyticsService est dans un pcall. En Studio (Roblox n'envoie rien
-- depuis Studio et peut y refuser un appel), chaque envoi écrit une ligne dans la sortie, avec la
-- raison du refus s'il y en a une ; hors de Studio, un refus avertit une fois par nom. Jamais
-- d'erreur, rien n'attend : le jeu ne dépend d'aucun envoi.
--
-- API (serveur), points d'accroche des gains, dépenses et événements à venir :
--   TelemetryService.LogEconomy(player, kind, amount, sku?, fields?) -> boolean
--       kind = clé de Telemetry.Economy ; amount > 0 ; sku : Id lisible (sinon le Sku du genre,
--       sinon kind) ; fields : jusqu'à 2 textes de plus (champs 2 et 3). À appeler juste après
--       DataService.AddCash ou SpendCash, sans yield entre les deux : le solde est lu à l'appel.
--       false si coupé, genre inconnu, montant invalide ou profil pas chargé. Un service que
--       TelemetryService écoute (ShopService, DisplayService…) ne l'appelle pas (require en boucle) :
--       il ajoute un événement On…, branché ici.
--   TelemetryService.LogEvent(player, key, fields?, value?) -> boolean
--       key = clé de Telemetry.Events ; fields : jusqu'à 3 textes ; value : nombre (1 par défaut).
--       L-811 : key « Rebirth » note aussi l'action Rebirth (Telemetry/Quit).
--   TelemetryService.GetRefusalCount(player) -> number
--       Vague 41 : demandes du joueur refusées par Net depuis son arrivée (0 si aucune).
--   TelemetryService.GetPlaySeconds(player) -> number?
--       Cantin 12/12 : temps de jeu cumulé (s), celui de ZoneReached (Lifetime.PlaySeconds + session) ; nil sans profil.
-- Point d'accroche (OfflineService le remplace en gardant celui d'avant) :
--   TelemetryService.ClaimOfflineShare(player, amount) -> number
--       Appelé à chaque encaissement (amount $) : la part qui vient des gains hors ligne, retirée de ce
--       qu'il reste à compter (0 par défaut). Une erreur ou une valeur invalide compte pour 0. Sans yield.

local AnalyticsService = game:GetService("AnalyticsService")
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Net = require(Shared.Net.Net)
local Cosmetics = require(Shared.Config.Cosmetics)
local Features = require(Shared.Config.Features)
local ProductIds = require(Shared.Config.ProductIds) -- a598 : IsDev (Features.RetryAfterCatchDev)
local Items = require(Shared.Config.Items)
local Telemetry = require(Shared.Config.Telemetry)
local Tools = require(Shared.Config.Tools)
local Tutorial = require(Shared.Config.Tutorial)
local Upgrades = require(Shared.Config.Upgrades)
local CarryTypes = require(Shared.Types.Carry)
local ProfileTypes = require(Shared.Types.Profile)

local BatService = require(script.Parent.BatService)
local CarryService = require(script.Parent.CarryService)
local DataService = require(script.Parent.DataService)
local DisplayService = require(script.Parent.DisplayService)
local GuardService = require(script.Parent.GuardService)
local NightCycleService = require(script.Parent.NightCycleService)
local PvPService = require(script.Parent.PvPService)
local ShopService = require(script.Parent.ShopService)

type Payload = CarryTypes.Payload
type EconomyKind = Telemetry.EconomyKind

-- Cumul d'un gain regroupé (Aggregate), par joueur et par genre + SKU.
type Pending = {
	kind: string,
	sku: string,
	amount: number,
	balance: number, -- solde après le dernier ajout
	count: number, -- nombre d'opérations additionnées
}

local IS_STUDIO = RunService:IsStudio()

-- Caractères que Roblox refuse dans un nom ou un champ (voir l'en-tête), cherchés en texte simple :
-- les guillemets et l'apostrophe typographiques font plusieurs octets.
local FORBIDDEN = { ",", '"', "'", "`", "’", "‘", "“", "”", "«", "»" }

-- Clés des champs custom de Roblox, dans l'ordre.
local FIELD_KEYS = {
	Enum.AnalyticsCustomFieldKeys.CustomField01.Name,
	Enum.AnalyticsCustomFieldKeys.CustomField02.Name,
	Enum.AnalyticsCustomFieldKeys.CustomField03.Name,
}

-- StoreId des colis du camion (TruckEventService : « Truck_<n> »).
local TRUCK_PREFIX = "Truck_"
-- StoreId des colis de la Fortune Tower (FortuneTowerService : « Truck_Fortune_<n> », même préfixe Truck_) :
-- catégorie à part (vague 39), lue avant celle du camion.
local FORTUNE_PREFIX = "Truck_Fortune_"

local TelemetryService = {}
-- V0 proposé, absent du doc : après les services qu'il écoute (au départ, DisplayService encaisse les
-- plaques avant que ce service vide les cumuls) et après TutorialService (200).
TelemetryService.Priority = 210
-- 11/12 (Features.PromiseFixes ; sur la table du module) : Shared/PromiseFixes s'il est là ; absent (bancs à liste de
-- modules fixe) : coupé, le code d'avant.
TelemetryService.Promise = (function(): any
	local ok, result = pcall(function(): any
		return require(Shared.PromiseFixes)
	end)
	return if ok and type(result) == "table" then result else nil
end)()

local enabled = false -- Telemetry.Enabled, lu au démarrage
local pending: { [Player]: { [string]: Pending } } = {}
local warned: { [string]: boolean } = {}
-- Membres de Enum.AnalyticsEconomyTransactionType : nom → Name du membre (rempli au démarrage).
local standardTransactions: { [string]: string } = {}

-- Vague 41 : demandes refusées (Net.OnViolation), objets en double, zones atteintes.
type RefusalEntry = { remote: string, reason: string, count: number }
local refusals: { [Player]: number } = {} -- total de la session, par joueur
local refusalBatches: { [Player]: { [string]: RefusalEntry } } = {} -- cumul pas encore envoyé
local loadedAt: { [Player]: number } = {} -- os.time() du chargement du profil (temps de jeu de la session)

local GATE_TAG = "ZoneGate"
local SAFE_ZONE_TAG = "SafeZone"
local INBOX_NAME = "_INBOX_CLEMENT"
-- L-771 (12/12) : zones allumées (#Config/Zones : 6, 7 avec Features.Zone7). Module absent ou illisible (bancs) : 6.
local MAX_ZONE: number = (function(): number
	local ok, count = pcall(function(): any
		return #(require((Shared :: any).Config.Zones) :: any)
	end)
	return if ok and type(count) == "number" and count >= 6 then count else 6
end)()
-- Module du dossier Telemetry s'il est là (bancs à liste de modules fixe : absent, rien).
local function part(name: string): any
	local ok, result = pcall(function(): any
		local folder = script.Parent:FindFirstChild("Telemetry")
		local module = if folder then folder:FindFirstChild(name) else nil
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(result) == "table" then result else nil
end
local Quit: any = part("Quit") -- L-811 (Features.QuitAnalytics)
local Friction: any = part("Friction") -- L-1048 (Features.FrictionMeasures)

------------------------------------------------------------------------------
-- Outils
------------------------------------------------------------------------------

local function log(message: string)
	if IS_STUDIO then
		print(`[TelemetryService] {message}`)
	end
end

local function warnOnce(key: string, message: string)
	if warned[key] then
		return
	end
	warned[key] = true
	warn(`[TelemetryService] {message}`)
end

-- Nom accepté par Roblox : du texte, pas vide, sans caractère interdit.
local function isSafe(text: any): boolean
	if type(text) ~= "string" or text == "" then
		return false
	end
	for _, token in FORBIDDEN do
		if string.find(text, token, 1, true) then
			return false
		end
	end
	return true
end

-- Le texte sans ses caractères interdits ; nil s'il n'en reste rien.
local function clean(value: any): string?
	if value == nil then
		return nil
	end
	local text = tostring(value)
	for _, token in FORBIDDEN do
		text = table.concat(string.split(text, token))
	end
	return if text == "" then nil else text
end

-- Valeur d'un champ custom, nom de la dimension compris (« Zone - 3 ») ; nil sans valeur.
local function field(label: string, value: any): string?
	if value == nil then
		return nil
	end
	return `{label} - {tostring(value)}`
end

-- Champs custom de Roblox : CustomField01 à 03, dans l'ordre (un nil laisse sa place vide).
local function fieldsOf(a: string?, b: string?, c: string?): ({ [string]: string }?, string)
	local out: { [string]: string } = {}
	local shown: { string } = {}
	local function put(index: number, value: string?)
		local text = clean(value)
		if text then
			out[FIELD_KEYS[index]] = text
			table.insert(shown, text)
		end
	end
	put(1, a)
	put(2, b)
	put(3, c)
	if #shown == 0 then
		return nil, ""
	end
	return out, ` ({table.concat(shown, ", ")})`
end

local function amountText(value: number): string
	return if value == math.floor(value) then string.format("%.0f", value) else tostring(value)
end

local function isValidAmount(value: any): boolean
	return type(value) == "number" and value == value and value > 0 and value < math.huge
end

-- Appelle AnalyticsService dans un pcall (voir l'en-tête). `name` sert aux avertissements.
local function send(name: string, describe: string, call: () -> ()): boolean
	local ok, err = pcall(call :: any) -- :: any : sans lui, l'ancien solveur croit que pcall ne renvoie qu'une valeur
	if IS_STUDIO then
		local refused = if ok then "" else ` (refusé par Roblox en Studio : {err})`
		print(`[TelemetryService] {describe}{refused}`)
	elseif not ok then
		warnOnce(`refused:{name}`, `{name} refusé par AnalyticsService : {err}`)
	end
	return ok
end

------------------------------------------------------------------------------
-- Économie
------------------------------------------------------------------------------

local function sendEconomy(player: Player, kindName: string, kind: EconomyKind, amount: number, balance: number, sku: string, second: string?, third: string?, note: string?)
	local flow = if kind.Flow == "Source" then Enum.AnalyticsEconomyFlowType.Source else Enum.AnalyticsEconomyFlowType.Sink
	local transaction = standardTransactions[kind.Transaction] or clean(kind.Transaction) or kindName
	local fields, shown = fieldsOf(field("Kind", kindName), second, third)
	local sign = if kind.Flow == "Source" then "+" else "-"
	local currency = clean(Telemetry.Currency) or "Cash"
	local describe = `{player.Name} : {kind.Flow} {transaction} {sku} {sign}{amountText(amount)} {currency}, solde {amountText(balance)}{shown}{note or ""}`
	send(kindName, describe, function()
		AnalyticsService:LogEconomyEvent(player, flow, currency, amount, balance, transaction, sku, fields)
	end)
end

local function flushEntry(player: Player, key: string)
	local entries = pending[player]
	local entry = if entries then entries[key] else nil
	if entries == nil or entry == nil then
		return
	end
	entries[key] = nil
	local kind: EconomyKind? = Telemetry.Economy[entry.kind]
	if kind then
		local note = if entry.count > 1 then `, {entry.count} opérations regroupées` else nil
		sendEconomy(player, entry.kind, kind, entry.amount, entry.balance, entry.sku, nil, nil, note)
	end
end

-- Envoie tout de suite les cumuls du joueur (voir l'en-tête).
local function flushPlayer(player: Player)
	local entries = pending[player]
	if entries == nil then
		return
	end
	local keys: { string } = {}
	for key in entries do
		table.insert(keys, key)
	end
	table.sort(keys)
	for _, key in keys do
		flushEntry(player, key)
	end
end

-- Gain ou dépense (voir l'en-tête et LogEconomy). Sans yield.
local function logEconomy(player: Player, kindName: string, amount: number, sku: string?, second: string?, third: string?): boolean
	if not enabled then
		return false
	end
	local kind: EconomyKind? = Telemetry.Economy[kindName]
	if kind == nil then
		warnOnce(`kind:{kindName}`, `genre « {tostring(kindName)} » absent de Config/Telemetry.Economy : rien envoyé`)
		return false
	end
	if not isValidAmount(amount) then
		warnOnce(`amount:{kindName}`, `{kindName} : montant invalide ({tostring(amount)}), rien envoyé`)
		return false
	end
	local data = DataService.Get(player)
	if data == nil then
		log(`{player.Name} : {kindName} pas envoyé, profil pas chargé`)
		return false
	end
	local balance = data.Cash
	local name = clean(sku) or clean(kind.Sku) or kindName
	if kind.Aggregate then
		local entries: { [string]: Pending } = pending[player] or {}
		pending[player] = entries
		local key = `{kindName}/{name}`
		local entry: Pending
		local existing = entries[key]
		if existing then
			entry = existing
		else
			entry = { kind = kindName, sku = name, amount = 0, balance = balance, count = 0 }
			entries[key] = entry
			local created = entry
			task.delay(Telemetry.FlushInterval, function()
				local current = pending[player]
				if current and current[key] == created then
					flushEntry(player, key)
				end
			end)
		end
		entry.amount += amount
		entry.balance = balance
		entry.count += 1
		return true
	end
	flushPlayer(player) -- les cumuls d'abord : l'ordre des soldes reste juste
	sendEconomy(player, kindName, kind, amount, balance, name, second, third, nil)
	return true
end

------------------------------------------------------------------------------
-- Événements custom
------------------------------------------------------------------------------

local function logEvent(player: Player, key: string, a: string?, b: string?, c: string?, value: number?): boolean
	if not enabled then
		return false
	end
	local configured: string? = Telemetry.Events[key]
	if configured == nil then
		warnOnce(`event:{key}`, `événement « {tostring(key)} » absent de Config/Telemetry.Events : rien envoyé`)
		return false
	end
	local name = clean(configured) or key
	local number = if type(value) == "number" and value == value and math.abs(value) < math.huge then value else 1
	local fields, shown = fieldsOf(a, b, c)
	local valueText = if number == 1 then "" else ` = {amountText(number)}`
	send(name, `{player.Name} : {name}{valueText}{shown}`, function()
		AnalyticsService:LogCustomEvent(player, name, number, fields)
	end)
	return true
end

------------------------------------------------------------------------------
-- Événements des services
------------------------------------------------------------------------------

-- Part hors ligne d'un encaissement (accroche ClaimOfflineShare), bornée à [0, amount].
local function offlineShare(player: Player, amount: number): number
	local ok, value = pcall(TelemetryService.ClaimOfflineShare, player, amount)
	if not ok or type(value) ~= "number" or value ~= value then
		warnOnce("hook:ClaimOfflineShare", `ClaimOfflineShare : erreur ou valeur invalide ({tostring(value)}), compté en Income`)
		return 0
	end
	return math.clamp(value, 0, amount)
end

local function onCashOut(player: Player, amount: number, source: DisplayService.CashOutSource)
	local offline = offlineShare(player, amount)
	if amount - offline > 0 then
		logEconomy(player, "Income", amount - offline, nil, nil, nil)
	end
	if offline > 0 then
		logEconomy(player, "Offline", offline, nil, nil, nil)
	end
	if source == "Leave" then
		flushPlayer(player) -- encaissement automatique du départ : le cumul part tout de suite
	end
end

local function onPurchase(player: Player, kind: string, id: string, price: number, level: number?)
	logEconomy(player, kind, price, id, field("Level", level), nil)
	if kind == "Defense" then
		logEvent(player, "DefenseBought", field("Defense", id), field("Level", level), nil, nil)
	end
end

local function onTheftEnded(thief: Player, _victim: Player, itemId: string, result: PvPService.TheftResult, reason: string)
	local item = Items.ById[itemId]
	local rarity = field("Rarity", if item then item.Rarity else nil)
	local zone = field("Zone", if item then item.Zone else nil)
	if result == "Stolen" then
		logEvent(thief, "TheftSuccess", rarity, zone, nil, nil)
	else
		logEvent(thief, "TheftFail", field("Reason", reason), rarity, zone, nil)
	end
end

-- Origine d'un objet sorti d'un colis, d'après le StoreId de son payload.
local function sourceOf(storeId: string): string
	return if string.sub(storeId, 1, #FORTUNE_PREFIX) == FORTUNE_PREFIX
		then "Fortune"
		elseif storeId == "Truck_ItemRain" then "Rain" -- a188 : pluie d'objets (Config/ItemRain.StoreId)
		elseif string.sub(storeId, 1, #TRUCK_PREFIX) == TRUCK_PREFIX then "Truck"
		else "Store"
end

local function onBatHit(hitter: Player, _target: Player, usage: BatService.Usage, payload: Payload?)
	if usage ~= "Box" or payload == nil then
		return
	end
	-- Vague 50 (a158) : ce qui tombe est un objet sorti d'un colis (NPCItem) ; le colis porté n'existe plus.
	if payload.Kind == "NPCItem" then
		logEvent(hitter, "BatBoxKnock", field("Zone", payload.Zone), field("Rarity", payload.Rarity), field("Source", sourceOf(payload.StoreId)), nil)
	end
end

-- a414 : objets de rareté haute déjà comptés (le payload d'un objet tombé puis ramassé est le même).
local countedPayloads: { [any]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function onCarryStarted(player: Player, payload: Payload)
	if payload.Kind ~= "NPCItem" or countedPayloads[payload] or not table.find(Telemetry.HighRarities, payload.Rarity) then
		return
	end
	countedPayloads[payload] = true
	logEvent(player, "HighRarityOpened", field("Rarity", payload.Rarity), field("Zone", payload.Zone), field("Source", sourceOf(payload.StoreId)), nil)
end

-- a414 : zone d'une vitrine, lue dans l'attribut Zone de son modèle ou d'un parent (nil : aucune).
local function zoneOfModel(model: Instance): number?
	local current: Instance? = model
	while current and current ~= Workspace do
		local zone = current:GetAttribute("Zone")
		if type(zone) == "number" then
			return zone
		end
		current = current.Parent
	end
	return nil
end

-- Ce que WindowBroken lit de WindowService.BreakInfo (WindowService chargé à l'Init, require protégé : des bancs
-- montent ce service sans lui).
type BreakInfo = { Kind: string, Model: Instance, Breaker: Player? }

local function onWindowBroken(info: BreakInfo)
	local breaker = info.Breaker
	if breaker == nil or info.Kind ~= "NPC" then
		return
	end
	local ok, phase = pcall(NightCycleService.GetPhase)
	logEvent(breaker, "WindowBroken", field("Zone", zoneOfModel(info.Model)), field("Phase", if ok then phase else nil), nil, nil)
end

-- a598 (Features.RetryAfterCatch, ou RetryAfterCatchDev dans le jeu DEV) : dernière capture comptée en GuardCatch de
-- chaque joueur (os.clock et zone), en mémoire seulement, oubliée au premier coup sur une vitrine PNJ ou au départ.
local caughtAt: { [Player]: { at: number, zone: number? } } = {}

local function retryOn(): boolean
	return Features.RetryAfterCatch == true or (Features.RetryAfterCatchDev == true and ProductIds.IsDev == true)
end

local function noteCatch(player: Player, zone: any)
	if retryOn() then
		caughtAt[player] = { at = os.clock(), zone = if type(zone) == "number" then zone else nil }
	end
end

local function onCarryEnded(player: Player, payload: Payload, result: CarryTypes.EndResult, reason: string)
	-- 11/12 (Features.PromiseFixes) : HeistEnded à chaque fin de portage d'un objet de magasin PNJ, rangé (Secured) ou non
	-- (raison de CarryService), une fois par fin de portage ; un objet tombé puis repris en a une par portage.
	local promise = TelemetryService.Promise
	if payload.Kind == "NPCItem" and promise ~= nil and promise.On() then
		local why = if result == "Consumed" then "Secured" else reason
		logEvent(player, "HeistEnded", field("Reason", why), field("Zone", payload.Zone), field("Rarity", payload.Rarity), nil)
	end
	-- Vague 50 (a158) : un porteur d'objet (NPCItem) attrapé le lâche (« Dropped », raison « Caught », L-112),
	-- sauf dans le magasin d'où vient l'objet (« Failed » : il revole sur son rayon).
	if reason ~= "Caught" or (result ~= "Failed" and result ~= "Dropped") then
		return
	end
	if payload.Kind == "NPCItem" then
		local ok, phase = pcall(NightCycleService.GetPhase)
		logEvent(player, "GuardCatch", field("Zone", payload.Zone), field("Phase", if ok then phase else nil), field("Rarity", payload.Rarity), nil)
		noteCatch(player, payload.Zone) -- a598
	end
end

-- Attrapé la nuit sans rien porter (5.12) : pas de portage, onCarryEnded ne le voit pas.
local function onGuardCatch(player: Player, zone: number, night: boolean, carrying: boolean)
	if night and not carrying then
		logEvent(player, "GuardCatch", field("Zone", zone), field("Phase", "Night"), field("Rarity", "None"), nil)
		noteCatch(player, zone) -- a598
	end
end

-- a598 (WindowService.OnHit) : le premier coup accepté sur une vitrine de magasin PNJ après une capture notée part en
-- RetryAfterCatch (valeur = secondes entières depuis la capture), puis la capture est oubliée : une seule reprise par
-- capture ; une nouvelle capture avant de frapper remplace la précédente. Casser ensuite ou non ne change rien.
local function onWindowHit(player: Player, _windowId: string, kind: string, model: Instance, _damage: number)
	local catch = caughtAt[player]
	if kind ~= "NPC" or catch == nil then
		return
	end
	caughtAt[player] = nil
	if retryOn() then
		local seconds = math.max(0, math.floor(os.clock() - catch.at))
		logEvent(player, "RetryAfterCatch", field("Zone", zoneOfModel(model)), field("CaughtZone", catch.zone), nil, seconds)
	end
end

------------------------------------------------------------------------------
-- Vague 41 : demandes refusées, objets en double, zones atteintes
------------------------------------------------------------------------------

-- Envoie le cumul des demandes refusées d'un joueur : un RemoteRefused par remote et raison.
local function flushRefusals(player: Player)
	local batch = refusalBatches[player]
	if batch == nil then
		return
	end
	refusalBatches[player] = nil
	for _, entry in batch do
		logEvent(player, "RemoteRefused", field("Remote", entry.remote), field("Reason", entry.reason), nil, entry.count)
	end
end

-- Net.OnViolation : chaque demande refusée par Net (débit, forme des arguments, mauvais sens). Net écrit
-- déjà le refus dans la sortie en Studio ; ici, le compteur du joueur, sans aucune sanction.
local function onViolation(player: Player, remoteName: string, reason: string, _detail: string)
	local total = (refusals[player] or 0) + 1
	refusals[player] = total
	log(`{player.Name} : demande refusée n° {total} de la session ({remoteName}, {reason})`)
	if not enabled then
		return
	end
	local batch = refusalBatches[player]
	if batch == nil then
		local fresh: { [string]: RefusalEntry } = {}
		batch = fresh
		refusalBatches[player] = fresh
		task.delay(Telemetry.RefusalFlushInterval, function()
			if refusalBatches[player] == fresh then
				flushRefusals(player)
			end
		end)
	end
	local key = `{remoteName}|{reason}`
	local entry = (batch :: { [string]: RefusalEntry })[key]
	if entry then
		entry.count += 1
	else
		(batch :: { [string]: RefusalEntry })[key] = { remote = remoteName, reason = reason, count = 1 }
	end
end

-- Objet en double (PvPService.deposit fait deux sauvegardes séparées : un plantage entre les deux peut laisser
-- l'objet chez le voleur et chez la victime). Au chargement d'un profil, chaque uid de ses objets est cherché
-- chez les autres joueurs du serveur. Surveillance seulement : rien n'est retiré ni changé.
local function checkDuplicates(player: Player)
	local data = DataService.Get(player)
	if data == nil then
		return
	end
	for _, other in Players:GetPlayers() do
		local otherData = if other ~= player then DataService.Get(other) else nil
		if otherData then
			for uid, item in data.Items do
				if otherData.Items[uid] ~= nil then
					warn(`[TelemetryService] objet en double : uid {uid} ({tostring(item.Id)}) chez {player.Name} et chez {other.Name} (rien n'est changé)`)
					local def = Items.ById[item.Id]
					local zone: number? = item.Zone or (if def then def.Zone else nil)
					logEvent(player, "DuplicateItem", field("Rarity", if def then def.Rarity else nil), field("Zone", zone), nil, nil)
				end
			end
		end
	end
end

-- Dans la map (Workspace, hors _INBOX_CLEMENT).
local function inMap(instance: Instance): boolean
	if not instance:IsDescendantOf(Workspace) then
		return false
	end
	local parent = instance.Parent
	while parent and parent ~= Workspace do
		if parent.Name == INBOX_NAME then
			return false
		end
		parent = parent.Parent
	end
	return true
end

local function pointOf(instance: Instance): Vector3?
	if instance:IsA("BasePart") then
		return instance.Position
	elseif instance:IsA("PVInstance") then
		return instance:GetPivot().Position
	end
	return nil
end

-- Arches de la map, [zone] = point (pivot), comme ZoneGateController côté client.
local function gatePoints(): { [number]: Vector3 }
	local points: { [number]: Vector3 } = {}
	for _, gate in CollectionService:GetTagged(GATE_TAG) do
		local zone = gate:GetAttribute("Zone")
		if type(zone) == "number" and zone >= 1 and zone <= MAX_ZONE and zone == math.floor(zone) and not points[zone] and inMap(gate) then
			local point = pointOf(gate)
			if point then
				points[zone] = point
			end
		end
	end
	return points
end

-- Zone d'une position (0 = avant la première arche), même règle que ZoneGateController : l'axe du couloir va de
-- l'arche de la plus petite zone à celle de la plus grande (à plat) ; avec une seule arche, de la zone safe vers
-- elle ; la zone est la plus grande dont l'arche est dépassée le long de cet axe.
local function zoneAt(position: Vector3, points: { [number]: Vector3 }): number
	local low, high = math.huge, -math.huge
	for zone in points do
		low = math.min(low, zone)
		high = math.max(high, zone)
	end
	if low > high then
		return 0
	end
	local to: Vector3 = points[high]
	local from: Vector3? = if low ~= high then points[low] else nil
	if not from then
		for _, safe in CollectionService:GetTagged(SAFE_ZONE_TAG) do
			local point = if inMap(safe) then pointOf(safe) else nil
			if point then
				from = point
				break
			end
		end
	end
	local origin: Vector3? = from
	if not origin then
		return 0
	end
	local flat = Vector3.new(to.X - origin.X, 0, to.Z - origin.Z)
	if flat.Magnitude < 1 then
		return 0
	end
	local axis = flat.Unit
	local best = 0
	for zone, point in points do
		if zone > best and (position - point):Dot(axis) >= 0 then
			best = zone
		end
	end
	return best
end

-- Temps de jeu cumulé (s) : celui des sessions passées (Lifetime.PlaySeconds, ajouté au départ par DataService)
-- plus la session en cours.
local function playSeconds(player: Player, data: ProfileTypes.Data): number
	local now = os.time()
	local past = data.Lifetime.PlaySeconds
	local base = if type(past) == "number" and past == past and past >= 0 then past else 0
	return math.floor(base + math.max(0, now - (loadedAt[player] or now)))
end

-- Cantin 12/12 (Features.ToolBoughtEvent, ou ToolBoughtEventDev dans le jeu DEV) : lu à chaque achat (Shared/LiveFeatures).
local function toolBoughtOn(): boolean
	return Features.ToolBoughtEvent == true or (Features.ToolBoughtEventDev == true and ProductIds.IsDev == true)
end

-- Renaissances faites (Data.Rebirths, comme RebirthService : entier ≥ 0, illisible = 0).
local function rebirthsOf(data: ProfileTypes.Data): number
	local value = (data :: any).Rebirths
	if type(value) ~= "number" or value ~= value or value < 1 or value == math.huge then
		return 0
	end
	return math.floor(value)
end

-- Cantin 12/12 : ToolBought, outil acheté à la boutique d'armes (ShopService.OnPurchase, genre Tool). Le prix est déjà dans
-- la dépense d'économie Tool (onPurchase) : seuls le temps de jeu, la zone et les renaissances manquaient. Coupé : rien.
local function onToolBought(player: Player, kind: string, id: string, _price: number, _level: number?)
	if kind ~= "Tool" or not toolBoughtOn() then
		return
	end
	local data = DataService.Get(player)
	if data == nil then
		return
	end
	local best = 0
	local reached: any = data.ZonesReached
	if type(reached) == "table" then
		for key in reached do
			local zone = tonumber(key)
			if zone and zone >= 1 and zone <= MAX_ZONE and zone % 1 == 0 and zone > best then
				best = zone
			end
		end
	end
	logEvent(player, "ToolBought", field("Tool", id), field("Zone", best), field("Rebirths", rebirthsOf(data)), playSeconds(player, data))
end

-- 1re entrée dans une zone : ZoneReached, une fois par zone et par profil (champ ZonesReached). Passer de la
-- zone 1 à la zone 3 entre deux relevés compte aussi la zone 2 (même temps de jeu).
local function checkZone(player: Player, points: { [number]: Vector3 })
	local data = DataService.Get(player)
	local character = player.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if data == nil or root == nil or not root:IsA("BasePart") then
		return
	end
	local position = root.Position
	local zone = zoneAt(position, points)
	local okSafe, safe = pcall(GuardService.IsInSafeZone :: any, position) -- :: any : voir send
	if Quit then -- L-811 : ZoneEnter (zone 0 : hub ou avant la 1re arche)
		pcall(Quit.Zone, player, if okSafe and safe == true then 0 else zone)
	end
	if zone == 0 then
		return
	end
	if okSafe and safe == true then
		return -- dans le hub (une boutique peut être au-delà d'une arche le long de l'axe)
	end
	local reached: { [string]: number } = data.ZonesReached or {}
	local played: number? = nil
	for z = 1, zone do
		local key = tostring(z)
		if reached[key] == nil then
			local seconds = played or playSeconds(player, data)
			played = seconds
			reached[key] = seconds
			data.ZonesReached = reached
			logEvent(player, "ZoneReached", field("Zone", z), nil, nil, seconds)
		end
	end
end

local function zoneLoop()
	while true do
		task.wait(Telemetry.ZoneCheckInterval)
		local points = gatePoints()
		if next(points) ~= nil then
			for _, player in Players:GetPlayers() do
				local ok, err = pcall(checkZone :: any, player, points) -- :: any : voir send
				if not ok then
					warnOnce("zone", `relevé des zones : {err}`)
				end
			end
		end
	end
end

------------------------------------------------------------------------------
-- Démarrage
------------------------------------------------------------------------------

-- Vérifie les noms envoyés à Roblox (voir l'en-tête) : renvoie le nombre de noms fautifs, et les
-- types de transaction à nous (pas des membres de Enum.AnalyticsEconomyTransactionType), triés.
local function checkNames(): (number, { string })
	local bad = 0
	local function check(what: string, text: any, fix: string?)
		if not isSafe(text) then
			bad += 1
			warn(`[TelemetryService] {what} « {tostring(text)} » vide, ou avec une virgule, un guillemet ou une apostrophe : Roblox le refuserait ({fix or "caractères retirés à l'envoi"})`)
		end
	end
	check("monnaie", Telemetry.Currency)
	for key, name in Telemetry.Events do
		check(`nom de l'événement {key}`, name)
	end
	local custom: { string } = {}
	for key, kind in Telemetry.Economy do
		check("genre d'économie", key)
		check(`type de transaction de {key}`, kind.Transaction)
		if kind.Sku ~= nil then
			check(`SKU de {key}`, kind.Sku)
		end
		if not standardTransactions[kind.Transaction] and not table.find(custom, kind.Transaction) then
			table.insert(custom, kind.Transaction)
		end
	end
	table.sort(custom)
	for _, tool in Tools.List do
		check("SKU d'outil", tool.Id)
	end
	for _, upgrade in Upgrades.List do
		check("SKU d'amélioration", upgrade.Id)
	end
	for id in Cosmetics.ById do
		check("SKU d'aura ou de trail", id)
	end
	for index, step in Tutorial.FunnelSteps do
		check(`étape {index} du funnel`, step, "TutorialService l'envoie tel quel : à corriger dans Config/Tutorial")
	end
	return bad, custom
end

------------------------------------------------------------------------------
-- L-811 : départ du joueur (Telemetry/Quit)
------------------------------------------------------------------------------

-- Features.QuitAnalytics, ou QuitAnalyticsDev dans le jeu DEV : lu à chaque envoi (Shared/LiveFeatures).
local function quitOn(): boolean
	return Features.QuitAnalytics == true or (Features.QuitAnalyticsDev == true and ProductIds.IsDev == true)
end

-- Module d'un service voisin s'il est là (bancs : absent = nil).
local function sibling(name: string): any
	local ok, result = pcall(function(): any
		local module = script.Parent:FindFirstChild(name)
		return if module then (require :: any)(module) else nil
	end)
	return if ok and type(result) == "table" then result else nil
end

-- Serveur en fermeture (ProfileStore.IsClosing, posé au début de son BindToClose) : LastAction Shutdown.
local function serverClosing(): boolean
	local ok, closing = pcall(function(): any
		local packages = (script.Parent :: any).Parent:FindFirstChild("Packages")
		local module = if packages then packages:FindFirstChild("ProfileStore") else nil
		return if module then (require :: any)(module).IsClosing else false
	end)
	return ok and closing == true
end

local function startQuit()
	local quit = Quit
	local okMarket, market = pcall(function(): any
		return game:GetService("MarketplaceService")
	end)
	quit.Start({
		LogEvent = logEvent,
		Field = field,
		On = quitOn,
		Closing = serverClosing,
		Telemetry = Telemetry,
		Tutorial = Tutorial,
		Items = Items,
		Shared = Shared,
		Players = Players,
		Marketplace = if okMarket then market else nil,
		DataService = DataService,
		CarryService = CarryService,
		GuardService = GuardService,
		NightCycleService = NightCycleService,
		PvPService = PvPService,
		ShopService = ShopService,
		DisplayService = DisplayService,
		WindowService = sibling("WindowService"),
		UnboxService = sibling("UnboxService"),
		Net = Net,
		Spawn = function(fn: () -> ())
			task.spawn(fn)
		end,
	})
	-- Étapes du tuto : accroche de TutorialService remplacée, celle d'avant gardée et appelée après.
	local tutorial = sibling("TutorialService")
	if tutorial and type(tutorial.OnStepChanged) == "function" then
		local previous: any = tutorial.OnStepChanged
		tutorial.OnStepChanged = function(player: Player, step: number, outcome: string)
			pcall(quit.StepChanged, player, step, outcome)
			previous(player, step, outcome)
		end
	end
	-- Départ : écritures du profil encore possibles (OnProfileReleasing) ; PlayerRemoving pour un profil déjà fermé ;
	-- BindToClose pour un serveur qui ferme (LastAction Shutdown).
	DataService.OnProfileReleasing(function(player: Player)
		quit.Leave(player, false)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		pcall(quit.Leave, player, false)
		task.defer(quit.Forget, player)
	end)
	pcall(function()
		game:BindToClose(function()
			quit.Close()
		end)
	end)
end

-- L-1048 : clé dont tous les présents reçoivent l'événement ; ce n'est pas une action du joueur.
local PASSIVE: { [string]: boolean } = { LiveEventStart = true, LiveEventEnd = true }

-- L-1048 (Features.FrictionMeasures, ou FrictionMeasuresDev dans le jeu DEV) : lu à chaque envoi (Shared/LiveFeatures).
local function frictionOn(): boolean
	return Features.FrictionMeasures == true or (Features.FrictionMeasuresDev == true and ProductIds.IsDev == true)
end

local function startFriction()
	local function shared(name: string): any
		local module = Shared:FindFirstChild(name)
		return if module then (require :: any)(module) else nil
	end
	local ok, err = pcall(function()
		Friction.Start({
			LogEvent = logEvent,
			Field = field,
			On = frictionOn,
			Closing = serverClosing,
			Peek = Quit.Peek,
			ZoneOf = zoneOfModel,
			Settings = Telemetry.Friction,
			Bus = shared("Friction"),
			Advice = shared("AdvicePanel"),
			Zones = (require :: any)((Shared :: any).Config.Zones),
			Players = Players,
			DataService = DataService,
			CarryService = CarryService,
			GuardService = GuardService,
			NightCycleService = NightCycleService,
			PvPService = PvPService,
			ShopService = ShopService,
			WindowService = sibling("WindowService"),
			UnboxService = sibling("UnboxService"),
			Net = Net,
			Spawn = function(fn: () -> ())
				task.spawn(fn)
			end,
		})
	end)
	if not ok then
		warn(`[TelemetryService] Friction pas démarré : {err}`)
		return
	end
	-- Après Quit (startQuit), dont l'état sert encore : son Forget est différé.
	DataService.OnProfileReleasing(function(player: Player)
		pcall(Friction.Leave, player, false)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		pcall(Friction.Leave, player, false)
		task.defer(Friction.Forget, player)
	end)
end

function TelemetryService.LogEconomy(player: Player, kind: string, amount: number, sku: string?, fields: { string }?): boolean
	local extra = fields or {}
	if Friction then
		pcall(Friction.Useful, player) -- L-1048 : récompense, vente, prime… : ce joueur n'est pas perdu
	end
	return logEconomy(player, kind, amount, sku, extra[1], extra[2])
end

-- Accroche (voir l'en-tête) : sans gains hors ligne, tout encaissement est un revenu (Income).
function TelemetryService.ClaimOfflineShare(_player: Player, _amount: number): number
	return 0
end

function TelemetryService.LogEvent(player: Player, key: string, fields: { string }?, value: number?): boolean
	local extra = fields or {}
	if key == "Rebirth" and Quit then
		pcall(Quit.Action, player, "Rebirth") -- L-811 : dernière action avant un départ
	end
	if Friction and not PASSIVE[key] then
		pcall(Friction.Useful, player) -- L-1048
	end
	return logEvent(player, key, extra[1], extra[2], extra[3], value)
end

-- Cantin 12/12 : temps de jeu cumulé (s) du joueur, le même que ZoneReached (Lifetime.PlaySeconds + session) ; nil si son
-- profil n'est pas chargé.
function TelemetryService.GetPlaySeconds(player: Player): number?
	local data = DataService.Get(player)
	return if data then playSeconds(player, data) else nil
end

-- Vague 41 : nombre de demandes refusées par Net depuis l'arrivée du joueur (0 si aucune).
function TelemetryService.GetRefusalCount(player: Player): number
	return refusals[player] or 0
end

function TelemetryService.Init()
	enabled = Telemetry.Enabled == true
	-- Vague 41, toujours branchés (télémétrie coupée : compteur et lignes de la sortie seulement) : demandes
	-- refusées et objets en double. Un rappel déjà posé sur Net.OnViolation est gardé et appelé après.
	local previous = Net.OnViolation
	Net.OnViolation = function(player: Player, remoteName: string, reason: Net.ViolationReason, detail: string)
		onViolation(player, remoteName, reason, detail)
		previous(player, remoteName, reason, detail)
	end
	DataService.OnProfileLoaded(function(player: Player)
		loadedAt[player] = os.time()
		checkDuplicates(player)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		task.defer(function()
			flushRefusals(player)
			refusals[player] = nil
			refusalBatches[player] = nil
			loadedAt[player] = nil
		end)
	end)
	if not enabled then
		print("[TelemetryService] Config.Telemetry.Enabled = false : rien n'est envoyé à AnalyticsService (économie, événements custom, funnel)")
		return
	end
	for _, item in Enum.AnalyticsEconomyTransactionType:GetEnumItems() do
		standardTransactions[item.Name] = item.Name
	end
	local bad, custom = checkNames()

	DisplayService.OnCashOut(onCashOut)
	ShopService.OnPurchase(onPurchase)
	ShopService.OnPurchase(onToolBought) -- Cantin 12/12 : l'interrupteur est lu à chaque achat
	PvPService.OnTheftEnded(onTheftEnded)
	BatService.OnHit(onBatHit)
	CarryService.OnCarryEnded(onCarryEnded)
	GuardService.OnCatch(onGuardCatch)
	if Features.Analytics == true then -- a414 (vague GC7)
		local okWindow, windowApi = pcall(require, script.Parent:FindFirstChild("WindowService") :: any)
		if okWindow and type(windowApi) == "table" and type(windowApi.OnBroken) == "function" then
			(windowApi :: any).OnBroken(onWindowBroken)
		end
		pcall(CarryService.OnCarryStarted :: any, onCarryStarted) -- protégé : bouchon de banc sans OnCarryStarted
	end
	-- a598 (RetryAfterCatch) : toujours branché, l'interrupteur est lu à chaque capture et à chaque coup (Shared/LiveFeatures).
	local okHit, hitApi = pcall(require, script.Parent:FindFirstChild("WindowService") :: any)
	if okHit and type(hitApi) == "table" and type(hitApi.OnHit) == "function" then
		(hitApi :: any).OnHit(onWindowHit)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		caughtAt[player] = nil
	end)
	task.spawn(zoneLoop) -- vague 41 : ZoneReached
	if Quit then
		startQuit()
	end
	if Quit and Friction then
		startFriction()
	end
	-- Départ : DisplayService a déjà encaissé les plaques (il s'abonne avant ce service).
	DataService.OnProfileReleasing(flushPlayer)
	Players.PlayerRemoving:Connect(function(player: Player)
		task.defer(function()
			flushPlayer(player)
			pending[player] = nil
		end)
	end)

	local names = if bad == 0 then "noms vérifiés" else `{bad} nom(s) fautif(s), voir plus haut`
	local types = if #custom == 0 then "" else ` ; types de transaction à nous : {table.concat(custom, ", ")}`
	log(`économie et événements custom branchés, {names} ; revenus regroupés toutes les {Telemetry.FlushInterval} s au plus{types}`)
end

return TelemetryService
