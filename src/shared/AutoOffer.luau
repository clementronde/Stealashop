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

local AutoOffer = {}

AutoOffer.Gap = 180 -- Cantin 15/12 : « au moins 3 min entre deux »
AutoOffer.StarterDelay = 180 -- Clément 26/11 : « 3 minutes après la fin du tuto »
-- Plus petit = d'abord (Cantin 15/12 : le Starter Pack passe avant le Free Gift). Clé absente : après toutes les autres.
AutoOffer.Priority = {
	StarterPack = 1,
	FreeGift = 2,
} :: { [string]: number }

local wanted: { [string]: boolean } = {}
local lastAt: number? = nil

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
end

return AutoOffer
