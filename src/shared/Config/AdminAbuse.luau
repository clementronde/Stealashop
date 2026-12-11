--!strict
-- Admin abuse (Clément, validé par Cantin, 11/12, jeu public) : un boost choisi par un admin dans l'onglet ADMIN ABUSE
-- du panneau admin, lancé sur TOUS les serveurs du jeu à la fois (décision de Cantin), pour une durée choisie.
-- Lu par AdminAbuseService (serveur : validation, MessagingService, MemoryStore), AdminService (commande AdminAbuse),
-- AdminController (onglet) et EventBannerController / AdminAbuseBannerController (bannière). Derrière
-- Features.AdminAbuse (partout) / AdminAbuseDev (jeu DEV, TEST, LAB). Toutes les valeurs sont V0 proposées (Cantin,
-- 11/12), absentes du doc.
--
-- Un boost = un effet de Config/LiveEvents (mêmes accroches, voir son en-tête) : Id (envoyé par le panneau), Effect
-- (effet de LiveEvents), Invert (le facteur appliqué est 1 / N : « ×N plus souvent », « ×N plus fragile »), Max (N
-- au plus), Label (bouton du panneau), Short (« ×3 LUCK ») et Line (bannière, une ligne) ; %s = « ×3 ».
-- V0 : un seul boost à la fois sur tout le jeu (comme les événements live) ; il se multiplie à l'événement live en
-- cours (pas de remplacement) : ×2 CASH pendant le ×2 du samedi = ×4.

local DeepFreeze = require(script.Parent.DeepFreeze)

export type Boost = {
	Id: string,
	Effect: string,
	Invert: boolean,
	Max: number,
	Label: string,
	Short: string,
	Line: string,
}

local Boosts: { Boost } = {
	-- Chance tirée à l'ouverture d'un colis de rayon (ShelfLuck ; comptée même quand ShelfOpen.Reveal.EventLuck est
	-- coupé, par l'attribut LuckAttribute plus bas).
	{ Id = "Luck", Effect = "ShelfLuck", Invert = false, Max = 10, Label = "Luck", Short = "%s LUCK", Line = "%s luck on every box!" },
	-- Revenus des présentoirs (Income), hors gains hors ligne.
	{ Id = "Cash", Effect = "Income", Invert = false, Max = 5, Label = "Cash", Short = "%s CASH", Line = "%s cash for everyone!" },
	-- Gains de vitesse du tapis (TrainingGain ; L-644 : « il n'y a plus de training, c'est seulement speed »). Pas la
	-- vitesse de marche.
	{ Id = "Speed", Effect = "TrainingGain", Invert = false, Max = 5, Label = "Speed", Short = "%s SPEED", Line = "%s speed from treadmills!" },
	-- PV des vitrines PNJ divisés par N (WindowHealth = 1 / N).
	{ Id = "Glass", Effect = "WindowHealth", Invert = true, Max = 4, Label = "Weak glass", Short = "%s WEAK GLASS", Line = "Store windows %s weaker!" },
	-- Camions N fois plus fréquents (TruckDelay = 1 / N).
	{ Id = "Trucks", Effect = "TruckDelay", Invert = true, Max = 4, Label = "Trucks", Short = "%s TRUCKS", Line = "Trucks %s more often!" },
	-- Potions N fois plus fréquentes (PotionDelay = 1 / N).
	{ Id = "Potions", Effect = "PotionDelay", Invert = true, Max = 5, Label = "Potions", Short = "%s POTIONS", Line = "Potions %s more often!" },
}

local ById: { [string]: Boost } = {}
for _, boost in Boosts do
	assert(ById[boost.Id] == nil, `Config.AdminAbuse : boost en double {boost.Id}`)
	assert(boost.Max > 1 and boost.Max < math.huge, `Config.AdminAbuse : Max de {boost.Id} invalide`)
	ById[boost.Id] = boost
end

-- « ×3 », « ×2.5 ».
local function factorText(factor: number): string
	return if factor == math.floor(factor) then string.format("×%d", factor) else string.format("×%.1f", factor)
end

-- Facteurs appliqués aux effets de LiveEvents pour ce boost à N.
local function effectsOf(boost: Boost, factor: number): { [string]: number }
	return { [boost.Effect] = if boost.Invert then 1 / factor else factor }
end

local AdminAbuse = {
	Boosts = Boosts,
	ById = ById,
	-- Multiplicateurs proposés en un clic (le panneau garde aussi une valeur libre, de MinFactor au Max du boost).
	Presets = { 2, 3, 5 } :: { number },
	-- N au moins (au-dessous : sans effet), arrondi au dixième.
	MinFactor = 1.1,
	-- Durée en minutes (entier), et celle du panneau par défaut.
	MinMinutes = 1,
	MaxMinutes = 120,
	DefaultMinutes = 15,
	-- Text de la commande AdminAbuse qui arrête le boost sur tous les serveurs (jamais un Id de boost).
	StopId = "StopAll",
	-- MessagingService : sujet des messages (Start, Stop) ; version du format.
	Topic = "AdminAbuse_v1",
	Version = 1,
	-- MemoryStore (SortedMap StoreName, clé StoreKey) : le dernier message (Start ou Stop), pour un serveur qui démarre
	-- pendant le boost et pour rattraper un message perdu ; relu toutes les PollSeconds s. Expiration de la clé : fin du
	-- boost + StoreMargin s (un Stop : MaxMinutes min + StoreMargin s).
	StoreName = "AdminAbuse_v1",
	StoreKey = "Active",
	StoreMargin = 120,
	PollSeconds = 30,
	-- Écart d'horloge toléré entre deux serveurs (s) : un message daté de plus tard que maintenant + ClockSkew est refusé.
	ClockSkew = 60,
	-- Longueur maximale d'un nom ou d'un nonce reçu.
	MaxTextLength = 40,
	-- Attributs du Workspace posés par AdminAbuseService seul (le client les lit, il n'en décide rien) : Id du boost,
	-- N, fin (heure du serveur, Workspace:GetServerTimeNow), et la chance du boost Luck seule (LuckAttribute, lue par
	-- StoreHeistService.startReveal quand le bonus des événements y est coupé).
	BoostAttribute = "AdminAbuseBoost",
	FactorAttribute = "AdminAbuseFactor",
	EndsAtAttribute = "AdminAbuseEndsAt",
	LuckAttribute = "AdminAbuseShelfLuck",
	-- Attribut posé sur chaque admin de UserIds quand l'interrupteur est allumé : l'onglet ADMIN ABUSE n'est montré qu'alors.
	OnAttribute = "AdminAbuseOn",
	-- Écran facultatif de Clément (Contract/UI) : Title, Boost, Timer, Effect. Absent : UI_EventBanner (Title, Timer,
	-- Effect), où le boost passe devant l'événement live.
	BannerScreen = "UI_AdminAbuseBanner",
	BannerTitle = "ADMIN ABUSE",
	-- Textes du jeu (anglais), réponses au panneau admin.
	Messages = {
		Off = "Admin abuse is off (Features.AdminAbuse).",
		NotListed = "Admin abuse: listed admins only.",
		UnknownBoost = "Unknown boost.",
		BadFactor = "Multiplier must be %s to %s.",
		BadMinutes = "Duration must be %d to %d minutes.",
		Running = "%s is running: STOP ALL first.",
		Started = "ADMIN ABUSE %s for %s on all servers",
		StartedLocal = "ADMIN ABUSE %s for %s on THIS server only (%s)",
		Stopped = "Admin abuse stopped on all servers",
		StoppedLocal = "Admin abuse stopped on THIS server only (%s)",
	},
	FactorText = factorText,
	EffectsOf = effectsOf,
}

export type AdminAbuse = typeof(AdminAbuse)

return DeepFreeze(AdminAbuse)
