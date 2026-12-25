--!strict
-- Codes cadeaux et compte à rebours de la prochaine MAJ (MAJ 0, docs/claude/notes/feuille-de-route-maj.md ;
-- agent a162, vague 50). Lu par CodeService (serveur : codes) et CodeController (client : compte à rebours,
-- messages). Tout est V0 proposé, absent du doc. a511 (L-481, Cantin, 27/11) : le 1er code (LAUNCH, boost ×2 argent
-- 15 min) est retiré ; un code annoncé hors du jeu ne donne rien de ce qui se vend en Robux (Boost, Cash) et a des dates
-- publiques (StartsAt, EndsAt).
--
-- a274 (audit a272, M2) : la liste des codes n'est plus ici (ReplicatedStorage, lisible par tout client) mais côté
-- serveur, dans ServerScriptService/Server/Services/Code/GiftCodes (src/server/Services/Code/GiftCodes.luau).
-- Restent ici les types, MaxLength, les messages et le compte à rebours.
--
-- Un code : Code (insensible à la casse et aux espaces autour), Reward, StartsAt facultatif (os.time() UTC avant
-- lequel le code répond « Invalid »), EndsAt facultatif (os.time() UTC après lequel le code est expiré ; absent =
-- sans fin). Chaque code ne se prend qu'une fois par profil (Data.Codes). Récompenses :
--   Boost   ×2 argent pendant Minutes minutes (MonetizationService.AddCashBoost, comme le J5 du calendrier) ;
--   Cash    Amount $ (DataService.AddCash) ;
--   Potion  Count potion(s) PotionId dans l'inventaire des potions (PotionService.AddStock, plafond MaxStock) ;
--   Item    l'objet d'un colis Tier (UnboxService.GiveItem, comme les colis du calendrier), zone = la plus
--           haute des objets du joueur, au moins MinZone ; MinRarity facultatif. a440 (Features.ZoneBoxEverywhere) :
--           le colis de zone de la règle Config/Rewards.TierZoneBox[Tier] depuis cette zone (UnboxService.GiveZoneBoxItem),
--           MinRarity ne compte plus.

local DeepFreeze = require(script.Parent.DeepFreeze)
local LiveEvents = require(script.Parent.LiveEvents)
local NextZone = require(script.Parent.NextZone)

export type CodeRewardKind = "Boost" | "Cash" | "Potion" | "Item"
export type CodeReward = {
	Kind: CodeRewardKind,
	Minutes: number?, -- Boost
	Amount: number?, -- Cash
	PotionId: string?, -- Potion (Id de Config/Potions)
	Count: number?, -- Potion (1 par défaut)
	Tier: string?, -- Item : Standard, Premium, Luxe
	MinZone: number?, -- Item
	MinRarity: string?, -- Item
}
export type GiftCode = {
	Code: string,
	Reward: CodeReward,
	StartsAt: number?, -- os.time() UTC de début (facultatif, a274) : avant, « Invalid »
	EndsAt: number?, -- os.time() UTC de fin (facultatif)
}

local Codes = {
	-- V0 : longueur maximale d'un code saisi (au-delà : refusé par Net et par CodeService).
	MaxLength = 20,

	-- La MAJ de la semaine : chaque samedi à 16 h à Paris (Cantin, 15/11 ; L-216 point 6), à l'heure du rendez-vous
	-- de Config/LiveEvents (Weekly) : vague 72 (a245), une seule heure à régler, là-bas, heure d'été comprise. Le
	-- compte à rebours vise la prochaine (Codes.NextUpdateAt) et repart pour la semaine suivante dès l'heure passée.
	-- V0 : texte du compte à rebours (%s = Codes.FormatCountdown).
	CountdownFormat = "NEXT UPDATE IN %s",

	-- Réponses au joueur (remote CodeResult et Notify), en anglais. V0.
	Messages = {
		Redeemed = "Code redeemed!",
		Invalid = "Invalid code.",
		AlreadyUsed = "Code already used.",
		Expired = "Expired",
		Unavailable = "This code can't be redeemed right now. Try again later.",
	},
}

export type Codes = typeof(Codes)

-- Forme comparée : sans espaces autour, en majuscules.
function Codes.Normalize(text: string): string
	return string.upper((string.gsub(text, "^%s*(.-)%s*$", "%1")))
end


-- Prochaine MAJ après `now` (secondes Unix UTC), strictement : le prochain rendez-vous de LiveEvents.Weekly, jamais avant
-- Config/NextZone.NotBefore tant que cette date n'est pas passée ; `now` sans rendez-vous (compte à rebours caché). Lu par la
-- fenêtre Rewards et par le mur de la prochaine zone : une seule date (Cantin, 25/12).
function Codes.NextUpdateAt(now: number): number
	local at = LiveEvents.NextWeeklyStart(now) or now
	return if NextZone.NotBefore > now then math.max(at, NextZone.NotBefore) else at
end

-- « 2d 04h », « 3h 12m » sous un jour, « 45m » sous une heure (minute entamée comptée) ; nil si fini.
function Codes.FormatCountdown(seconds: number): string?
	if seconds ~= seconds or seconds <= 0 then
		return nil
	end
	local minutes = math.ceil(seconds / 60)
	local days, hours = minutes // 1440, (minutes % 1440) // 60
	if days > 0 then
		return string.format("%dd %02dh", days, hours)
	elseif hours > 0 then
		return string.format("%dh %02dm", hours, minutes % 60)
	end
	return string.format("%dm", minutes)
end

return DeepFreeze(Codes)
