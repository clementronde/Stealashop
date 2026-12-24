--!strict
-- AutoOffer (L-467 parties 6 et 8 ; Cantin 15/12 tard, Features.AutoOfferQueue / AutoOfferQueueDev) : une seule offre
-- ouverte seule à la fois, côté client. Les contrôleurs qui ouvrent une fenêtre d'eux-mêmes (StarterPackOfferController :
-- Starter Pack ; RewardsController : Free Gift) demandent leur tour ici :
--   - au moins Gap s entre deux ouvertures automatiques (jamais deux à la suite) ;
--   - une offre due qui attend (Want) passe avant toute offre de priorité plus faible (Priority : le Starter Pack, qui
--     expire, avant le Free Gift) ;
--   - le reste de la garde (tuto, poursuite, ouverture de colis, autre fenêtre) reste chez l'appelant (HudMask,
--     FreeGiftAutoOpen.OtherWindow, attribut TutorialStep).
-- StarterDelay : délai du Starter Pack après la fin du tuto ou l'arrivée, lu par le serveur (MonetizationService).
-- État de la séance en mémoire du module (partagé par les contrôleurs du client, qui le requièrent tous). Sans service
-- Roblox : l'heure vient de l'appelant (os.clock()), pour les bancs (l467offres).
--
-- API :
--   AutoOffer.Want(key, on)              l'offre `key` est due et attend son tour (on = true) ; plus due (false)
--   AutoOffer.CanOpen(key, now) -> boolean   Gap écoulé depuis la dernière ouverture, et aucune offre plus prioritaire due
--   AutoOffer.Opened(key, now)           `key` vient de s'ouvrir seule (départ du Gap, retirée des offres dues)
--   AutoOffer.Reset()                    bancs : état remis à zéro
--
-- File commune (Cantin 22/12, L-977 et L-979 point 3 ; Features.OneOfferAtATime, lue par Controllers/UI/OfferGate) : après le
-- tuto, une seule sollicitation du jeu à la fois, dans l'ordre fixe Order : au moins Between s entre la fin de l'une et le
-- début de la suivante, et toujours Gap s entre deux offres de Major (les 3 min de Cantin du 15/12 restent). Yields : une carte
-- posée à côté du jeu (la pub du tapis) cède sa place à toute autre plus haut placée. Une fenêtre ouverte par le joueur ne
-- passe jamais par ici. Une offre due bloque les suivantes seulement si elle pourrait s'ouvrir (Gap écoulé pour elle).
--   AutoOffer.Turn(key, now) -> boolean  est-ce le tour de `key` ? (vrai aussi si c'est elle qui est à l'écran)
--   AutoOffer.Show(key, now)             `key` vient de s'afficher
--   AutoOffer.Hide(key, now)             `key` n'est plus à l'écran (sans effet si une autre a pris sa place)
--   AutoOffer.Current() -> string?       la sollicitation à l'écran
--   AutoOffer.StarterDueAt(cashAt, freeAt, returning) -> number?   heure (même horloge) du Starter Pack ; nil : pas encore

local AutoOffer = {}

AutoOffer.Gap = 180 -- Cantin 15/12 : « au moins 3 min entre deux »
AutoOffer.StarterDelay = 180 -- Clément 26/11 : « 3 minutes après la fin du tuto »
-- Plus petit = d'abord (Cantin 15/12 : le Starter Pack passe avant le Free Gift). Clé absente : après toutes les autres.
AutoOffer.Priority = {
	StarterPack = 1,
	FreeGift = 2,
} :: { [string]: number }

-- File commune (22/12). Between : V0 du lot, 20 s. L'ordre : l'accord pour les notifications (au moment du cadeau) ; l'offre
-- de Speed (juste après la capture) ; l'achat qui débloque le joueur (24/12, MomentOfferController : bandeau, puis carte
-- +4 Displays) ; le Starter Pack, qui expire ; le Free Gift ; le conseil après une capture ; le bandeau « Unlock » ; la carte de
-- la pub du tapis.
AutoOffer.Between = 20
AutoOffer.Order = {
	Notifications = 1,
	SpeedOffer = 2,
	MomentOffer = 3,
	ExtraStands = 4,
	StarterPack = 5,
	FreeGift = 6,
	HelpInvite = 7,
	UnlockBanner = 8,
	TreadmillAd = 9,
} :: { [string]: number }
AutoOffer.Major = { SpeedOffer = true, ExtraStands = true, StarterPack = true, FreeGift = true } :: { [string]: boolean }
AutoOffer.Yields = { TreadmillAd = true } :: { [string]: boolean }
-- Une sollicitation liée à un moment (capture, joueur bloqué) attend son tour ce temps au plus, puis elle est abandonnée. V0.
AutoOffer.ContextWait = 20
-- Starter Pack (Features.StarterPackAfterCash ; Cantin 22/12 : « 30 à 60 s après le premier encaissement »). V0 : 45 s.
AutoOffer.StarterAfterCash = 45

-- Durée maximale (s) d'une sollicitation dans la file : au-delà, sa place est rendue même si personne ne l'a refermée (écran
-- détruit, erreur). Une fenêtre encore ouverte continue de faire attendre les autres (OfferGate.Busy). Pas les Yields. V0.
AutoOffer.MaxHold = 90

local wanted: { [string]: boolean } = {}
local lastAt: number? = nil
local current: string? = nil -- file commune : à l'écran
local currentAt = 0 -- son début
local lastMove: number? = nil -- début ou fin de la dernière
local lastMajor: number? = nil -- début de la dernière offre de Major

local function rank(key: string): number
	return AutoOffer.Priority[key] or math.huge
end

function AutoOffer.Want(key: string, on: boolean)
	if on then
		wanted[key] = true
	else
		wanted[key] = nil
	end
end

function AutoOffer.CanOpen(key: string, now: number): boolean
	local last = lastAt
	if last ~= nil and now - last < AutoOffer.Gap then
		return false
	end
	local mine = rank(key)
	for other in wanted do
		if other ~= key and rank(other) < mine then
			return false
		end
	end
	return true
end

function AutoOffer.Opened(key: string, now: number)
	lastAt = now
	wanted[key] = nil
end

function AutoOffer.Reset()
	table.clear(wanted)
	lastAt = nil
	current = nil
	lastMove = nil
	lastMajor = nil
end

local function orderOf(key: string): number
	return AutoOffer.Order[key] or math.huge
end

local function majorFree(key: string, now: number): boolean
	local last = lastMajor
	return AutoOffer.Major[key] ~= true or last == nil or now - last >= AutoOffer.Gap
end

function AutoOffer.Turn(key: string, now: number): boolean
	if current ~= nil and AutoOffer.Yields[current :: string] ~= true and now - currentAt >= AutoOffer.MaxHold then
		current = nil
		lastMove = now -- l'offre suivante attend Between, comme après une fermeture
	end
	local shown = current
	if shown == key then
		return true
	end
	local mine = orderOf(key)
	if shown ~= nil and not (AutoOffer.Yields[shown] == true and mine < orderOf(shown)) then
		return false
	end
	local moved = lastMove
	if (moved ~= nil and now - moved < AutoOffer.Between) or not majorFree(key, now) then
		return false
	end
	for other in wanted do
		if other ~= key and orderOf(other) < mine and majorFree(other, now) then
			return false
		end
	end
	return true
end

function AutoOffer.Show(key: string, now: number)
	current = key
	currentAt = now
	lastMove = now
	if AutoOffer.Major[key] == true then
		lastMajor = now
	end
	wanted[key] = nil
end

function AutoOffer.Hide(key: string, now: number)
	if current == key then
		current = nil
		lastMove = now
	end
end

function AutoOffer.Current(): string?
	return current
end

-- cashAt : premier encaissement de la séance ; freeAt : fin du tuto, ou arrivée d'un joueur qui l'a déjà fini (returning : il a
-- encaissé avant). Jamais avant freeAt ; sans encaissement (tuto passé), StarterDelay s après, comme avant.
function AutoOffer.StarterDueAt(cashAt: number?, freeAt: number?, returning: boolean): number?
	if freeAt == nil then
		return nil
	end
	local late = freeAt + AutoOffer.StarterDelay
	local cash = if returning then freeAt else cashAt
	return if cash ~= nil then math.min(late, math.max(freeAt, cash + AutoOffer.StarterAfterCash)) else late
end

return AutoOffer
