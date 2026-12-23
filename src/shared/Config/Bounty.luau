--!strict
-- Prime sur le voleur en série (idée 3 du 22/12, éteinte : Features.ThiefBounty / ThiefBountyDev ; BountyService, serveur
-- seulement). Toutes les valeurs sont des V0 proposées (23/12), à régler avec Cantin. Textes en anglais ; jamais « WANTED »
-- (écran UI_Wanted, liste des intrus).

local DeepFreeze = require(script.Parent.DeepFreeze)

local Bounty = {
	-- Vols réels d'affilée pour qu'une prime s'ouvre. Vol réel : compté par StealStreakService, moins chaque vol répété chez une
	-- même victime dans la même série (deux complices qui se volent à tour de rôle ne la font pas monter).
	MinThefts = 5,

	-- Montant, en secondes du revenu du CHASSEUR (Prize/Grant : bonus permanents compris, temporaires exclus, et au moins
	-- Rewards.MinCashPerMinute par minute) : BaseSeconds à MinThefts vols, StepSeconds de plus par vol, MaxSeconds au plus.
	BaseSeconds = 120,
	StepSeconds = 30,
	MaxSeconds = 300, -- atteint au 11e vol d'affilée

	-- À CHOISIR PAR CANTIN (montage entre comptes) : primes par jour UTC et par joueur, touchées ou subies ; une seule par couple de
	-- joueurs, dans un sens ou dans l'autre. Gain maximal d'un joueur par jour = MaxPairsPerDay × MaxSeconds de son revenu :
	-- 10 = 50 min ; 3 = 15 min (conseil de la relecture). Borne aussi la mémoire du jour du profil (champ BountyDay).
	MaxPairsPerDay = 10,

	-- Coups qui comptent (BatService.OnHit) : le voleur porte un objet. Un intrus frappé dans une boutique est en zone safe.
	HitUsages = { Box = true, Thief = true, Defend = true } :: { [string]: boolean },

	AnnounceEvery = 5, -- vols de plus avant de réannoncer la même prime à tous

	-- Annonce (Shared/Announce, écran UI_Announce) : {thief}, {count} ; petite ligne selon le joueur, {cash} = sa prime à lui.
	AnnounceText = "BOUNTY on {thief}: {count} steals in a row!",
	HunterDetail = "Hit them outside the safe zone while they carry an item: {cash}!",
	UsedDetail = "No bounty left for you on this thief today.",
	ThiefDetail = "That's you! Every steal raises it. Don't get hit!",
	-- Messages (Notify).
	RaisedMessage = "The bounty on you went up! Don't get hit!",
	PaidMessage = "BOUNTY! You stopped {thief}: +{cash}!",
	LostMessage = "{hunter} collected the bounty on you!",
}

export type Bounty = typeof(Bounty)

return DeepFreeze(Bounty)
