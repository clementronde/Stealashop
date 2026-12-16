--!strict
-- OfflineService (DEV-102) : gains hors ligne (Partie 2, section 3 ; liaison L-084, point 1 ; écran Claim
-- UI_Offline de Clément, L-092 3f ; réglages dans Config/Offline).
--
-- Rôle : au retour d'un joueur, sa boutique a gagné pendant son absence
--   gain = absence × revenu par seconde au départ × Offline.Rate
-- absence = maintenant − Offline.LastSeenAt du profil, au plus Offline.MaxHours h ; revenu au départ =
-- Offline.Income du profil : les objets exposés (DisplayService.GetIncome) × le M global
-- (DisplayService.GetGlobalMultiplier : Premium, ×2 Argent, index…), sans les boosts temporaires (boost
-- ×2 argent, compté seulement en jeu : Partie 2, section 4 ; MonetizationService.GetTemporaryIncomeMultiplier).
-- Depuis la vague 22 (L-092 3f), le gain n'est plus versé tout de suite : ses dollars entiers s'ajoutent à
-- Offline.Pending du profil (les centimes sont perdus, comme avant), montrés au client par l'attribut
-- Offline.PendingAttribute (« OfflinePending ») du Player ; OfflineController ouvre alors l'écran UI_Offline,
-- dont le bouton Claim envoie le remote ClaimOffline (sans argument). Au Claim, tout Offline.Pending est versé
-- dans l'argent (DisplayService.AddOfflineEarnings, source « Offline » des encaissements, comme avant),
-- puis remis à 0, dans la même exécution, sans yield.
--
-- Jamais perdu, jamais payé deux fois : le montant en attente vit dans le profil, sauvegardé avec lui.
--   - pas réclamé (joueur parti, écran fermé par un autre écran du groupe Menu, serveur qui plante après une
--     sauvegarde) : il reste dans Offline.Pending ; l'écran se rouvre (OfflineController) et, au retour
--     suivant, le nouveau gain s'y ajoute : tout est montré et réclamé en une fois ;
--   - réclamé : versé et remis à 0 ensemble, dans le même profil, sauvegardés ensemble ; un 2e Claim (double
--     clic, remote rejoué) trouve 0 et ne verse rien. ProfileStore n'ouvre un profil que sur un serveur à la
--     fois (verrou de session) : un autre serveur ne lit Pending qu'après la fin de session de celui-ci ;
--   - versement refusé (profil absent) : Pending n'est pas touché.
-- Aucun message au retour (l'écran le remplace). Le bouton DoubleButton (×2 contre des Robux) : « Soon » sans
-- Features.OfflineX2 (OfflineController) ; allumé (Cantin 17/12, 49 R$), le client ouvre la fenêtre d'achat du produit
-- Config/Monetization.OfflineDouble et le reçu, par le chemin idempotent commun de MonetizationService (une fois par
-- PurchaseId), appelle ClaimPaid : Offline.PaidMultiplier × tout Offline.Pending versé, puis remis à 0, comme un Claim.
-- Rien en attente au reçu (Claim parti avant, autre séance) : PaidProblem le dit, et MonetizationService laisse le reçu à
-- Roblox (NotProcessedYet, rien donné ni noté) : il est rappelé plus tard et sert sur les gains en attente suivants.
--
-- Profil (v6, Types/Profile.Offline), écrit par ce service seulement, sur le serveur :
--   - LastSeenAt = os.time() et Income = revenu ci-dessus, toutes les Offline.SnapshotInterval s de jeu
--     (un serveur qui plante ne fait perdre que les dernières secondes : la sauvegarde automatique de
--     ProfileStore emporte une heure récente), puis LastSeenAt seul au départ (DataService.OnProfileReleasing) ;
--   - Income n'est relevé qu'en jeu, tant que le joueur a une boutique (PlotService.GetPlot) : au départ,
--     la boutique peut être libérée et le compte de DisplayService oublié juste avant la sauvegarde, et le
--     revenu tomberait à 0. Le dernier relevé (au plus SnapshotInterval s plus tôt) est celui du départ ;
--   - Pending (vague 22) : dollars entiers en attente du Claim. Champ facultatif, sans changement de version
--     (comme IndexRewards) : absent = 0. Une valeur illisible (pas un nombre fini ≥ 0) repart à 0, avec un
--     avertissement.
--
-- Sécurité : le seul remote, ClaimOffline, n'a aucun argument (forme et débit contrôlés par Net) : le
-- montant est celui du profil. Ne donnent rien :
--   - un profil sans heure (LastSeenAt = 0 : profil d'avant la v6, profil neuf) ;
--   - une heure de départ dans le futur, ou une horloge qui recule (maintenant ≤ LastSeenAt) : l'heure
--     repart de maintenant, sans gain ;
--   - un revenu ou une heure illisible (pas un nombre fini ≥ 0 ; la migration v6 les remet déjà à 0) ;
--   - un profil ouvert sur deux serveurs : ProfileStore n'en laisse qu'une session active. Le serveur
--     qui perd la session n'écrit plus rien (DataService.Get = nil) ; celui qui la reprend lit l'heure
--     écrite par l'autre à sa dernière sauvegarde : l'absence est le vrai temps sans jeu, jamais compté
--     deux fois. Chaque retour remet LastSeenAt à maintenant et ajoute le gain à Pending tout de suite,
--     ensemble : un 2e chargement ne redonne rien ;
--   - un Claim sans rien en attente (moins de 1 $).
-- Avec Rate = 1, revenir souvent ne rapporte pas plus que rester (le gain est ce que la boutique aurait
-- encaissé en jeu, boost en moins).
--
-- Télémétrie : la part d'un encaissement qui vient des gains hors ligne part en économie « Offline »,
-- le reste en « Income » (accroche TelemetryService.ClaimOfflineShare, posée ici). Les gains hors ligne
-- sont comptés en premier dans l'encaissement qui suit le Claim (le versement du Claim lui-même).
--
-- API (côté serveur) :
--   OfflineService.ComputeEarnings(lastSeenAt, now, income, maxHours?) -> (gain, seconds)
--       Le calcul seul, sans rien toucher : seconds = absence comptée (0 à maxHours × 3600 ; maxHours absent : Offline.MaxHours), gain =
--       seconds × income × Rate ; (0, 0) pour une heure inconnue, dans le futur ou illisible. À garder
--       séparé : si un jour les gains hors ligne vont sur les plaques de chaque présentoir, on
--       l'appellera par présentoir, avec le revenu de chacun.
--   OfflineService.GetIncome(player) -> number
--       Revenu compté hors ligne en ce moment ($/s) : exposé × M global ÷ boosts temporaires.
--   OfflineService.GetPending(player) -> number
--       Dollars entiers en attente du Claim (0 sans profil). Pour les bancs et la barre de commande.
--   OfflineService.Claim(player) -> number
--       Ce que fait le remote ClaimOffline : verse tout Offline.Pending dans l'argent et le remet à 0 ;
--       renvoie le montant versé (0 : rien en attente, ou profil absent). Sans yield.
--   OfflineService.PaidProblem(player) -> string?
--       Cantin 17/12 (Features.OfflineX2) : raison de ne pas livrer le ×2 maintenant (profil absent, rien en attente), ou nil.
--   OfflineService.ClaimPaid(player) -> number
--       Le don du reçu ×2 (MonetizationService) : verse Offline.PaidMultiplier × tout Offline.Pending et le remet à 0 ;
--       renvoie le montant versé ; erreur si rien n'est versé (don à refaire, PendingGrants). Sans yield.
--
-- Choix V0 (Config/Offline) : Rate = 1 et MaxHours = 4, à valider avec Clément (le doc dit 10 % pendant
-- 4 h, Clément « tout l'argent » ; plafond repris du doc). SnapshotInterval = 5 s, OpenDelay = 3 s.
--
-- a481 (Cantin, 25/11) : 4 h de base, +30 min par nœud OfflineTime1 et OfflineTime2 de l'arbre, 5 h au plus. Au retour
-- (et au crochet OfflineTest), le plafond = Offline.CapHours(profil.SkillTree) : niveaux lus dans le profil, écrits par
-- SkillTreeService seul (BuySkill validé) ; aucun remote, aucune valeur venue du client. ComputeEarnings borne en plus
-- tout plafond à Offline.MaxCapHours. Interrupteur coupé (Features.SkillOfflineTime / SkillOfflineTimeDev) : 4 h pour tous.
--
-- Tester dans Studio : workspace:SetAttribute("OfflineTest", "<joueur> <secondes>") (barre de commande
-- serveur ; joueur = nom ou UserId) simule une absence de ce nombre de secondes, avec le revenu actuel :
-- même calcul, même plafond, même attente du Claim (l'écran s'ouvre), même télémétrie qu'un vrai retour.
-- Hors de Studio, l'attribut n'est pas écouté. Un vrai retour : jouer avec des objets exposés, quitter
-- (profil sauvegardé : « Accès Studio aux services d'API »), attendre, relancer Play.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Offline = require(ReplicatedStorage.Shared.Config.Offline)
local Format = require(ReplicatedStorage.Shared.Format)
local Net = require(ReplicatedStorage.Shared.Net.Net)
local ProfileTypes = require(ReplicatedStorage.Shared.Types.Profile)
local DataService = require(script.Parent.DataService)
local DisplayService = require(script.Parent.DisplayService)
local MonetizationService = require(script.Parent.MonetizationService)
local PlotService = require(script.Parent.PlotService)
local TelemetryService = require(script.Parent.TelemetryService)

type Data = ProfileTypes.Data
type OfflineData = ProfileTypes.Offline

-- Ce que ce service garde d'un joueur présent.
type State = {
	pending: number, -- gains hors ligne versés mais pas encore comptés par la télémétrie (part « Offline »)
}

local IS_STUDIO = RunService:IsStudio()

-- a486 (économie « B/T ») : table active de l'économie et conversion d'un montant d'une table à l'autre
-- (Config/Economy, Shared/EconomyProfile), chargées si elles sont là (bancs à liste de modules fixe). Sans elles, une
-- absence est payée comme avant.
local ECONOMY_VERSION: number?, CONVERT_MONEY: ((number, number, number) -> number)? = nil, nil
do
	local ok, economy, profile = pcall(function(): (any, any)
		local shared = ReplicatedStorage.Shared :: any
		local config = shared.Config:FindFirstChild("Economy")
		local module = shared:FindFirstChild("EconomyProfile")
		if config == nil or module == nil then
			return nil, nil
		end
		return require(config) :: any, require(module) :: any
	end)
	-- 09/12 (A9) : la table de profil du serveur (1, 2 ou 3 = table 2 « poids »), celle qu'Offline.IncomeEconomy note.
	if ok and type(economy) == "table" and type(profile) == "table" and type(economy.ProfileKey) == "number" then
		ECONOMY_VERSION, CONVERT_MONEY = economy.ProfileKey, profile.ConvertMoney
	end
end

local OfflineService = {}

local states: { [Player]: State } = {}
local reported: { [string]: boolean } = {}
local snapshotClock = 0

------------------------------------------------------------------------------
-- Outils
------------------------------------------------------------------------------

local function isFinite(value: any): boolean
	return type(value) == "number" and value == value and value > -math.huge and value < math.huge
end

local function warnOnce(key: string, message: string)
	if not reported[key] then
		reported[key] = true
		warn(`[OfflineService] {message}`)
	end
end

-- « 2 h 05 min », « 12 min 30 s », « 40 s ».
local function duration(seconds: number): string
	local total = math.floor(seconds)
	local hours, minutes, rest = total // 3600, (total % 3600) // 60, total % 60
	if hours > 0 then
		return string.format("%d h %02d min", hours, minutes)
	elseif minutes > 0 then
		return string.format("%d min %02d s", minutes, rest)
	end
	return `{rest} s`
end

-- Offline du profil (v6). Illisible (profil abîmé après la migration) : remis à zéro, sans gain.
local function offlineOf(data: Data): OfflineData
	local offline = (data :: any).Offline
	if type(offline) ~= "table" then
		local fresh: OfflineData = { LastSeenAt = 0, Income = 0 }
		data.Offline = fresh
		return fresh
	end
	return offline :: OfflineData
end

-- Dollars entiers en attente du Claim (Offline.Pending, facultatif : absent = 0). Illisible : remis à 0,
-- avec un avertissement (on ne peut pas savoir ce qu'il valait).
local function pendingOf(player: Player, offline: OfflineData): number
	local value = (offline :: any).Pending
	if value == nil then
		return 0
	end
	if not isFinite(value) or value < 0 then
		warn(`[OfflineService] {player.Name} : Offline.Pending illisible ({tostring(value)}) : remis à 0`)
		offline.Pending = 0
		return 0
	end
	return math.floor(value)
end

-- Attribut lu par OfflineController : le montant en attente (0 : rien, l'écran reste fermé).
local function publish(player: Player, amount: number)
	if player.Parent == Players and player:GetAttribute(Offline.PendingAttribute) ~= amount then
		player:SetAttribute(Offline.PendingAttribute, amount)
	end
end

------------------------------------------------------------------------------
-- Calcul
------------------------------------------------------------------------------

function OfflineService.ComputeEarnings(lastSeenAt: number, now: number, income: number, maxHours: number?): (number, number)
	if not (isFinite(lastSeenAt) and isFinite(now) and isFinite(income)) then
		return 0, 0
	end
	if lastSeenAt <= 0 or now <= lastSeenAt or income <= 0 then
		return 0, 0
	end
	local hours = if type(maxHours) == "number" and maxHours == maxHours then maxHours else Offline.MaxHours
	local cap = math.max(0, math.min(hours, Offline.MaxCapHours)) * 3600
	local seconds = math.min(now - lastSeenAt, cap)
	local gain = seconds * income * math.max(0, Offline.Rate)
	if not isFinite(gain) or gain <= 0 then
		return 0, 0
	end
	return gain, seconds
end

-- Boosts temporaires du M global (exclus des gains hors ligne) : le boost ×2 argent, et la potion Money
-- (PotionService enveloppe GetTemporaryIncomeMultiplier, vague 28). Erreur ou valeur invalide : 1.
local function temporaryMultiplier(player: Player): number
	local ok, value = pcall(MonetizationService.GetTemporaryIncomeMultiplier, player)
	if ok and isFinite(value) and value > 0 then
		return value
	end
	warnOnce("temporary", `GetTemporaryIncomeMultiplier : erreur ou valeur invalide ({tostring(value)}), aucun boost retiré`)
	return 1
end

function OfflineService.GetIncome(player: Player): number
	local income = DisplayService.GetIncome(player) * DisplayService.GetGlobalMultiplier(player) / temporaryMultiplier(player)
	if isFinite(income) and income > 0 then
		return income
	end
	return 0
end

function OfflineService.GetPending(player: Player): number
	local data = DataService.Get(player)
	if data == nil then
		return 0
	end
	return pendingOf(player, offlineOf(data))
end

------------------------------------------------------------------------------
-- Profil : relevés, retour et Claim
------------------------------------------------------------------------------

-- Heure de présence et, avec une boutique, revenu du moment (voir l'en-tête). `withIncome` = false au
-- départ : DisplayService a pu oublier le compte du joueur juste avant (revenu 0). Sans yield.
local function snapshot(player: Player, data: Data, withIncome: boolean)
	local offline = offlineOf(data)
	offline.LastSeenAt = os.time()
	if withIncome and PlotService.GetPlot(player) ~= nil then
		offline.Income = OfflineService.GetIncome(player)
		-- a486 : revenu noté dans la table du serveur.
		if (offline :: any).IncomeEconomy ~= nil then
			(offline :: any).IncomeEconomy = nil
		end
	end
end

-- Ajoute les dollars entiers de `gain` à Offline.Pending (en attente du Claim). `test` : crochet de Studio.
-- Sans yield.
local function stash(player: Player, data: Data, gain: number, seconds: number, absence: number, income: number, capHours: number, test: boolean)
	local offline = offlineOf(data)
	local whole = math.floor(gain)
	local total = pendingOf(player, offline) + math.max(0, whole)
	if whole >= 1 then
		offline.Pending = total
	end
	publish(player, total)
	local capped = if seconds < absence then `, comptées {duration(seconds)} (plafond {string.format("%g", capHours)} h)` else ""
	local label = if test then "test : absence simulée" else "absent"
	print(
		`[OfflineService] {player.Name} {label} {duration(absence)}{capped}, revenu {Format.money(income)}/s × {string.format("%g", Offline.Rate)} : {Format.money(gain)}, {Format.money(total)} en attente du Claim`
	)
end

function OfflineService.Claim(player: Player): number
	local data = DataService.Get(player)
	local state = states[player]
	if data == nil or state == nil then
		return 0
	end
	local offline = offlineOf(data)
	local amount = pendingOf(player, offline)
	if amount < 1 then
		publish(player, 0) -- double clic, remote rejoué : déjà versé
		return 0
	end
	-- Avant le versement : la télémétrie (OnCashOut, dans le même appel) y prend la part hors ligne.
	state.pending += amount
	if not DisplayService.AddOfflineEarnings(player, amount) then
		state.pending -= amount
		warn(`[OfflineService] {player.Name} : Claim de {Format.money(amount)} pas versé (profil absent), gardé en attente`)
		return 0
	end
	-- Versé : remis à 0 dans la même exécution (AddOfflineEarnings ne yield pas).
	offline.Pending = 0
	publish(player, 0)
	print(`[OfflineService] {player.Name} réclame ses gains hors ligne : {Format.money(amount)} versés dans son argent`)
	return amount
end

-- Cantin 17/12 (Features.OfflineX2 ; voir l'en-tête) : raison de ne pas livrer le reçu ×2 maintenant, ou nil.
function OfflineService.PaidProblem(player: Player): string?
	local data = DataService.Get(player)
	if data == nil or states[player] == nil then
		return "profil pas chargé"
	end
	if pendingOf(player, offlineOf(data)) < 1 then
		return "aucun gain hors ligne en attente"
	end
	return nil
end

-- Cantin 17/12 : le don du reçu ×2 (MonetizationService, une fois par PurchaseId). Même suite que Claim, montant
-- × Offline.PaidMultiplier ; une erreur laisse Pending intact (don à refaire). Sans yield.
function OfflineService.ClaimPaid(player: Player): number
	local data = DataService.Get(player)
	local state = states[player]
	if data == nil or state == nil then
		error("profil pas chargé")
	end
	local offline = offlineOf(data)
	local amount = pendingOf(player, offline)
	if amount < 1 then
		error("aucun gain hors ligne en attente")
	end
	local paid = math.floor(amount * math.max(1, Offline.PaidMultiplier))
	state.pending += paid
	if not DisplayService.AddOfflineEarnings(player, paid) then
		state.pending -= paid
		error(`DisplayService.AddOfflineEarnings({paid}) refusé`)
	end
	offline.Pending = 0
	publish(player, 0)
	print(`[OfflineService] {player.Name} : ×{string.format("%g", Offline.PaidMultiplier)} acheté : {Format.money(amount)} en attente, {Format.money(paid)} versés dans son argent`)
	return paid
end

local function onClaimOffline(player: Player)
	OfflineService.Claim(player)
end

local function onProfileLoaded(player: Player)
	local data = DataService.Get(player)
	if data == nil or states[player] ~= nil then
		return
	end
	local state: State = { pending = 0 }
	states[player] = state
	local offline = offlineOf(data)
	local lastSeenAt, income = offline.LastSeenAt, offline.Income
	local now = os.time()
	-- a481 : plafond du joueur, d'après les nœuds OfflineTime de son arbre sauvegardés dans son profil (serveur seul).
	local capHours = Offline.CapHours(data.SkillTree)
	-- Tout de suite : un 2e chargement (ou un plantage juste après) ne redonne rien.
	offline.LastSeenAt = now
	if isFinite(lastSeenAt) and lastSeenAt > now then
		warn(`[OfflineService] {player.Name} : heure de départ dans le futur ({lastSeenAt - now} s d'avance) : aucun gain hors ligne`)
		publish(player, pendingOf(player, offline))
		return
	end
	local gain, seconds = OfflineService.ComputeEarnings(lastSeenAt, now, income, capHours)
	-- a486 : absence notée dans l'autre table de l'économie (profil converti au chargement, Offline.IncomeEconomy) :
	-- gain calculé avec l'ancien $/s, puis converti par la courbe des armes (Shared/EconomyProfile). Le marqueur reste
	-- jusqu'au prochain relevé du revenu (snapshot) : une absence qui suit sans relevé est convertie de même.
	local noted = (offline :: any).IncomeEconomy
	if gain > 0 and type(noted) == "number" and ECONOMY_VERSION ~= nil and CONVERT_MONEY ~= nil and noted ~= ECONOMY_VERSION then
		local converted = (CONVERT_MONEY :: any)(gain, noted, ECONOMY_VERSION)
		if isFinite(converted) and converted > 0 then
			print(`[OfflineService] {player.Name} : absence notée dans la table {noted} de l'économie : {Format.money(gain)} → {Format.money(converted)}`)
			gain = converted
		end
	end
	if gain > 0 then
		stash(player, data, gain, seconds, now - lastSeenAt, income, capHours, false)
	else
		-- Montant d'une session d'avant, pas réclamé : montré de nouveau.
		publish(player, pendingOf(player, offline))
	end
end

local function onProfileReleasing(player: Player)
	local data = DataService.Get(player)
	if data and states[player] then
		snapshot(player, data, false)
	end
end

local function onHeartbeat(dt: number)
	snapshotClock += dt
	if snapshotClock < Offline.SnapshotInterval then
		return
	end
	snapshotClock = 0
	for player in states do
		local data = DataService.Get(player)
		if data then
			local ok, err = pcall(snapshot :: any, player, data, true) --:: any : sans lui, l'ancien solveur croit que pcall ne renvoie qu'une valeur
			if not ok then
				warnOnce(`snapshot:{player.UserId}`, `relevé de {player.Name} impossible : {err}`)
			end
		end
	end
end

-- Part hors ligne d'un encaissement de `amount` $ (télémétrie), comptée en premier.
local function claimShare(player: Player, amount: number): number
	local state = states[player]
	if state == nil or not isFinite(amount) or amount <= 0 then
		return 0
	end
	local share = math.min(amount, math.floor(state.pending))
	if share <= 0 then
		return 0
	end
	state.pending -= share
	return share
end

------------------------------------------------------------------------------
-- Crochet de test (Studio seulement)
------------------------------------------------------------------------------

local function findPlayer(who: string): Player?
	local userId = tonumber(who)
	for _, player in Players:GetPlayers() do
		if player.Name == who or (userId ~= nil and player.UserId == userId) then
			return player
		end
	end
	return nil
end

local function onTestAttribute()
	local value = Workspace:GetAttribute(Offline.TestAttribute)
	if value == nil then
		return
	end
	Workspace:SetAttribute(Offline.TestAttribute, nil)
	local who, secondsText = string.match(tostring(value), "^%s*(%S+)%s+(%S+)%s*$")
	local player = if who then findPlayer(who) else nil
	local absence = if secondsText then tonumber(secondsText) else nil
	if player == nil or absence == nil or not isFinite(absence) or absence <= 0 then
		warn(`[OfflineService] test : « {tostring(value)} » : attendu « <joueur> <secondes> » avec un joueur présent et des secondes > 0`)
		return
	end
	local data = DataService.Get(player)
	if data == nil or states[player] == nil then
		warn(`[OfflineService] test : profil de {player.Name} pas chargé`)
		return
	end
	local now = os.time()
	local income = OfflineService.GetIncome(player)
	local capHours = Offline.CapHours(data.SkillTree) -- a481 : même plafond qu'un vrai retour
	local gain, seconds = OfflineService.ComputeEarnings(now - absence, now, income, capHours)
	if gain <= 0 then
		print(`[OfflineService] test : {player.Name}, revenu {Format.money(income)}/s : aucun gain hors ligne`)
		return
	end
	stash(player, data, gain, seconds, absence, income, capHours, true)
end

------------------------------------------------------------------------------
-- Démarrage
------------------------------------------------------------------------------

function OfflineService.Init()
	-- Accroche de la télémétrie : la part hors ligne d'un encaissement, celle d'avant gardée.
	local baseShare = TelemetryService.ClaimOfflineShare
	TelemetryService.ClaimOfflineShare = function(player: Player, amount: number): number
		local base = baseShare(player, amount)
		return base + claimShare(player, amount - base)
	end

	DataService.OnProfileLoaded(onProfileLoaded)
	DataService.OnProfileReleasing(onProfileReleasing)
	Players.PlayerRemoving:Connect(function(player: Player)
		-- Après DataService (relevé du départ) et l'encaissement du départ (télémétrie) : au tour suivant.
		task.defer(function()
			states[player] = nil
		end)
	end)
	Net.Server.ClaimOffline:Connect(onClaimOffline)
	RunService.Heartbeat:Connect(onHeartbeat)
	if IS_STUDIO then
		Workspace:GetAttributeChangedSignal(Offline.TestAttribute):Connect(onTestAttribute)
	end
	print(`[OfflineService] gains hors ligne : {string.format("%g", Offline.Rate * 100)} % des revenus, {Offline.MaxHours} h au plus (jusqu'à {Offline.MaxCapHours} h avec les nœuds OfflineTime de l'arbre : {if Offline.SkillsEnabled then "allumés" else "coupés"}), versés au Claim (écran UI_Offline)`)
end

return OfflineService
