--!strict
-- Hub façon « Steal a … » (L-165 points 1, 2 et 6, vague 50, a160) : cadeau gratuit, noob « invite un ami »,
-- bonus d'amis, étiquettes BB_ZoneLabel des stands et des zones. Lu par HubService (serveur), HubController
-- (client) et Shared/HubZone (calculs communs). Noms de Clément proposés en L-165, pas encore validés (V0).
-- Unités : secondes, studs, degrés.

local DeepFreeze = require(script.Parent.DeepFreeze)

-- Bonus d'amis (L-165 point 2, décision de Clément : +15 % d'argent par ami). Par ami Roblox du joueur présent
-- dans le même serveur ; plafond V0 proposé, absent du doc : 4 amis (+60 %). Ajouté aux autres bonus en pour cent
-- (DisplayService.GetIncomeBonus : Premium, index…), donc au revenu des objets exposés.
local PER_FRIEND = 0.15
local MAX_FRIENDS = 4 -- V0

local Hub = {
	-- Tags de Clément (L-165) : la pièce Zone (invisible, sans collision) de chaque modèle du hub.
	RewardsZoneTag = "RewardsZone", -- ENV_Hub_FreeGift : entrer ouvre UI_Rewards
	InviteZoneTag = "InviteZone", -- ENV_Hub_InviteNoob : entrer ouvre l'invitation de Roblox
	WheelZoneTag = "WheelZone", -- vague 80 (a266) : ENV_Hub_Wheel : entrer ouvre UI_Wheel (Features.Wheel)
	-- Enfants des modèles (L-165) : le cadeau qui flotte, le rig du noob.
	GiftName = "Gift",
	NoobName = "Noob",
	-- Billboard des étiquettes (L-165 point 6) : BB_ZoneLabel, son TextLabel Label, attribut texte LabelKey.
	LabelBillboard = "BB_ZoneLabel",
	LabelElement = "Label",
	LabelKeyAttribute = "LabelKey",
	LabelColorAttribute = "LabelColor", -- Color3 sur le LabelPoint (Clément, L-165) : posé sur Label.TextColor3

	-- Zone d'entrée (V0 proposés, absents du doc) : la boîte de la pièce Zone, à l'horizontale ; en hauteur, de
	-- ZoneBelow sous son bas à ZoneAbove au-dessus de son haut (une Zone peut être un disque plat au sol, et le
	-- HumanoidRootPart d'un R15 est à environ 3 studs du sol). On en sort une fois à plus de ExitMargin studs de
	-- la boîte (on ne « rentre » pas en marchant sur le bord). Position relue toutes les Tick s.
	ZoneBelow = 2,
	ZoneAbove = 8,
	ExitMargin = 2,
	Tick = 0.2,

	-- Cadeau (V0 proposés) : il monte et descend de FloatHeight studs autour de sa place (une période de
	-- FloatPeriod s) et tourne de SpinSpeed degrés par seconde sur l'axe Y de son pivot. Côté client seulement.
	Gift = {
		FloatHeight = 0.75,
		FloatPeriod = 2.5,
		SpinSpeed = 60,
		-- Vague GC3 (a283, audit a271 point 10) : le cadeau ne bouge qu'à moins de AnimDistance studs de la caméra et
		-- à l'écran (sphère de sa boîte, plus FloatHeight) ; sinon il reste où il est.
		AnimDistance = 120, -- V0 proposé (Cantin, 23/11)
		OnScreenOnly = true, -- V0 proposé (Cantin, 23/11)
	},

	-- L-548 (Clément, 28/11 ; Features.ExclusiveShowcase / ExclusiveShowcaseDev) : caisse exclusive du hub, lue par
	-- ExclusiveShowcaseController (client). Noms posés par Clément (place v1663) ; valeurs V0 de L-548.
	Showcase = {
		Model = "ENV_Hub_ExclusiveShowcase", -- le modèle, dans la map jouée (Find.inMap)
		Billboard = "BB_ExclusiveShowcase", -- gabarit sous ReplicatedStorage/Assets (UI), cloné dans le PlayerGui
		LabelPoint = "Root.LabelPoint", -- Adornee du billboard
		Price = "Root.BuyButton.Content.Price", -- prix du lot (Robux), dans le billboard
		BuyButton = "Root.BuyButton", -- clic : même achat que PromptPart
		Odd = "Root.Odds.Odd_%d.Chance", -- chance de la case n (Monetization.Crate.Odds), comme la boutique
		PromptPart = "PromptPart", -- y marcher ouvre l'achat, une fois par approche (règles de zone de HubZone)
		Display = "CrateDisplay", -- son pivot donne l'axe vertical de la rotation ; FxAnchor y reste fixe
		Crate = "CrateDisplay.ExclusiveCrate", -- tourne et flotte, en local
		PackCount = 3, -- le lot vendu ici (Clément : « Mets par 3 alors »), un des Monetization.Crate.Packs
		AnimDistance = 80, -- studs : la caisse ne bouge qu'à moins de cette distance de la caméra
		SpinPeriod = 8, -- s pour un tour autour de la verticale
		FloatHeight = 0.3, -- studs, de part et d'autre de la pose de Clément (le haut reste sous y 11,5)
		FloatPeriod = 2.4, -- s, période du sinus
		-- Textes du prix quand le lot ne se vend pas (en anglais, L-036), comme les cartes de la boutique Robux.
		SoonText = "Soon",
		TestText = "Not available in test",
	},

	-- Noob (V0 proposé) : Wave au plus une fois toutes les WaveCooldown s, quand un joueur entre dans sa zone.
	Noob = {
		WaveCooldown = 4,
	},

	FriendBonus = {
		PerFriend = PER_FRIEND,
		MaxFriends = MAX_FRIENDS,
		-- Attributs du Player posés par HubService, pour le HUD ou un écran qui voudra l'afficher.
		CountAttribute = "FriendsInServer", -- amis présents, plafond non appliqué
		BonusAttribute = "FriendBonus", -- fraction (0,3 = +30 %), plafond appliqué
	},

	-- Textes anglais des étiquettes, par LabelKey (V0 proposés, absents du doc ; prêts pour la traduction).
	-- Une clé inconnue : le texte de Clément reste, un avertissement en Studio.
	Labels = {
		WeaponShop = "WEAPONS",
		AuraShop = "AURAS",
		RobuxShop = "ROBUX SHOP",
		PawnShop = "SELL", -- L-515 (Clément 28/11, redemandé le 14/12) : le stand s'appelle « SELL », comme dans la map
		FreeGift = "FREE!",
		-- L-169 (Q2, Clément) : « +15 % MONEY PER FRIEND » est dans sa sous-ligne SubLabel, gardée telle quelle.
		InviteFriend = "INVITE A FRIEND",
		Wheel = "SPIN THE WHEEL",
		Leaderboard = "LEADERBOARD",
		Rewards = "REWARDS",
	} :: { [string]: string },
	-- L-647 (Cantin, 08/12 : bâtiment de la boutique d'auras gardé en boutique de trails) : quand les auras sont retirées
	-- (Features.AurasRemoved / AurasRemovedDev, Config/AuraMerge, relu à chaque peinture : HubZone.labelText), ces textes
	-- remplacent ceux de Labels pour la même clé. Coupé : Labels seul, comme avant.
	AurasRemovedLabels = {
		AuraShop = "TRAILS",
	} :: { [string]: string },
}

export type Hub = typeof(Hub)

return DeepFreeze(Hub)
