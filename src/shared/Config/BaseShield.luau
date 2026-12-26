--!strict
-- Bouclier de base (L-981, Cantin 22/12 ; Features.BaseShield / BaseShieldDev, achats sous Features.BaseShieldShop /
-- BaseShieldShopDev). Lu par BaseShieldService (règles, profil), PvPService (prises refusées), Config/Monetization (offres),
-- PvPController (panneau de la boutique), Shared/RefusedHit (coup refusé sans impact) et BaseShieldDomeController (dôme).
--
-- Différent du verrou (Config/SkillTree.Lock, attribut LockedUntil), qui ne change pas. Temps en heures réelles : la fin
-- est une date (heure du serveur, secondes Unix) ; elle passe aussi quand le propriétaire est déconnecté.
-- Durées et prix : Clément (23/12) ; essai et textes : V0. Tout se change ici en une ligne. Textes en anglais, avec « shield »,
-- jamais « lock ». En vente, le bouclier remplace Lock 10 min dans la boutique (Monetization.OfferHidden).

local DeepFreeze = require(script.Parent.DeepFreeze)

export type Offer = {
	Key: string, -- clé du produit (Config/Monetization, Config/ProductIds) ; un produit à Id 0 n'est ni affiché ni vendu
	Seconds: number,
	Price: number, -- Robux
	Tier: number, -- couleur du dôme (TierAttribute)
}

local BaseShield = {
	-- Sur la parcelle : heure serveur de fin (Workspace:GetServerTimeNow()) ; absent = pas de bouclier. C'est ce que lit le dôme.
	UntilAttribute = "BaseShieldUntil",
	-- Sur la parcelle, avec UntilAttribute : 1 (1 h, essai), 2 (24 h) ou 3 (72 h), le plus grand palier reçu depuis que ce
	-- bouclier dure ; retiré avec lui. Pour la couleur du dôme (Clément, 22/12).
	TierAttribute = "BaseShieldTier",
	-- Essai offert une seule fois par joueur, après son premier vol subi (s).
	TrialSeconds = 600,
	Offers = {
		{ Key = "BaseShield1h", Seconds = 3600, Price = 19, Tier = 1 },
		{ Key = "BaseShield24h", Seconds = 86400, Price = 59, Tier = 2 },
		{ Key = "BaseShield72h", Seconds = 259200, Price = 119, Tier = 3 },
	} :: { Offer },
	-- Le premier coup du propriétaire sur la porte d'un autre joueur est retenu et l'avertit ; WarnGap s sans frapper cette
	-- porte : il est averti de nouveau. Pareil pour sa première prise dans une boutique dont il a cassé la porte.
	WarnGap = 30,
	-- Sur le Player, en plus de UntilAttribute : ce dont il est averti (WindowId d'une porte) et jusqu'à quelle heure du serveur.
	-- Shared/RefusedHit y lit que son premier coup sera retenu.
	WarnedAttribute = "BaseShieldWarned",
	WarnedUntilAttribute = "BaseShieldWarnedUntil",
	-- Au plus un message de refus par joueur toutes les NoticeInterval s.
	NoticeInterval = 3,
	-- Dôme de Clément autour de la boutique (BaseShieldDomeController). Radius et Z (centre, repère de la boutique) : sa notice du 26/12.
	Dome = {
		Model = "FX_Shield_%d", -- Assets/FX ; %d : palier
		Base = { Radius = 48.2, Z = -18.5 },
		Grown = { Radius = 57, Z = 0 }, -- fond de la boutique plus loin que ShopGrowth.MinBack
		Floor = { Radius = 59, Z = -18.5 }, -- avec l'étage : son point le plus loin est à 58,0 du centre (Clément, 26/12, L-981)
		Interval = 0.25, -- s entre deux relevés
		-- Tuiles, V0 sauf l'apparition (environ 1 s) : au plus Tiles à la fois (TilesTouch sur téléphone), une seule animation en même
		-- temps, jamais à plus de AnimDistance studs du dôme.
		Tiles = 277,
		TilesTouch = 80,
		AnimDistance = 250,
		AppearTime = 1,
		FallSpread = 1, -- s entre la première tuile qui tombe et la dernière
		FallTime = 0.6,
		FallHeight = 12,
	},
	PanelText = "SHIELDED %s", -- panneau de la boutique ; %s : temps restant (FormatTime)
	Messages = {
		Trial = "You got robbed! Here's a FREE shield: nobody can rob your shop for %s.",
		Added = "Shield on! Nobody can rob your shop for %s.",
		Ended = "Your shield is over: other players can rob your shop again!",
		EndedAway = "Your shield ended while you were away: other players can rob your shop again!",
		Refused = "This shop has a shield! It ends in %s.",
		Warning = "Breaking this door will end YOUR shield! Hit again to do it.",
		StealWarning = "Stealing here will end YOUR shield! Grab again to do it.",
		Dropped = "You broke a player's door: your shield is gone!",
	},
}

local function units(big: number, bigUnit: string, small: number, smallUnit: string): string
	return if small > 0 then `{big}{bigUnit} {small}{smallUnit}` else `{big}{bigUnit}`
end

-- « 2d 23h », « 23h 59m », « 9m 12s », « 10m », « 45s » : arrondi à la seconde du dessus (à un millième près : les heures Unix
-- ne portent pas plus de précision utile).
function BaseShield.FormatTime(seconds: number): string
	local left = math.max(0, math.ceil(seconds - 0.001))
	if left >= 86400 then
		return units(left // 86400, "d", left % 86400 // 3600, "h")
	elseif left >= 3600 then
		return units(left // 3600, "h", left % 3600 // 60, "m")
	elseif left >= 60 then
		return units(left // 60, "m", left % 60, "s")
	end
	return `{left}s`
end

-- Palier d'une durée achetée ; 1 pour une durée hors des offres (essai, commande d'essai).
function BaseShield.TierOf(seconds: number): number
	for _, offer in BaseShield.Offers do
		if offer.Seconds == seconds then
			return offer.Tier
		end
	end
	return 1
end

-- Interrupteur lu à l'usage (Shared/LiveFeatures lit Config/Features : pas de require au chargement d'un Config) ; absent (faux
-- arbre d'un banc) : l'attribut seul, posé seulement interrupteur allumé, fait foi.
local live: any = nil
local function switchedOff(): boolean
	if live == nil then
		local ok, module = pcall(function(): any
			return (require :: any)((script.Parent :: any).Parent.LiveFeatures)
		end)
		live = if ok and type(module) == "table" then module else false
	end
	return live ~= false and live.On("BaseShield") ~= true
end

-- Secondes de bouclier restantes sur la parcelle `plot` (ou sur le Player de son propriétaire) à l'heure serveur `now` ; 0 = aucun, ou interrupteur coupé en route.
function BaseShield.Left(plot: Instance, now: number): number
	local untilAt = plot:GetAttribute(BaseShield.UntilAttribute)
	return if type(untilAt) == "number" and untilAt > now and not switchedOff() then untilAt - now else 0
end

return DeepFreeze(BaseShield)
