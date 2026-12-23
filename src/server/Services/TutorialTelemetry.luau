--!strict
-- TutorialTelemetry (Cantin 14/12, « tu fais tout ce qu'il a dit » ; doc de l'autre IA, docs/claude/notes/2026-12-14_tuto-retour-autre-ia.md,
-- sections 01, 11.4, 12 et 13 « Collecte [6, 7] ») : mesures du tuto par événements DIRECTS (pas imputés), pour lire l'entonnoir
-- (arrivée, premier coup, vitre cassée, objet porté, SAFE, pose, exposition, encaissement, achat) avec ses effectifs, et les
-- délais en tranches. Module appelé par le tuto (TutorialService, contrôleurs) ; il ne lit ni n'écrit rien d'autre dans le jeu.
--
-- Interrupteur : Features.TutorialTelemetry, ou TutorialTelemetryDev dans le jeu DEV (et TEST, LAB ; Config/ProductIds.IsDev),
-- lu à chaque appel (Shared/LiveFeatures : rallumable sans republier). Coupé : rien n'est envoyé, rien n'est suivi.
-- Garanties : Action et Delay ne lèvent JAMAIS d'erreur chez l'appelant (tout est sous pcall), ne yieldent pas, ne gardent
-- aucune donnée personnelle (jamais de nom, d'Id, ni d'Id de vitre : seulement des mots courts) ; un joueur du tuto seulement
-- (attribut TutorialStep > 0, ou fin du tuto il y a 15 min au plus pour les suites : Placed, Bought, SecondSteal…).
--
-- API (l'appelant l'obtient par un require facultatif : pcall(require, module)) :
--   TutorialTelemetry.Action(player, action, variant?)   un jalon ou un geste du tuto.
--   TutorialTelemetry.Delay(player, action, seconds)     un délai mesuré par l'appelant (secondes, >= 0, <= 3600).
-- action : mot court (<= 32 caractères ; lettres, chiffres, « _ » ; le reste est retiré) ; variant : <= 24 caractères, même règle.
-- Actions attendues de l'agent du tuto : ControlTaken (facultatif : début des délais « depuis la prise de contrôle » ; sinon le
-- premier appel du joueur), HitTried, HitAccepted (variant = la vitre : sert au calcul, n'est JAMAIS envoyé), AssistedEntry,
-- OwnBreak, SafeReached, Placed, PlaceRefused (variant : Bar, Bag, Selection, Spot…), Displayed, TreadmillEnter, TreadmillLeave,
-- Collected, ShopOpened, Bought, SecondSteal, Skip, Resume. Toute autre chaîne courte est acceptée.
--
-- Événements (noms : Config/Telemetry.Events ; champs « Label - valeur » comme TelemetryService ; envoi par
-- TelemetryService.LogEvent, donc AnalyticsService:LogCustomEvent) :
--   TutoAction  valeur 1 ; champs Action - <action>, Variant - <variant ou None>, Route - <parcours>.
--   TutoDelay   valeur = secondes (au dixième) ; champs Action - <nom>, Bucket - <tranche>, Route - <parcours>.
-- Route (parcours) : Assisted (une AssistedEntry a eu lieu dans la session : entrée assistée, pas de casse perso), Skipped
-- (après un Skip, sauf si Assisted), Post (le tuto est fini : suites Placed, Bought, SecondSteal…), sinon Own. Skip et Resume sont
-- des actions comme les autres (filtrer Action - Skip / Action - Resume : suivis à part, jamais mélangés aux jalons).
-- Tranches (Bucket) : 0-1s, 1-3s, 3-10s, 10-30s, 30-60s, 60-120s, 120-300s, 300s+ (pas de médiane déduite d'une moyenne : la
-- moyenne de la valeur ne sert qu'à titre indicatif, lire les tranches).
--
-- Calculé ici (l'appelant n'envoie que des faits) :
--   SecondHit    au 2e HitAccepted du joueur (une seule fois par session) : TutoAction Action - SecondHit, Variant - Fast (même
--                vitre, <= 3 s après le 1er coup accepté), Slow (même vitre, plus tard), OtherGlass (autre vitre) ou Unknown
--                (vitre pas donnée) ; TutoDelay Action - SecondHit (l'écart). Le 1er HitAccepted part comme TutoAction normale.
--   SecondSteal  au 1er SecondSteal du joueur (une seule fois) : TutoAction Action - SecondSteal, Variant - In5min (<= 300 s
--                après la prise de contrôle) ou Late ; TutoDelay Action - SecondSteal. Hors aide forcée : Route - Assisted
--                permet de les écarter (le rapatriement de nuit : l'appelant n'envoie pas SecondSteal).
--   <Jalon>FromStart  au 1er HitAccepted, OwnBreak, SafeReached, Placed, Displayed, Collected, Bought de la session : TutoDelay
--                avec le temps depuis la prise de contrôle (budget de 90 s de la section 05).
-- Entonnoir : compter les joueurs uniques par Action (HitTried, HitAccepted, OwnBreak, SafeReached, Placed, Displayed, Collected,
-- Bought, SecondSteal) ; HitTried sans HitAccepted = tentative refusée ; AssistedEntry sans OwnBreak = vitre cassée par autrui.
--
-- Limites (doc Analytics lue le 14/12 : 120 + 20 x joueurs requêtes par minute par serveur, 100 noms d'événement, 3 champs,
-- 8 000 combinaisons) : 2 noms seulement ; au plus 60 envois par joueur et par session, 6 par action (et variante) et par
-- joueur, un envoi par action et par 0,25 s au plus, 50 envois par minute pour tout le serveur (le battement de Quit en prend
-- 12 à 6 joueurs) ; au-delà, l'envoi est jeté sans bruit. Jamais d'envoi par image : l'appelant n'appelle que sur un fait.

type Deps = {
	On: () -> boolean,
	LogEvent: (player: Player, key: string, fields: { string }?, value: number?) -> boolean,
	Attr: (player: Player, name: string) -> any,
	Clock: () -> number,
}

type State = {
	lastTuto: number?, -- Clock() de la dernière vue du tuto en cours
	inTuto: boolean,
	controlAt: number?,
	controlExplicit: boolean,
	assisted: boolean,
	skipped: boolean,
	sent: number,
	keyCount: { [string]: number },
	keyAt: { [string]: number },
	milestones: { [string]: boolean },
	hitCount: number,
	firstHitGlass: string?,
	firstHitAt: number,
	secondStealDone: boolean,
}

local STEP_ATTRIBUTE = "TutorialStep"
local POST_GRACE = 900 -- s : suites du tuto acceptées après sa fin
local ACTION_MAX = 32
local VARIANT_MAX = 24
local DELAY_MAX = 3600
local PLAYER_CAP = 60
local KEY_CAP = 6
local KEY_GAP = 0.25
local SERVER_CAP = 50
local SERVER_WINDOW = 60
local FAST_SECOND_HIT = 3
local AUTONOMY_WINDOW = 300
local EVENT_ACTION = "TutoAction"
local EVENT_DELAY = "TutoDelay"
local MILESTONES: { [string]: boolean } = {
	HitAccepted = true,
	OwnBreak = true,
	SafeReached = true,
	Placed = true,
	Displayed = true,
	Collected = true,
	Bought = true,
}
-- Actions dont la variante sert au calcul seulement (jamais envoyée : Id de vitre, haute cardinalité).
local VARIANT_PRIVATE: { [string]: boolean } = { HitAccepted = true, HitTried = true }

-- Lot dix-minutes (22/12, Features.TutoGiftMeasures) : l'objet offert se reprend et s'expose après le tuto, parfois à la visite
-- suivante : ces deux actions passent sans la fenêtre POST_GRACE (l'appelant les envoie une fois par profil).
local ANYTIME: { [string]: boolean } = { GiftTaken = true, GiftDisplayed = true }

local TutorialTelemetry = {}

local deps: Deps? = nil
local states: { [any]: State } = setmetatable({}, { __mode = "k" }) :: any
local serverSends: { number } = {}

local function defaultDeps(): Deps?
	local ok, result = pcall(function(): Deps
		local Shared = (game :: any):GetService("ReplicatedStorage").Shared
		local Features = (require :: any)(Shared.Config.Features)
		local ProductIds = (require :: any)(Shared.Config.ProductIds)
		local Telemetry = (require :: any)(script.Parent.TelemetryService)
		return {
			On = function(): boolean
				return Features.TutorialTelemetry == true or (Features.TutorialTelemetryDev == true and ProductIds.IsDev == true)
			end,
			LogEvent = function(player: Player, key: string, fields: { string }?, value: number?): boolean
				return Telemetry.LogEvent(player, key, fields, value)
			end,
			Attr = function(player: Player, name: string): any
				return (player :: any):GetAttribute(name)
			end,
			Clock = os.clock,
		}
	end)
	return if ok then result else nil
end

local function getDeps(): Deps?
	if deps == nil then
		deps = defaultDeps()
	end
	return deps
end

-- Mot court sans caractère interdit par Roblox (virgule, guillemet, espace…) : lettres, chiffres, « _ » ; nil s'il n'en reste rien.
local function word(value: any, max: number): string?
	if type(value) ~= "string" then
		return nil
	end
	local text = string.sub((string.gsub(value, "[^%w_]", "")), 1, max)
	return if text == "" then nil else text
end

local function bucketOf(seconds: number): string
	if seconds < 1 then
		return "0-1s"
	elseif seconds < 3 then
		return "1-3s"
	elseif seconds < 10 then
		return "3-10s"
	elseif seconds < 30 then
		return "10-30s"
	elseif seconds < 60 then
		return "30-60s"
	elseif seconds < 120 then
		return "60-120s"
	elseif seconds < 300 then
		return "120-300s"
	end
	return "300s+"
end

local function stateOf(player: any): State
	local state = states[player]
	if state == nil then
		state = {
			lastTuto = nil,
			inTuto = false,
			controlAt = nil,
			controlExplicit = false,
			assisted = false,
			skipped = false,
			sent = 0,
			keyCount = {},
			keyAt = {},
			milestones = {},
			hitCount = 0,
			firstHitGlass = nil,
			firstHitAt = 0,
			secondStealDone = false,
		}
		states[player] = state :: State
	end
	return state :: State
end

-- Joueur du tuto ? (attribut TutorialStep > 0, ou fin récente.) Met à jour inTuto.
local function eligible(d: Deps, player: Player, state: State, t: number): boolean
	local step = d.Attr(player, STEP_ATTRIBUTE)
	if type(step) == "number" and step > 0 then
		state.lastTuto = t
		state.inTuto = true
		return true
	end
	state.inTuto = false
	local last = state.lastTuto
	return last ~= nil and t - last <= POST_GRACE
end

local function routeOf(state: State): string
	if state.assisted then
		return "Assisted"
	elseif state.skipped then
		return "Skipped"
	elseif not state.inTuto then
		return "Post"
	end
	return "Own"
end

-- Limites d'envoi (voir l'en-tête) ; réserve la place si elle passe.
local function allow(state: State, key: string, t: number): boolean
	if state.sent >= PLAYER_CAP then
		return false
	end
	if (state.keyCount[key] or 0) >= KEY_CAP then
		return false
	end
	local last = state.keyAt[key]
	if last ~= nil and t - last < KEY_GAP then
		return false
	end
	local fresh: { number } = {}
	for _, at in serverSends do
		if t - at < SERVER_WINDOW then
			table.insert(fresh, at)
		end
	end
	serverSends = fresh
	if #serverSends >= SERVER_CAP then
		return false
	end
	table.insert(serverSends, t)
	state.sent += 1
	state.keyCount[key] = (state.keyCount[key] or 0) + 1
	state.keyAt[key] = t
	return true
end

local function sendAction(d: Deps, player: Player, state: State, t: number, action: string, variant: string?)
	if not allow(state, `A:{action}:{variant or ""}`, t) then
		return
	end
	d.LogEvent(player, EVENT_ACTION, { `Action - {action}`, `Variant - {variant or "None"}`, `Route - {routeOf(state)}` }, 1)
end

local function sendDelay(d: Deps, player: Player, state: State, t: number, action: string, seconds: number)
	if not allow(state, `D:{action}`, t) then
		return
	end
	local rounded = math.floor(seconds * 10 + 0.5) / 10
	d.LogEvent(player, EVENT_DELAY, { `Action - {action}`, `Bucket - {bucketOf(seconds)}`, `Route - {routeOf(state)}` }, rounded)
end

local function doAction(player: Player, rawAction: any, rawVariant: any)
	local d = getDeps()
	if d == nil or (player :: any) == nil or not d.On() then
		return
	end
	local action = word(rawAction, ACTION_MAX)
	if action == nil then
		return
	end
	local variant = word(rawVariant, VARIANT_MAX)
	local t = d.Clock()
	local state = stateOf(player)
	if not eligible(d, player, state, t) then
		if ANYTIME[action] then
			sendAction(d, player, state, t, action, variant)
		end
		return
	end
	if action == "ControlTaken" then
		if not state.controlExplicit then
			state.controlAt = t
			state.controlExplicit = true
		end
	elseif state.controlAt == nil then
		state.controlAt = t
	end
	local control = state.controlAt or t
	if action == "AssistedEntry" then
		state.assisted = true
	elseif action == "Skip" then
		state.skipped = true
	end

	if action == "SecondSteal" then
		if state.secondStealDone then
			return
		end
		state.secondStealDone = true
		local gap = t - control
		sendAction(d, player, state, t, "SecondSteal", if gap <= AUTONOMY_WINDOW then "In5min" else "Late")
		sendDelay(d, player, state, t, "SecondSteal", gap)
		return
	end

	if action == "HitAccepted" then
		state.hitCount += 1
		if state.hitCount == 1 then
			state.firstHitGlass = variant
			state.firstHitAt = t
		elseif state.hitCount == 2 then
			local gap = t - state.firstHitAt
			local class = "Unknown"
			if variant ~= nil and state.firstHitGlass ~= nil then
				if variant ~= state.firstHitGlass then
					class = "OtherGlass"
				elseif gap <= FAST_SECOND_HIT then
					class = "Fast"
				else
					class = "Slow"
				end
			end
			sendAction(d, player, state, t, "SecondHit", class)
			sendDelay(d, player, state, t, "SecondHit", gap)
		end
	end

	sendAction(d, player, state, t, action, if VARIANT_PRIVATE[action] then nil else variant)
	if MILESTONES[action] and not state.milestones[action] then
		state.milestones[action] = true
		sendDelay(d, player, state, t, `{action}FromStart`, t - control)
	end
end

local function doDelay(player: Player, rawAction: any, seconds: any)
	local d = getDeps()
	if d == nil or (player :: any) == nil or not d.On() then
		return
	end
	local action = word(rawAction, ACTION_MAX)
	if action == nil or type(seconds) ~= "number" or seconds ~= seconds or seconds < 0 or seconds > DELAY_MAX then
		return
	end
	local t = d.Clock()
	local state = stateOf(player)
	if not eligible(d, player, state, t) then
		return
	end
	sendDelay(d, player, state, t, action, seconds)
end

function TutorialTelemetry.Action(player: Player, action: string, variant: string?)
	pcall(doAction, player, action, variant)
end

function TutorialTelemetry.Delay(player: Player, action: string, seconds: number)
	pcall(doDelay, player, action, seconds)
end

-- Bancs seulement : remplace les dépendances (nil : retour aux vraies) et remet le suivi à zéro.
function TutorialTelemetry._SetDeps(newDeps: Deps?)
	deps = newDeps
	states = setmetatable({}, { __mode = "k" }) :: any
	serverSends = {}
end

return TutorialTelemetry
