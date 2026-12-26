--!strict
-- Boutique Robux (DEV-100, MAJ 1 ; Partie 2, sections 3.1 et 4) : gamepasses, produits développeur,
-- prix en Robux et paramètres de leurs effets. Lu par MonetizationService (serveur) et
-- RobuxShopController (client, écran UI_RobuxShop). Tout reste coupé tant que Features.RobuxShop est
-- false.
--
-- Id : identifiant Roblox de l'offre, créé sur le Creator Hub AU NOM DU GROUPE du studio (le jeu et
-- ses produits appartiennent au groupe, liaison L-001). 0 = pas encore créé : offre désactivée, sans
-- erreur (le bouton d'achat ne fait rien, aucun reçu n'est attendu, la carte montre le prix de la
-- Config). Une fois un Id écrit ici, ne jamais supprimer ni recréer le produit sur le Creator Hub
-- (liaison 3.5, règle 9).
-- Ready : l'effet est codé. false = ni affichée ni vendue, même avec un Id : VIP (L-804 : codé, Ready = Features.VIPPass), Gants hydrauliques,
-- Vengeance (L-1002 : vendue par Monetization.Revenge), Rideau instantané et Chance ×3 attendent des modèles, des règles ou la MAJ 2 (liste dans
-- l'en-tête de MonetizationService ; a485 : le Bouclier 30 min est retiré, L-351). Un reçu d'une offre pas codée n'est jamais
-- accepté (NotProcessedYet) : on ne garde pas des Robux pour rien.
-- Prix : ceux du doc (4.1, 4.2), en Robux ; l'écran affiche celui de Roblox quand l'Id existe.
-- Textes : en anglais (L-036) ; noms et lignes d'effet des gamepasses repris de la maquette de Clément
-- (UI_RobuxShop, L-047). Icon : nom de l'icône de l'offre, celui de l'attribut IconAsset des cartes de
-- la maquette pour les gamepasses (UI_Icon_GP_…), un nom proposé pour les produits (UI_Icon_DP_…,
-- V0 proposé, absent du doc : à confirmer par Clément avec les rendus MOD-100).
-- Valeurs absentes du doc : marquées « V0 proposé, absent du doc ».
-- Vague 63 (a208 ; L-196, L-200, L-204) : 6 packs d'argent au lieu de 3 (icônes UI_Icon_DP_Cash_1 à _6),
-- CardColor par offre (couleur de la carte de UI_RobuxShop_v2, proposition de Clément en L-204), boosts du
-- HUD aussi dans l'onglet Boosts (ShopBoosts : même produit que les boutons du HUD, Config/Boosts), caisse
-- exclusive (Crate, derrière Features.RobuxCrate) et défilement de la v2 (Shop).
-- Vague 72 (a247 ; L-216 point 8, décision de Clément) : chance du serveur en Robux, 3 produits (×2, ×4, ×8)
-- dans l'onglet Boosts, derrière ServerLuck.Enabled (réglages et règle du cumul : ServerLuck plus bas). Prix,
-- durées, couleurs, icônes et textes : V0 proposés, absents du doc, à valider par Clément.
-- a285 (21/11, L-067) : les Id écrits ici sont ceux de PROD ; dans le jeu DEV, Config/ProductIds les remplace par
-- ceux de DEV (tous à 0 tant que les offres n'y sont pas créées) avant le gel du module. Caisse exclusive : contenu
-- (Crate.Items, objets Exclusive_* de Config/Items) et don codés (MonetizationService), toujours derrière
-- Features.RobuxCrate.
-- a294 (21/11, Cantin ; L-276) : chances validées (Épique au moins), caisse allumée dans le jeu DEV seulement
-- (Features.RobuxCrateDev et Config/ProductIds.IsDev : Crate.Live), toujours coupée en PROD (Features.RobuxCrate) ;
-- ouverture des colis réutilisée (Crate.Reveal, MonetizationService).
-- a485 (25/11 ; L-351, réponse de Clément « bloque pas l'ouverture » : les 7 V0 gardés ; prix décidés par Cantin le 25/11,
-- encore à valider par Clément en L-401) :
--   - PRIX DE SECOURS : le prix affiché est celui de Roblox (Creator Hub) dès que l'Id existe ; Price ne sert que si Roblox
--     ne répond pas, et pour le bouton x2 SPEED du HUD. Une valeur par offre, sur sa ligne : facile à changer ;
--   - ×2 Training devient « ×4 Training » avec Features.TrainingX4 (TrainingX4Dev en DEV) : ×4, et le plus fort de
--     ×2 Speed et ×4 Training compte (TrainingLadder, TrainingMultiplier plus bas) ; coupé : ×2 et ×2 qui se multiplient ;
--   - Fast Open s'appelle « Quick Lock » (texte : la clé FastOpen, l'attribut PassFastOpen et l'icône ne changent pas) ;
--   - Hydraulic Gloves (pas codé) : 1,5 × le meilleur outil, jamais plus que l'Angle Grinder (PowerFactor, PowerCap) ;
--   - VIP (pas codé) : verrou de la boutique +10 s au lieu de +30 s (CurtainBonus) ;
--   - Shield30 (bouclier 30 min) retiré pour de bon : jamais créé (Id 0 en DEV et en PROD), à ne jamais créer ;
--   - Open Now : 2 paliers en vente (19 et 39 R$ ; l'antivol le plus long fait 180 s, ShelfOpen.AntiTheft) ; les paliers
--     3 et 4 sont coupés (RetiredTiers : plus jamais proposés, mais un reçu en attente reste livré) ;
--   - Starter Pack : plus de fausse remise (OldPrice = nil : ni ancien prix ni « 75% OFF ») ;
--   - +4 Displays : carte montrée seulement si la boutique a ses présentoirs bonus, avec Features.ExtraStandsGate
--     (ExtraStands.Gate, MonetizationService et RobuxShopController).
-- L-547 (Clément, 28/11 ; Features.TrainingTiers, TrainingTiersDev en DEV) : entraînement en paliers ×2 (DoubleSpeed),
-- ×4 (DoubleTraining), ×8, ×16, ×32, ×64 (TrainingTier8 à 64, créés par Cantin le 05/12, L-596) ; une seule carte, celle
-- du palier suivant ; le plus haut possédé compte (TRAINING_LADDER, TrainingMultiplier, TrainingCardKey plus bas).
-- L-644 (Clément, 07/12 : « il n'y a plus de training, c'est seulement speed ») : avec les paliers, chaque marche s'appelle
-- « ×N Speed », effet « ×N speed on the treadmill » ; le plus haut palier possédé compte seul (rien ne se multiplie).
-- L-807 (Clément et Cantin, 12/12, prix validés) : prix à la baisse (prix de secours, ceux du Creator Hub à poser aussi) :
-- ×2 Speed 19, ×4 49, ×8 99, ×16 199, ×32 399, ×64 799 ; ×2 Cash 19 ; échelle ×N Cash (Features.CashTiers, CashTiersDev
-- en DEV : CashTier4, 8, 16 à 49, 99, 199, CashTiers et CashMultiplier plus bas, même logique que l'échelle Speed) ;
-- packs de Speed (Features.SpeedPacks, SpeedPacksDev en DEV : Speed10 à Speed480, onglet « Speed », SpeedPackAmount).
-- L-1035 (Clément ; Cantin 24/12) : échelle ×N Luck (Features.LuckLadder, LuckLadderDev en DEV) : ×2 Luck 19, puis LuckTier4 à
-- LuckTier64 à 49, 99, 199, 399, 799 (LuckTiers, LuckMultiplier, LuckCardKey plus bas, même logique que l'échelle Cash).
-- Boutique du 14/12 (Clément ; L-886, L-888, L-890, L-901, réponses de L-892 points 4 à 6), un interrupteur par demande :
--   - Features.VipAndX2Boosts (L-886) : VIP à +15 % de revenus et +15 % de gains du tapis, sans +10 s de verrou ; produits
--     ×2 Cash et ×2 Speed (CashX2, SpeedX2 : 30 min, joueur seul, 19 R$ ; X2Boosts plus bas) ;
--   - Features.ServerLuckLowPrices (L-888) : Server Luck ×2 / ×4 / ×8 à 19 / 49 / 99 R$ ;
--   - Features.LockOffersL901 (L-901) : produit Lock 10 min (Lock10, 30 R$) et carte FastOpen renommée « Long Lock ».

local DeepFreeze = require(script.Parent.DeepFreeze)
local Boosts = require(script.Parent.Boosts)
local Features = require(script.Parent.Features)
-- a285 : Config/ProductIds chargé s'il est là (bancs d'essai à liste de modules fixe) ; sans lui, les Ids de PROD.
-- a294 : IsDev lu aussi (sans le module : faux, comme en PROD).
local ProductIds: {
	Pick: (key: string, prodId: number) -> number,
	IsDev: boolean?,
	PurchasesDisabled: boolean?,
	PurchasesBlocked: (() -> (boolean, string?))?,
} = (function(): any
	local module = script.Parent:FindFirstChild("ProductIds")
	if module ~= nil then
		local ok, result = pcall(require, module :: any)
		if ok and type(result) == "table" then
			return result
		end
	end
	return {
		Pick = function(_: string, prodId: number): number
			return prodId
		end,
	}
end)()

-- Vague 72 (a247) : interrupteur de la chance du serveur (Ready des 3 produits ServerLuck*). false = cartes
-- cachées et reçus refusés (NotProcessedYet), comme toute offre pas codée. Éteint en V0 tant que Clément n'a pas
-- validé prix, durées et cumul ; true = 3 cartes de plus dans Boosts (une 2e rangée, comme l'onglet Argent).
-- a476 (L-375) : allumé partout avec Features.ServerLuck, ou dans le jeu DEV seulement avec ServerLuckDev (règle C2).
local SERVER_LUCK = Features.ServerLuck == true or (Features.ServerLuckDev == true and ProductIds.IsDev == true)
-- a499 (L-401) : la dose ×3 Luck (Luck3) ne se vend que si le modèle de chance R2 la lit (sinon reçu NotProcessedYet).
local LUCK_V2 = Features.LuckModelV2 == true or (Features.LuckModelV2Dev == true and ProductIds.IsDev == true)
-- Cantin (07/12) : ×3 Luck en attente d'une décision explicite (Features.Luck3OnHold) : montrée, pas vendue (plus bas).
local LUCK3_ON_HOLD = (Features :: any).Luck3OnHold == true
-- L-985 (Cantin, 22/12) : caisse exclusive à 5 objets, lu au chargement (même lecture que Config/Items, qui change la rareté
-- du Golden Gramophone). Coupé : les 6 objets d'avant.
local CRATE_FIVE: boolean = (Features :: any).ExclusiveCrateFive == true
	or ((Features :: any).ExclusiveCrateFiveDev == true and ProductIds.IsDev == true)
-- Cantin 18/12 (Features.OddsConform) : texte vrai de la carte ×3 Luck (la chance perso ne change pas la rareté des colis).
local ODDS_CONFORM = (Features :: any).OddsConform == true or ((Features :: any).OddsConformDev == true and ProductIds.IsDev == true)
-- Luck P3 additive (validation finale de Cantin, 18/12 nuit : informations commerciales exactes ; étude luck-1812/ADDITIF.md,
-- section 6) : Features.LuckP3, ou LuckP3Dev dans le jeu DEV, lu au chargement : textes des offres de Luck (les bonus
-- s'additionnent ; gamepass, dose et Server Luck comptent pour les colis de rayon, la roue et la caisse exclusive, pas pour
-- les colis offerts). Coupé : les textes d'avant.
local LUCK_P3_TEXTS = (Features :: any).LuckP3 == true or ((Features :: any).LuckP3Dev == true and ProductIds.IsDev == true)

-- Onglets de l'écran (3.1 : Offres, Gamepasses, Argent, Boosts ; Tabs.OffersTab… de L-047). L-807 : « Speed » = section
-- BUY SPEED (SpeedSection, sous CashSection ; pas d'onglet à elle : CashTab y mène).
export type Tab = "Offers" | "Gamepasses" | "Cash" | "Boosts" | "Speed"

export type PassKey =
	"DoubleCash"
	| "DoubleTraining"
	| "DoubleSpeed"
	| "VIP"
	| "AutoCollect"
	| "FastOpen"
	| "ExtraStands"
	| "HydraulicGloves"
	| "TrainingTier8" -- L-547 : paliers ×8 à ×64 de l'entraînement (TrainingTiers plus bas)
	| "TrainingTier16"
	| "TrainingTier32"
	| "TrainingTier64"
	| "CashTier4" -- L-807 : paliers ×4 à ×16 de l'argent (CashTiers plus bas)
	| "CashTier8"
	| "CashTier16"
	| "CashTier32" -- L-950 : paliers ×32 et ×64 de l'argent (Features.RobuxCatalogL950)
	| "CashTier64"
	| "DoubleLuck" -- L-950 : ×2 Luck permanent, chance personnelle (DoubleLuck plus bas)
	| "LuckTier4" -- L-1035 : paliers ×4 à ×64 de la Luck permanente (LuckTiers plus bas)
	| "LuckTier8"
	| "LuckTier16"
	| "LuckTier32"
	| "LuckTier64"
export type ProductKey =
	"OpenNow"
	| "Cash10"
	| "Cash30"
	| "Cash60"
	| "Cash180"
	| "Cash300"
	| "Cash720"
	| "Revenge"
	| "InstantShutter"
	| "StarterPack"
	| "Luck3"
	| "ServerLuck2"
	| "ServerLuck4"
	| "ServerLuck8"
	| "Speed10" -- L-807 : packs de Speed (SpeedMinutes)
	| "Speed30"
	| "Speed60"
	| "Speed180"
	| "Speed480"
	| "CashX2" -- 14/12 (L-886) : ×2 Cash 30 min, joueur seul (X2Boosts)
	| "SpeedX2" -- 14/12 (L-886) : ×2 Speed 30 min, joueur seul (X2Boosts)
	| "Lock10" -- 14/12 (L-901) : verrou de sa boutique 10 min (LockMinutes)
	| "BaseShield1h" -- L-981 : bouclier de base (ShieldSeconds)
	| "BaseShield24h"
	| "BaseShield72h"
	| "ServerCash2" -- L-950 : Server Cash ×2 / ×4 / ×8, tout le serveur 30 min (ServerBoosts)
	| "ServerCash4"
	| "ServerCash8"
	| "ServerSpeed2" -- L-950 : Server Speed ×2 / ×4 / ×8, tout le serveur 30 min (ServerBoosts)
	| "ServerSpeed4"
	| "ServerSpeed8"
	| "Crate" -- a285 : la caisse exclusive (Crate plus bas, pas dans Products : un produit par lot, Crate.Packs)

-- Un gamepass (achat unique, 4.1).
export type Pass = {
	Key: PassKey, -- clé du code et de l'attribut Pass<Key> du Player
	Order: number, -- rang de la carte dans l'onglet Gamepasses
	DisplayName: string,
	Effect: string, -- ligne d'effet de la carte
	Icon: string,
	Price: number, -- Robux (doc 4.1)
	Id: number, -- gamepass du Creator Hub ; 0 = pas encore créé
	Ready: boolean,
	CardColor: Color3?, -- couleur de sa carte dans UI_RobuxShop_v2 (L-204) ; nil = celle du Template
	Multiplier: number?, -- ×2 Argent (revenus), ×2 Entraînement et ×2 Vitesse (gains du tapis ; plus de banc, v2)
	DelayFactor: number?, -- Ouverture rapide : facteur des attentes d'ouverture des colis PNJ
	Stands: number?, -- +4 présentoirs : présentoirs au-delà du maximum
	-- a485 (L-351 question 4, V0 gardé ; pas encore codé) : Gants hydrauliques, puissance = PowerFactor × le meilleur outil
	-- acheté, jamais plus que l'outil PowerCap (Config/Tools), pour que la zone 6 reste à deux joueurs.
	PowerFactor: number?,
	PowerCap: string?,
	-- a485 (L-351 question 7, V0 gardé ; pas encore codé) : VIP, secondes ajoutées au verrou de la boutique (tuile Curtain).
	CurtainBonus: number?,
	-- a319 (L-303) : bouton de UI_HUD qui vend aussi ce gamepass (HudMenuController) : Price.Amount = Price ; caché
	-- s'il est possédé, si l'Id vaut 0, si la boutique est coupée ou tant que le serveur n'a pas eu la réponse de
	-- Roblox (attribut PassKnown<Key>).
	HudButton: string?,
	LuckFactor: number?, -- L-950, L-1035 : Luck permanente ×2 à ×64, facteur de la chance personnelle (LuckMultiplier, Shared/OpenLuck)
}

-- Un palier de prix d'« Ouvrir maintenant » : un produit développeur par palier (un produit Roblox a
-- un prix fixe). V0 proposé, absent du doc : le doc dit seulement « 19 à 99 selon le temps restant ».
export type OpenNowTier = {
	Id: number, -- produit développeur de ce palier ; 0 = pas encore créé
	Price: number, -- Robux
	Skip: number, -- secondes d'attente retirées au colis, au plus ; palier choisi : le plus petit Skip ≥ attente restante
}

-- Un produit développeur (achat répétable, 4.2).
export type Product = {
	Key: ProductKey,
	Tab: Tab,
	Order: number, -- rang de la carte dans son onglet
	DisplayName: string,
	Effect: string,
	Icon: string,
	Price: number, -- Robux (doc 4.2) ; Ouvrir maintenant : le premier palier
	Id: number, -- produit du Creator Hub ; 0 = pas encore créé ; Ouvrir maintenant : un Id par palier (Tiers)
	Ready: boolean,
	CardColor: Color3?, -- couleur de sa carte dans UI_RobuxShop_v2 (L-204) ; nil = celle du Template
	Minutes: number?, -- pack d'argent : minutes des revenus actuels (doc 4.2 : 10, 60, 300 ; 30, 180 et 720 : V0, L-196)
	Tiers: { OpenNowTier }?, -- Ouvrir maintenant
	-- a485 (25/11, Cantin) : paliers coupés, par leur numéro d'origine (clé OpenNow<n> de Config/ProductIds) : jamais
	-- proposés ni choisis par OpenNowTier, mais un reçu en attente de l'un d'eux est encore livré (MonetizationService).
	RetiredTiers: { [number]: OpenNowTier }?,
	Luck: number?, -- vague 72 (a247) : chance du serveur, facteur de la chance des colis pour tout le serveur
	LuckMinutes: number?, -- vague 72 (a247) : sa durée (min)
	SpeedMinutes: number?, -- L-807 : pack de Speed, minutes du tapis du joueur (SpeedPackAmount)
	X2: ("Cash" | "Speed")?, -- 14/12 (L-886) : boost ×2 du joueur seul (X2Boosts plus bas)
	LockMinutes: number?, -- 14/12 (L-901) : Lock 10 min, minutes de verrou de sa boutique (SkillTreeService.LockFor)
	ShieldSeconds: number?, -- L-981 : bouclier de base, secondes ajoutées à sa fin (BaseShieldService.GrantFor)
	-- L-950 : boost de tout le serveur (ServerBoosts plus bas) : famille, facteur et durée (min) de la tranche achetée
	Server: ("Cash" | "Speed")?,
	ServerFactor: number?,
	ServerMinutes: number?,
}

-- Vague 63 (L-196 point 3, L-204) : un boost du HUD (Config/Boosts) montré aussi dans l'onglet Boosts de la
-- boutique. Prix, Id et Ready sont ceux de Config/Boosts (Boost) : la carte et le bouton du HUD achètent le
-- même produit. Ready à false : la carte montre le prix et « Soon » au clic, rien n'est vendu.
export type ShopBoost = {
	Key: string, -- clé de Config/Boosts.List
	Order: number, -- rang de la carte dans l'onglet Boosts (avant Ouvrir maintenant, comme la maquette de Clément)
	DisplayName: string,
	Effect: string,
	Icon: string,
	CardColor: Color3?,
	Boost: Boosts.Boost,
}

-- Vague 63 (L-200, L-204) : un lot de la caisse exclusive (Crate.BuyRow.BuyButton1 à 3).
export type CratePack = {
	Count: number, -- caisses du lot
	Price: number, -- Robux
	Id: number, -- produit développeur ; 0 = pas encore créé
}

-- L-440 (Clément 27/11 ; Features.CosmeticRobuxBuy) : une arme ou un trail vendu en Robux, par le bouton violet
-- RobuxBuyButton de sa carte (UI_WeaponShop, UI_AuraShop). Un produit développeur par objet ; même modèle que Products :
-- Id PROD ici (Config/ProductIds.Dev[Key] dans le jeu DEV), Price = prix de secours, Ready = don codé.
export type ItemRobuxKind = "Weapon" | "Trail"
export type ItemRobuxOffer = {
	Key: string, -- clé de Config/ProductIds : Weapon<Id de Config/Tools> ou Trail<Id de Config/Cosmetics>
	Kind: ItemRobuxKind,
	ItemId: string, -- Id de l'arme (Config/Tools) ou du trail (Config/Cosmetics)
	Id: number, -- produit développeur du Creator Hub (au nom du groupe) ; 0 = pas encore créé : « Soon », rien vendu
	-- Prix de secours en Robux, montré seulement quand Roblox ne donne pas le sien (le prix affiché est celui du Creator
	-- Hub dès que l'Id existe ; L-687 : prix de Clément) ; 0 = pas décidé : « Buy » à la place.
	Price: number,
	Ready: boolean, -- don codé (MonetizationService) ; false = « Soon », reçu refusé (NotProcessedYet)
}

-- 12/12 (Features.BubblesPaid ; Config/Bubbles.Paid) : une bulle payante du tapis, un produit développeur par
-- multiplicateur. Key = ProductKey de Config/Bubbles.Paid (« Bubble<N> », clé de Config/ProductIds).
export type BubbleOffer = {
	Key: string,
	Id: number, -- produit développeur du Creator Hub (au nom du groupe) ; 0 = pas encore créé : la bulle n'apparaît pas
	Price: number, -- Robux, montré sur la bulle (prix du code = prix de Roblox, Cantin 11/12)
}

-- L-467 partie 1 (Cantin 15/12 tard : « 5 produits +1 LEVEL, 19 à 299 R$ » ; Features.TreadmillLevelRobux) : un palier du
-- « +1 LEVEL » du tapis, un produit développeur par palier (un produit a un prix fixe, comme Open Now).
export type LevelSkipTier = {
	Id: number, -- produit développeur (PROD ici, DEV : clé LevelSkip<n> de Config/ProductIds) ; 0 = pas créé : bouton caché
	Price: number, -- Robux (prix du code = prix de Roblox)
	UpTo: number, -- dernier achat du tapis couvert (n-ième achat = passage du niveau enregistré n − 1 à n, Upgrades.Costs[n])
}

-- Cantin 17/12 (Features.OfflineX2) : le produit ×2 des gains hors ligne (Monetization.OfflineDouble).
export type OfflineDoubleOffer = {
	Key: string, -- clé de Config/ProductIds (DEV)
	Id: number, -- produit développeur (PROD ici) ; 0 = pas créé : « Soon »
	Price: number, -- Robux (prix du code = prix de Roblox)
}

-- L-1002 (Cantin, 22/12 ; Features.Revenge, RevengeService) : un palier de prix de la copie d'un objet volé par un joueur, un
-- produit développeur par palier (un produit a un prix fixe).
export type RevengeOffer = {
	Index: number, -- numéro du palier (gardé dans la fiche du vol) et de sa clé « Revenge<n> » dans Config/ProductIds
	Key: string,
	Id: number, -- produit développeur (PROD ici, DEV : Config/ProductIds) ; 0 = pas créé : aucune offre
	Price: number, -- Robux (prix du code = prix de Roblox)
	Rarities: { string }, -- Ids de Config/Rarities couverts
	Product: Product, -- Sale.product de MonetizationService
}

-- L-817, L-905 (Features.ContextOffers, ContextOfferService ; lignes de Config/ContextOffers) : une offre proposée selon
-- l'endroit, un produit développeur chacune. Pas de carte dans la boutique Robux.
export type ContextOffer = {
	Key: string, -- clé de Config/ProductIds et du compteur dans le profil
	Id: number, -- produit développeur (PROD ici, DEV : Config/ProductIds) ; 0 = pas créé : rien de proposé
	Price: number, -- Robux (prix du code = prix de Roblox) ; 0 = à fixer : rien de proposé
	Feature: string, -- interrupteur de sa vente
	Uses: number?, -- utilisations par achat ; 0 = à fixer : rien de proposé ; nil : verrou (Product.LockMinutes)
	Product: Product, -- Sale.product de MonetizationService
}

-- Cantin 18/12 (Features.RobuxGift, GiftService) : une offre de la boutique Robux qu'un joueur peut offrir à un autre joueur
-- du serveur (bouton GiftButton de sa carte). Roblox ne vend ni gamepass ni produit « pour un autre » : chaque offre offrable
-- a son produit développeur « cadeau », au même prix, dont le reçu donne l'effet au destinataire (Gifts plus bas).
export type GiftOffer = {
	Key: string, -- clé de l'offre offerte (PassKey ou ProductKey)
	GiftKey: string, -- clé du produit cadeau dans Config/ProductIds : « Gift<Key> »
	Kind: "Pass" | "Product",
	Id: number, -- produit développeur cadeau de ce jeu ; 0 = pas créé : bouton cadeau caché, rien vendu
	Price: number, -- Robux : le prix de l'offre offerte (jamais une autre valeur)
	DisplayName: string, -- nom de l'offre offerte (« ×2 Cash »)
	Ladder: boolean, -- gamepass d'une échelle à paliers (×N Cash, ×N Speed) : proposé seulement avec Features.RobuxGiftTiers
	Product: Product, -- le produit cadeau (Sale.product de MonetizationService : clé GiftKey, « Gift: ×2 Cash »)
}

-- a485 (L-351) : interrupteurs de ce jeu, posés avant le gel comme Crate.Live (X partout, ou XDev dans le jeu DEV).
local function switchOn(name: string): boolean
	local raw = Features :: any
	return raw[name] == true or (raw[name .. "Dev"] == true and ProductIds.IsDev == true)
end
-- a485 : ×2 Training devient ×4 Training, et le plus fort de ×2 Speed et ×4 Training compte (Features.TrainingX4).
local TRAINING_X4 = switchOn("TrainingX4")
-- L-547 (Clément, 28/11) : entraînement en paliers ×2 → ×64, une seule carte (Features.TrainingTiers, TrainingTiersDev).
-- L-644 (07/12) : noms « ×N Speed » ; TrainingTiersNoX2 (L-634, ×2 Speed hors de l'échelle) retiré.
local TRAINING_TIERS = switchOn("TrainingTiers")
-- L-807 (Clément et Cantin, 12/12) : échelle ×N Cash (Features.CashTiers, CashTiersDev) et packs de Speed (Features.SpeedPacks,
-- SpeedPacksDev).
local CASH_TIERS = switchOn("CashTiers")
local SPEED_PACKS = switchOn("SpeedPacks")
-- L-804 (Clément, accord de Cantin, 12/12) : offre VIP (Features.VIPPass, VIPPassDev). Effet de la carte : « +10s lock »
-- seulement quand le verrou de la boutique existe dans ce jeu (Features.ShopLock, lu au chargement) : jamais un effet absent.
local VIP_PASS = switchOn("VIPPass")
-- Décision n° 13 de Cantin (13/12, Features.PaidEffectKept ; audit achats I3) : un gamepass déjà payé garde son effet quand
-- sa vente est coupée. CashTiers, TrainingTiers et VIPPass ne décident plus que de la vente (Ready, cartes) ; la possession
-- donne l'effet (CashMultiplier, TrainingMultiplier, VIP.Live plus bas ; boutique coupée : MonetizationService). Lu au
-- chargement, comme ces interrupteurs. Coupé : comme avant.
local PAID_EFFECT_KEPT = switchOn("PaidEffectKept")
-- 14/12 (L-886, Clément ; Features.VipAndX2Boosts, VipAndX2BoostsDev) : VIP à +15 % de revenus et +15 % de gains du tapis,
-- sans « +10s lock » ; produits ×2 Cash et ×2 Speed (X2Boosts plus bas). Coupé : comme avant.
local VIP_X2 = switchOn("VipAndX2Boosts")
-- 14/12 (L-888, Clément ; Features.ServerLuckLowPrices) : Server Luck ×2 / ×4 / ×8 à 19 / 49 / 99 R$. Coupé : 149 / 399 / 999.
local LUCK_LOW = switchOn("ServerLuckLowPrices")
-- 14/12 (L-901, Clément ; Features.LockOffersL901) : Lock 10 min (30 R$, seulement là où le verrou existe : Features.ShopLock)
-- et carte FastOpen « Long Lock » (nom et texte ; proposition docs/claude/gamepasses/LongLock.md). Coupé : comme avant.
local LOCK_OFFERS = switchOn("LockOffersL901")
-- Relecture du 14/12 : la carte FastOpen ne s'appelle « Long Lock » que si son effet existe aussi dans ce jeu
-- (Features.LongLockFactor : verrou ×2, SkillTreeService) ; un seul des deux allumé : « Quick Lock », nom et effet d'avant.
local LONG_LOCK_CARD = LOCK_OFFERS and switchOn("LongLockFactor")
local SHOP_LOCK = (Features :: any).ShopLock ~= false
-- L-950 (Cantin 17/12 tard ; Features.RobuxCatalogL950, RobuxCatalogL950Dev) : ×32 et ×64 Cash, gamepass ×2 Luck permanent,
-- Server Cash et Server Speed (ServerBoosts plus bas). Coupé : comme avant (rien montré ni vendu ; un effet payé reste).
local L950 = switchOn("RobuxCatalogL950")
-- L-1035 (Clément ; Cantin 24/12 : ×64, sans plafond ; Features.LuckLadder, LuckLadderDev) : Luck permanente en paliers ×2 → ×64,
-- une seule carte, comme Cash et Speed ; seulement là où la ×2 Luck se vend. Coupé : la ×2 Luck seule, à 199 R$, comme avant.
local LUCK_TIERS = switchOn("LuckLadder") and L950 and LUCK_V2
-- Texte d'effet d'un palier : le plus haut remplace les autres, seuls les boosts s'ajoutent. Coupé : celui d'avant.
local function luckEffect(factor: number): string
	if not LUCK_P3_TEXTS then
		return `×{factor} luck on every box, forever`
	end
	local rule = if not LUCK_TIERS then "adds up" elseif factor > 2 then "replaces lower passes, adds up with boosts" else "adds up with boosts"
	return `×{factor} Luck: shelf boxes, wheel & crate, forever · {rule}`
end
local VIP_EFFECT = if VIP_X2
	then "+15% income, +15% speed, VIP title, chat tag"
	elseif SHOP_LOCK then "+10% income, VIP title, chat tag, +10s lock"
	else "+10% income, VIP title, chat tag"

-- Gamepasses (4.1), dans l'ordre de la maquette (×2 CASH, ×2 TRAINING, VIP, AUTO COLLECT, FAST OPEN,
-- +4 DISPLAYS), puis les Gants hydrauliques. a319 (L-303) : ×2 Speed en 3e, juste après ×2 Training (même famille,
-- gains du tapis), les suivants décalés d'un rang.
-- a485 (25/11) : Price = prix de secours (Cantin, 25/11 ; à valider par Clément, L-401), voir l'en-tête.
local Passes: { Pass } = {
	-- L-807 (12/12) : 19 R$ (avant 299).
	{ Key = "DoubleCash", Id = 2098559046, Order = 1, Price = 19, Ready = true, CardColor = Color3.fromHex("45D63A"), Multiplier = 2, DisplayName = "×2 Cash", Effect = "Doubles all your income", Icon = "UI_Icon_GP_x2Cash" },
	-- a485 (L-351 question 2) : « ×4 Training » à ×4 avec Features.TrainingX4 ; coupé : « ×2 Training » à ×2, comme avant.
	-- Icône inchangée (UI_Icon_GP_x2Training, Clément). L-807 (12/12) : 49 R$ (avant 149).
	{ Key = "DoubleTraining", Id = 2099849032, Order = 2, Price = 49, Ready = true, CardColor = Color3.fromHex("FF9A2E"), Multiplier = if TRAINING_X4 then 4 else 2, DisplayName = if TRAINING_X4 then "×4 Training" else "×2 Training", Effect = if TRAINING_X4 then "×4 treadmill gains" else "×2 treadmill gains", Icon = "UI_Icon_GP_x2Training" },
	-- a319 (23/11, L-303, décision de Cantin) : « x2 SPEED » du HUD, gamepass permanent (prix : a485 plus bas), à la place
	-- du boost de 10 min à 29 R$ (Config/Boosts, retiré). Même effet que ce boost : × 2 sur les gains du tapis, multiplié par
	-- ×2 Training (× 4 avec les deux ; a485 : avec Features.TrainingX4, le plus fort des deux compte) et par les
	-- événements ; les trails n'y changent rien (ils multiplient la Speed affichée, pas le gain).
	-- Nom, effet, icône et couleur : ceux de l'ancienne carte « ×2 Speed » de l'onglet Boosts (L-204).
	-- a485 : 49 R$ (avant 149), aussi écrit par le bouton x2 SPEED du HUD (HudButton). L-807 (12/12) : 19 R$.
	{ Key = "DoubleSpeed", Id = 2101984255, Order = 3, Price = 19, Ready = true, CardColor = Color3.fromHex("F2553A"), Multiplier = 2, DisplayName = "×2 Speed", Effect = "×2 speed on the treadmill", Icon = "UI_Icon_SpeedBoost", HudButton = "SpeedBoostButton" },
	-- a485 (L-351 question 7) : verrou +10 s (avant +30 s). L-804 (12/12) : effet codé, vendu avec Features.VIPPass (Ready) ;
	-- plus d'aura (retirées le 07/12, L-645) : titre VIP, tag de chat, +10 % de revenus (Monetization.VIP plus bas).
	-- 14/12 (L-886, VipAndX2Boosts) : plus de CurtainBonus (le « +10s lock » sort de l'offre).
	{ Key = "VIP", Id = 2120434036, Order = 4, Price = 249, Ready = VIP_PASS, CardColor = Color3.fromHex("8A5CF0"), CurtainBonus = if VIP_X2 then nil else 10, DisplayName = "VIP", Effect = VIP_EFFECT, Icon = "UI_Icon_GP_VIP" },
	{ Key = "AutoCollect", Id = 2099027027, Order = 5, Price = 99, Ready = true, CardColor = Color3.fromHex("FFC928"), DisplayName = "Auto Collect", Effect = "Cash collects itself, anywhere", Icon = "UI_Icon_GP_AutoCollect" },
	-- a485 (L-351 question 3) : « Quick Lock » (avant « Fast Open ») ; clé, attribut PassFastOpen et icône inchangés.
	-- 14/12 (L-901, LockOffersL901 et LongLockFactor) : nom et texte « Long Lock » (docs/claude/gamepasses/LongLock.md) ; l'effet
	-- (verrou ×2) est à part (SkillTreeService).
	{ Key = "FastOpen", Id = 2099039016, Order = 6, Price = 99, Ready = true, CardColor = Color3.fromHex("2FA8F0"), DelayFactor = 0.5, DisplayName = if LONG_LOCK_CARD then "Long Lock" else "Quick Lock", Effect = if LONG_LOCK_CARD then "Shop lock lasts 2× longer" else "Anti-theft 2× shorter", Icon = "UI_Icon_GP_FastOpen" },
	{ Key = "ExtraStands", Id = 2099033063, Order = 7, Price = 349, Ready = true, CardColor = Color3.fromHex("E05AD8"), Stands = 4, DisplayName = "+4 Displays", Effect = "4 extra displays · Unlocks with Floor 1", Icon = "UI_Icon_GP_Displays" }, -- 11/12 (Cantin, L-767) : « Unlocks with Floor 1 » PROVISOIRE, à retirer quand le modèle ExtraStandsSpot de Clément est posé et que l'achat se fait à l'étage
	-- Texte V0 proposé, absent de la maquette. a485 (L-351 question 4) : 1,5 × le meilleur outil (avant 2,5 ×), jamais
	-- plus que l'Angle Grinder ; effet pas encore codé (Ready = false).
	{ Key = "HydraulicGloves", Id = 0, Order = 8, Price = 499, Ready = false, PowerFactor = 1.5, PowerCap = "AngleGrinder", DisplayName = "Hydraulic Gloves", Effect = "Exclusive tool: 1.5× your best tool, max Angle Grinder", Icon = "UI_Icon_GP_HydraulicGloves" },
	-- L-547 (Clément, 28/11 ; L-401 : « des prix des multiplicateurs jusqu'à ×64 ») : paliers ×8 à ×64 de l'entraînement, vendus
	-- seulement avec Features.TrainingTiers (Ready). Ids renseignés (produits créés sur le Creator Hub, au nom du groupe ; DEV : Config/ProductIds). Prix V0 proposés le 02/12, à valider par Clément : la suite de ×2 (49, ×2 Speed) et ×4
	-- (149, ×4 Training) déjà validés en L-401, environ × 1,6 à 2 par marche ; toute l'échelle : 3 095 R$. Nom, effet, icône,
	-- couleur et rang : posés par TrainingTiers plus bas. L-644 : noms et effets en Speed (jamais montrés sans les paliers).
	-- L-807 (12/12, validés par Clément et Cantin) : 99, 199, 399, 799 R$ (avant 299, 499, 799, 1 299).
	{ Key = "TrainingTier8", Id = 2109367253, Order = 2, Price = 99, Ready = TRAINING_TIERS, Multiplier = 8, DisplayName = "×8 Speed", Effect = "×8 speed on the treadmill", Icon = "UI_Icon_GP_x8Training" },
	{ Key = "TrainingTier16", Id = 2108941461, Order = 2, Price = 199, Ready = TRAINING_TIERS, Multiplier = 16, DisplayName = "×16 Speed", Effect = "×16 speed on the treadmill", Icon = "UI_Icon_GP_x16Training" },
	{ Key = "TrainingTier32", Id = 2109745236, Order = 2, Price = 399, Ready = TRAINING_TIERS, Multiplier = 32, DisplayName = "×32 Speed", Effect = "×32 speed on the treadmill", Icon = "UI_Icon_GP_x32Training" },
	{ Key = "TrainingTier64", Id = 2108738091, Order = 2, Price = 799, Ready = TRAINING_TIERS, Multiplier = 64, DisplayName = "×64 Speed", Effect = "×64 speed on the treadmill", Icon = "UI_Icon_GP_x64Training" },
	-- L-807 (Clément et Cantin, 12/12) : paliers ×4 à ×16 de l'argent, vendus seulement avec Features.CashTiers (Ready). Ids renseignés (produits créés sur le Creator Hub, au nom du groupe ; DEV : Config/ProductIds) ; « Soon » seulement tant que Features.CashTiers est coupé. Nom, effet,
	-- icône UI_Icon_GP_x{N}Cash (à dessiner par Clément), couleur et rang : posés par CashTiers plus bas.
	{ Key = "CashTier4", Id = 2122408070, Order = 1, Price = 49, Ready = CASH_TIERS, Multiplier = 4, DisplayName = "×4 Cash", Effect = "×4 all your income", Icon = "UI_Icon_GP_x4Cash" },
	{ Key = "CashTier8", Id = 2121100330, Order = 1, Price = 99, Ready = CASH_TIERS, Multiplier = 8, DisplayName = "×8 Cash", Effect = "×8 all your income", Icon = "UI_Icon_GP_x8Cash" },
	{ Key = "CashTier16", Id = 2121910179, Order = 1, Price = 199, Ready = CASH_TIERS, Multiplier = 16, DisplayName = "×16 Cash", Effect = "×16 all your income", Icon = "UI_Icon_GP_x16Cash" },
	-- L-950 (Cantin 17/12 tard) : paliers ×32 et ×64 de l'argent, 399 et 799 R$ (comme ×32 et ×64 Speed), vendus avec
	-- Features.CashTiers et RobuxCatalogL950. Ids à 0 : pas encore créés (au nom du groupe ; DEV : Config/ProductIds) : « Soon ».
	{ Key = "CashTier32", Id = 2130740395, Order = 1, Price = 399, Ready = CASH_TIERS and L950, Multiplier = 32, DisplayName = "×32 Cash", Effect = "×32 all your income", Icon = "UI_Icon_GP_x32Cash" },
	{ Key = "CashTier64", Id = 2129846397, Order = 1, Price = 799, Ready = CASH_TIERS and L950, Multiplier = 64, DisplayName = "×64 Cash", Effect = "×64 all your income", Icon = "UI_Icon_GP_x64Cash" },
	-- L-950 (Cantin 17/12 tard) : ×2 Luck permanent, pour le joueur seul, 199 R$ : ×LuckFactor sur sa chance personnelle
	-- (Shared/OpenLuck.PersonalFactorOf, modèle de chance R2 : vendu seulement là où il est lu, comme Luck3), multiplié avec la
	-- dose ×3 Luck de 30 min (V0). Droit propre : gamepass, attribut PassDoubleLuck ; jamais les reçus de Luck3. Carte verte
	-- Template_DoubleLuck de Clément (RobuxShopController). Id à 0 : pas encore créé : « Soon ». Rang V0 : après les autres.
	-- L-1035 : 19 R$ avec Features.LuckLadder. En PROD, l'ancien pass à 199 R$ (2130518376) devient alors LuckTier8 et DoubleLuck prend
	-- le pass neuf à 19 R$ (Cantin, 25/12 : qui a payé 199 R$ a la ×8) ; éteint, l'ancien pass reste la ×2 et LuckTier8 n'a pas d'Id.
	-- Une fois allumé en PROD, ne plus l'éteindre : qui a acheté la ×2 neuve la perdrait. DEV : même pass, prix baissé à 19 R$ le 25/12.
	{ Key = "DoubleLuck", Id = if LUCK_TIERS then 2133098066 else 2130518376, Order = 9, Price = if LUCK_TIERS then 19 else 199, Ready = L950 and LUCK_V2, CardColor = Color3.fromHex("2FBF71"), LuckFactor = 2, DisplayName = "×2 Luck", Effect = luckEffect(2), Icon = "UI_Icon_DP_Luck3" },
	-- L-1035 (Clément et Cantin, 24/12) : paliers ×4 à ×64 de la Luck permanente, vendus avec Features.LuckLadder (Ready). PROD :
	-- créés hors vente le 26/12 (oui de Cantin ; DEV : Config/ProductIds). Image : celle de la carte de Clément ; Icon ne sert qu'à un écran sans elle.
	{ Key = "LuckTier4", Id = 2133560765, Order = 9, Price = 49, Ready = LUCK_TIERS, CardColor = Color3.fromHex("2FBF71"), LuckFactor = 4, DisplayName = "×4 Luck", Effect = luckEffect(4), Icon = "UI_Icon_DP_Luck3" },
	{ Key = "LuckTier8", Id = if LUCK_TIERS then 2130518376 else 0, Order = 9, Price = 99, Ready = LUCK_TIERS, CardColor = Color3.fromHex("2FBF71"), LuckFactor = 8, DisplayName = "×8 Luck", Effect = luckEffect(8), Icon = "UI_Icon_DP_Luck3" },
	{ Key = "LuckTier16", Id = 2133463897, Order = 9, Price = 199, Ready = LUCK_TIERS, CardColor = Color3.fromHex("2FBF71"), LuckFactor = 16, DisplayName = "×16 Luck", Effect = luckEffect(16), Icon = "UI_Icon_DP_Luck3" },
	{ Key = "LuckTier32", Id = 2133022232, Order = 9, Price = 399, Ready = LUCK_TIERS, CardColor = Color3.fromHex("2FBF71"), LuckFactor = 32, DisplayName = "×32 Luck", Effect = luckEffect(32), Icon = "UI_Icon_DP_Luck3" },
	{ Key = "LuckTier64", Id = 2133415659, Order = 9, Price = 799, Ready = LUCK_TIERS, CardColor = Color3.fromHex("2FBF71"), LuckFactor = 64, DisplayName = "×64 Luck", Effect = luckEffect(64), Icon = "UI_Icon_DP_Luck3" },
}

-- L-547 (Clément, 28/11 : « d'abord ×2, puis ×4, puis ×8… ») : l'échelle de l'entraînement, du plus bas au plus haut. Les
-- deux premières marches sont les gamepasses déjà créés et vendus : ×2 Speed (DoubleSpeed, 49 R$, aussi vendu par le bouton
-- x2 SPEED du HUD) et ×4 Training (DoubleTraining, 149 R$) ; leurs Ids, clés et attributs Pass<Key> ne changent pas. Avec
-- Features.TrainingTiers : chaque marche prend le nom « ×N Speed » et l'effet « ×N speed on the treadmill » (L-644,
-- Clément 07/12 : « il n'y a plus de training, c'est seulement speed »), l'icône UI_Icon_GP_x{N}Training, la couleur et
-- le rang de la carte Training ; le plus haut palier possédé compte seul, rien ne se multiplie entre les marches
-- (TrainingMultiplier) ; la boutique ne montre qu'une carte, celle du palier suivant (TrainingCardKey). Coupé : rien.
local TRAINING_LADDER: { { Key: PassKey, Multiplier: number } } = {
	{ Key = "DoubleSpeed", Multiplier = 2 },
	{ Key = "DoubleTraining", Multiplier = 4 },
	{ Key = "TrainingTier8", Multiplier = 8 },
	{ Key = "TrainingTier16", Multiplier = 16 },
	{ Key = "TrainingTier32", Multiplier = 32 },
	{ Key = "TrainingTier64", Multiplier = 64 },
}
local TRAINING_CARD_COLOR = Color3.fromHex("FF9A2E") -- celle de la carte ×2 Training de Clément (L-204)
if TRAINING_TIERS then
	for _, step in TRAINING_LADDER do
		for _, pass in Passes do
			if pass.Key == step.Key then
				pass.Multiplier = step.Multiplier
				pass.DisplayName = `×{step.Multiplier} Speed`
				pass.Effect = `×{step.Multiplier} speed on the treadmill`
				pass.Icon = `UI_Icon_GP_x{step.Multiplier}Training`
				pass.CardColor = TRAINING_CARD_COLOR
				pass.Order = 2
			end
		end
	end
end

-- L-807 (Clément et Cantin, 12/12) : l'échelle de l'argent, comme celle de la vitesse : ×2 Cash (DoubleCash, déjà vendu,
-- Id, clé et attribut PassDoubleCash inchangés), puis ×4, ×8, ×16 Cash. Avec Features.CashTiers : chaque marche prend le nom
-- « ×N Cash », la couleur et le rang de la carte ×2 Cash ; le plus haut palier possédé compte seul (CashMultiplier) ; la
-- boutique ne montre qu'une carte, celle du palier suivant (CashCardKey). Coupé : ×2 Cash seul, comme avant.
local CASH_LADDER: { { Key: PassKey, Multiplier: number } } = {
	{ Key = "DoubleCash", Multiplier = 2 },
	{ Key = "CashTier4", Multiplier = 4 },
	{ Key = "CashTier8", Multiplier = 8 },
	{ Key = "CashTier16", Multiplier = 16 },
}
-- L-950 (Features.RobuxCatalogL950) : l'échelle continue à ×32 et ×64 (cartes, MAX au dernier) ; coupé : elle finit à ×16.
local CASH_LADDER_L950: { { Key: PassKey, Multiplier: number } } = {
	{ Key = "CashTier32", Multiplier = 32 },
	{ Key = "CashTier64", Multiplier = 64 },
}
if L950 then
	for _, step in CASH_LADDER_L950 do
		table.insert(CASH_LADDER, step)
	end
end
local CASH_CARD_COLOR = Color3.fromHex("45D63A") -- celle de la carte ×2 Cash (L-204)
if CASH_TIERS then
	for _, step in CASH_LADDER do
		for _, pass in Passes do
			if pass.Key == step.Key then
				pass.Multiplier = step.Multiplier
				pass.DisplayName = `×{step.Multiplier} Cash`
				pass.CardColor = CASH_CARD_COLOR
				pass.Order = 1
			end
		end
	end
end

-- L-1035 : l'échelle de la Luck permanente, du plus bas au plus haut (ordre des lignes à LuckFactor) : ×2 Luck (DoubleLuck, déjà vendu : Id, clé et attribut
-- PassDoubleLuck inchangés), puis ×4 à ×64. Le plus haut palier possédé compte seul (LuckMultiplier) ; la boutique ne montre qu'une
-- carte, celle du palier suivant (LuckCardKey).
local LUCK_LADDER: { { Key: PassKey, Multiplier: number } } = {}
for _, pass in Passes do
	if pass.LuckFactor ~= nil then
		table.insert(LUCK_LADDER, { Key = pass.Key, Multiplier = pass.LuckFactor })
	end
end

-- Produits développeur (4.2). Noms et lignes d'effet : V0 proposés, absents de la maquette.
local Products: { Product } = {
	{ Key = "StarterPack", Id = 3735788614, Tab = "Offers", Order = 1, Price = 99, Ready = true, DisplayName = "Starter Pack", Effect = "×2 Cash 1h + Hammer + $2.6K", Icon = "UI_Icon_DP_StarterPack" },
	-- 6 packs d'argent (L-196 point 1), du plus petit au plus gros. 10 min, 1 h et 5 h : doc 4.2 ; 30 min,
	-- 3 h et 12 h : V0 proposé, absent du doc. Couleurs du vert à l'or (L-204 ; 2, 4 et 6 : V0 entre celles de Clément).
	-- a485 (25/11, Cantin ; à valider par Clément, L-401) : 29, 69, 119, 249, 349 et 699 R$ (avant 49 à 1 599) : de 2,9 à
	-- 0,97 R$ la minute (rapport monetisation-2026-11-24, section 3.1).
	{ Key = "Cash10", Id = 3735788763, Tab = "Cash", Order = 1, Price = 29, Ready = true, CardColor = Color3.fromHex("5BCB3A"), Minutes = 10, DisplayName = "10 Minutes of Cash", Effect = "10 min of income", Icon = "UI_Icon_DP_Cash_1" },
	{ Key = "Cash30", Id = 3735788830, Tab = "Cash", Order = 2, Price = 69, Ready = true, CardColor = Color3.fromHex("3EBA4A"), Minutes = 30, DisplayName = "30 Minutes of Cash", Effect = "30 min of income", Icon = "UI_Icon_DP_Cash_2" },
	{ Key = "Cash60", Id = 3735788938, Tab = "Cash", Order = 3, Price = 119, Ready = true, CardColor = Color3.fromHex("22A85A"), Minutes = 60, DisplayName = "1 Hour of Cash", Effect = "1 hour of income", Icon = "UI_Icon_DP_Cash_3" },
	{ Key = "Cash180", Id = 3735789144, Tab = "Cash", Order = 4, Price = 249, Ready = true, CardColor = Color3.fromHex("85A739"), Minutes = 180, DisplayName = "3 Hours of Cash", Effect = "3 hours of income", Icon = "UI_Icon_DP_Cash_4" },
	{ Key = "Cash300", Id = 3735789195, Tab = "Cash", Order = 5, Price = 349, Ready = true, CardColor = Color3.fromHex("E8A618"), Minutes = 300, DisplayName = "5 Hours of Cash", Effect = "5 hours of income", Icon = "UI_Icon_DP_Cash_5" },
	{ Key = "Cash720", Id = 3735789566, Tab = "Cash", Order = 6, Price = 699, Ready = true, CardColor = Color3.fromHex("FFC21A"), Minutes = 720, DisplayName = "12 Hours of Cash", Effect = "12 hours of income", Icon = "UI_Icon_DP_Cash_6" },
	-- L-807 (ECO-001 section 4 ; prix validés par Clément et Cantin, 12/12) : 5 packs de Speed, section BUY SPEED (Tab « Speed »)
	-- sous BUY CASH ; montant = SpeedMinutes minutes du tapis du joueur (SpeedPackAmount), calculé par le serveur au reçu.
	-- Vendus seulement avec Features.SpeedPacks (Ready). Ids renseignés (produits créés, au nom du groupe) ; « Soon » seulement tant que Features.SpeedPacks est coupé.
	-- Couleurs : bleu de la Speed (V0, du clair au foncé) ; icônes UI_Icon_DP_Speed_1 à _5 (à dessiner par Clément).
	{ Key = "Speed10", Id = 3744198037, Tab = "Speed", Order = 1, Price = 19, Ready = SPEED_PACKS, CardColor = Color3.fromHex("5BC8FF"), SpeedMinutes = 10, DisplayName = "10 Minutes of Speed", Effect = "10 min of treadmill", Icon = "UI_Icon_DP_Speed_1" },
	{ Key = "Speed30", Id = 3744198045, Tab = "Speed", Order = 2, Price = 49, Ready = SPEED_PACKS, CardColor = Color3.fromHex("3FB1F5"), SpeedMinutes = 30, DisplayName = "30 Minutes of Speed", Effect = "30 min of treadmill", Icon = "UI_Icon_DP_Speed_2" },
	{ Key = "Speed60", Id = 3744198052, Tab = "Speed", Order = 3, Price = 79, Ready = SPEED_PACKS, CardColor = Color3.fromHex("2F95E8"), SpeedMinutes = 60, DisplayName = "1 Hour of Speed", Effect = "1 hour of treadmill", Icon = "UI_Icon_DP_Speed_3" },
	{ Key = "Speed180", Id = 3744198064, Tab = "Speed", Order = 4, Price = 179, Ready = SPEED_PACKS, CardColor = Color3.fromHex("2A76D6"), SpeedMinutes = 180, DisplayName = "3 Hours of Speed", Effect = "3 hours of treadmill", Icon = "UI_Icon_DP_Speed_4" },
	{ Key = "Speed480", Id = 3744198070, Tab = "Speed", Order = 5, Price = 399, Ready = SPEED_PACKS, CardColor = Color3.fromHex("2A57C2"), SpeedMinutes = 480, DisplayName = "8 Hours of Speed", Effect = "8 hours of treadmill", Icon = "UI_Icon_DP_Speed_5" },
	{
		Key = "OpenNow",
		Id = 0, -- inutilisé : un Id par palier, plus bas
		Tab = "Boosts",
		Order = 3, -- après zZz (ShopBoosts), comme la maquette de Clément (a319 : ×2 Speed est devenu un gamepass)
		CardColor = Color3.fromHex("18B894"),
		Price = 19,
		Ready = true,
		DisplayName = "Open Now",
		Effect = "Unlock now",
		Icon = "UI_Icon_DP_OpenNow",
		-- V0 proposé, absent du doc : 4 paliers, de l'attente d'un Rare (45 s) à celle d'un Secret
		-- (15 min, table 7.3), au prix du doc (19 à 99).
		Tiers = {
			{ Id = 3735789930, Price = 19, Skip = 60 }, -- jusqu'à 1 min
			{ Id = 3735790062, Price = 39, Skip = 180 }, -- jusqu'à 3 min
			-- Cantin 21/12 (antivol allongé jusqu'à 24 min) : paliers 3 et 4 de nouveau proposés, mêmes Ids et prix. Le 4 retire
			-- 24 min (avant 15) pour finir l'antivol le plus long ; nom et description à changer chez Roblox (« 15 min »).
			{ Id = 3735790266, Price = 59, Skip = 480 }, -- jusqu'à 8 min
			{ Id = 3735790374, Price = 99, Skip = 1440 }, -- jusqu'à 24 min
		},
	},
	-- Pas codés (Ready = false) : voir l'en-tête de MonetizationService.
	-- L-1002 (Cantin, 22/12) : remplace « Teleport behind your thief ». Jamais créé ni montré (Ready = false) : la copie se vend
	-- par Monetization.Revenge (un produit par prix). Entrée gardée parce que les bancs des reçus (a38, a39 et suivants) y posent
	-- un Id de banc pour prouver qu'un produit pas prêt n'est pas livré.
	{ Key = "Revenge", Id = 0, Tab = "Boosts", Order = 4, Price = 19, Ready = false, DisplayName = "Stolen Item Copy", Effect = "Get an exact copy of a stolen item", Icon = "UI_Icon_DP_Revenge" },
	{ Key = "InstantShutter", Id = 0, Tab = "Boosts", Order = 5, Price = 29, Ready = false, DisplayName = "Instant Shutter", Effect = "Close your shop right now", Icon = "UI_Icon_DP_InstantShutter" },
	-- a486 (Cantin, 25/11 ; note d'a479 : dose personnelle ×3 pendant 30 min ; prix inchangé, à valider par Clément, L-401) :
	-- 30 min au lieu de 15. Facteur et durée : Config/ShelfOpen.LuckV2 (PersonalFactor, PersonalMinutes), lus par le modèle
	-- de chance R2 ; le don à l'achat (attributs PersonalLuck et PersonalLuckEndsAt) reste à brancher avec le produit.
	{ Key = "Luck3", Id = 3736589743, Tab = "Boosts", Order = 6, Price = 79, Ready = LUCK_V2, DisplayName = "×3 Luck", Effect = if LUCK_P3_TEXTS then "Better items for 30 min · wheel & crate too · adds up" elseif ODDS_CONFORM then "Better items for 30 min" else "Rarer boxes for 30 min", Icon = "UI_Icon_DP_Luck3" },
	-- a485 (L-351 question 5, V0 gardé) : Shield30 (« 30 Min Shield », boutique inviolable 30 min) retiré pour de bon. Il
	-- n'a jamais été créé (Id 0 en DEV et en PROD) : aucun reçu possible. Ne jamais le créer sur le Creator Hub.
	-- Vague 72 (a247, L-216 point 8) : chance du serveur (comme le ×2, ×4, ×8 de Steal a Brainrot). V0 proposé,
	-- absent du doc : 15 min chacune ; 149, 399 et 999 R$ (le plus cher du jeu après le pack de 12 h) ; couleurs,
	-- et textes. Vague 73 (a253, L-240 point 2) : icône UI_Icon_DP_Luck3, celle de la carte SERVER LUCK de Clément
	-- (Luck3 n'est pas en vente, Ready = false : pas deux offres à la même icône tant qu'il le reste).
	-- a476 (L-375, Clément 25/11 : « les chances durent 30 minutes ») : 30 min au lieu de 15 (LuckMinutes et Effect).
	-- 14/12 (L-888, ServerLuckLowPrices) : 19 / 49 / 99 R$ (Clément, L-892 point 5).
	{ Key = "ServerLuck2", Id = 3743231933, Tab = "Boosts", Order = 8, Price = if LUCK_LOW then 19 else 149, Ready = SERVER_LUCK, CardColor = Color3.fromHex("3FC1FF"), Luck = 2, LuckMinutes = 30, DisplayName = "×2 Server Luck", Effect = "Whole server · 30 min", Icon = "UI_Icon_DP_Luck3" },
	{ Key = "ServerLuck4", Id = 3743231953, Tab = "Boosts", Order = 9, Price = if LUCK_LOW then 49 else 399, Ready = SERVER_LUCK, CardColor = Color3.fromHex("B15CFF"), Luck = 4, LuckMinutes = 30, DisplayName = "×4 Server Luck", Effect = "Whole server · 30 min", Icon = "UI_Icon_DP_Luck3" },
	{ Key = "ServerLuck8", Id = 3743231976, Tab = "Boosts", Order = 10, Price = if LUCK_LOW then 99 else 999, Ready = SERVER_LUCK, CardColor = Color3.fromHex("FFB21A"), Luck = 8, LuckMinutes = 30, DisplayName = "×8 Server Luck", Effect = "Whole server · 30 min", Icon = "UI_Icon_DP_Luck3" },
	-- 14/12 (L-886, Clément ; VipAndX2Boosts) : ×2 Cash et ×2 Speed, 30 min, joueur seul, 19 R$, à côté du Server Luck. Ids à 0
	-- (pas encore créés : « Soon »). Icônes : celles des gamepasses ×2 Cash et ×2 Speed (V0, en attendant les cartes de Clément).
	{ Key = "CashX2", Id = 3747317444, Tab = "Boosts", Order = 11, Price = 19, Ready = VIP_X2, CardColor = Color3.fromHex("45D63A"), X2 = "Cash", DisplayName = "×2 Cash", Effect = "×2 income · 30 min", Icon = "UI_Icon_GP_x2Cash" },
	{ Key = "SpeedX2", Id = 3747317525, Tab = "Boosts", Order = 12, Price = 19, Ready = VIP_X2, CardColor = Color3.fromHex("F2553A"), X2 = "Speed", DisplayName = "×2 Speed", Effect = "×2 treadmill speed · 30 min", Icon = "UI_Icon_SpeedBoost" },
	-- 14/12 (L-901, Clément : « Lock 10 min dans la base = 30 R$ » ; LockOffersL901) : verrou de sa boutique 10 min, vendu
	-- seulement là où le verrou existe (Features.ShopLock). Id à 0 (pas encore créé : « Soon »). Icône V0 : celle du verrou.
	-- L-981 : plus proposé quand le bouclier de base est en vente (Monetization.OfferHidden) ; Ready reste, pour les reçus.
	{ Key = "Lock10", Id = 3747317540, Tab = "Boosts", Order = 13, Price = 30, Ready = LOCK_OFFERS and SHOP_LOCK, CardColor = Color3.fromHex("2FA8F0"), LockMinutes = 10, DisplayName = "Lock 10 min", Effect = "Your shop locked for 10 min", Icon = "UI_Icon_GP_FastOpen" },
	-- L-950 (Cantin 17/12 tard ; Features.RobuxCatalogL950) : Server Cash et Server Speed, ×2 / ×4 / ×8 pour tout le serveur
	-- pendant 30 min, 19 / 49 / 99 R$, même logique que Server Luck (ServerBoosts plus bas). Ids à 0 : pas encore créés (au
	-- nom du groupe ; DEV : Config/ProductIds) : « Soon ». Icônes V0 : celles de ×2 Cash et ×2 Speed (cartes de Clément :
	-- Template_ServerCash et Template_ServerSpeed, RobuxShopController).
	{ Key = "ServerCash2", Id = 3747321003, Tab = "Boosts", Order = 14, Price = 19, Ready = L950, CardColor = Color3.fromHex("45D63A"), Server = "Cash", ServerFactor = 2, ServerMinutes = 30, DisplayName = "×2 Server Cash", Effect = "Whole server · 30 min", Icon = "UI_Icon_GP_x2Cash" },
	{ Key = "ServerCash4", Id = 3747321011, Tab = "Boosts", Order = 15, Price = 49, Ready = L950, CardColor = Color3.fromHex("45D63A"), Server = "Cash", ServerFactor = 4, ServerMinutes = 30, DisplayName = "×4 Server Cash", Effect = "Whole server · 30 min", Icon = "UI_Icon_GP_x2Cash" },
	{ Key = "ServerCash8", Id = 3747321025, Tab = "Boosts", Order = 16, Price = 99, Ready = L950, CardColor = Color3.fromHex("45D63A"), Server = "Cash", ServerFactor = 8, ServerMinutes = 30, DisplayName = "×8 Server Cash", Effect = "Whole server · 30 min", Icon = "UI_Icon_GP_x2Cash" },
	{ Key = "ServerSpeed2", Id = 3747321040, Tab = "Boosts", Order = 17, Price = 19, Ready = L950, CardColor = Color3.fromHex("F2553A"), Server = "Speed", ServerFactor = 2, ServerMinutes = 30, DisplayName = "×2 Server Speed", Effect = "Whole server · 30 min", Icon = "UI_Icon_SpeedBoost" },
	{ Key = "ServerSpeed4", Id = 3747321050, Tab = "Boosts", Order = 18, Price = 49, Ready = L950, CardColor = Color3.fromHex("F2553A"), Server = "Speed", ServerFactor = 4, ServerMinutes = 30, DisplayName = "×4 Server Speed", Effect = "Whole server · 30 min", Icon = "UI_Icon_SpeedBoost" },
	{ Key = "ServerSpeed8", Id = 3747321054, Tab = "Boosts", Order = 19, Price = 99, Ready = L950, CardColor = Color3.fromHex("F2553A"), Server = "Speed", ServerFactor = 8, ServerMinutes = 30, DisplayName = "×8 Server Speed", Effect = "Whole server · 30 min", Icon = "UI_Icon_SpeedBoost" },
}

-- L-981 (Cantin 22/12 ; Features.BaseShieldShop, demande aussi BaseShield) : bouclier de base, un produit par durée. Durées et
-- prix : Config/BaseShield.Offers. PROD : créés hors vente le 26/12 (oui de Cantin) ; DEV : Config/ProductIds.
-- Module absent (faux arbre d'un banc) : aucune ligne. Icône et couleur V0 : celles de Lock 10 min.
do
	local prodIds: { [string]: number } = { BaseShield1h = 3752449877, BaseShield24h = 3752449881, BaseShield72h = 3752449890 }
	local module = script.Parent:FindFirstChild("BaseShield")
	local ok, shield = pcall(function(): any
		return if module ~= nil then (require :: any)(module) else nil
	end)
	for index, offer in if ok and type(shield) == "table" then shield.Offers else {} do
		local hours = `{offer.Seconds // 3600}h`
		local product: Product = {
			Key = offer.Key,
			Id = prodIds[offer.Key] or 0,
			Tab = "Boosts",
			Order = 19 + index,
			Price = offer.Price,
			Ready = switchOn("BaseShield") and switchOn("BaseShieldShop"),
			CardColor = Color3.fromHex("2FA8F0"),
			ShieldSeconds = offer.Seconds,
			DisplayName = `{hours} Shield`,
			Effect = `Your shop can't be robbed for {hours}`,
			Icon = "UI_Icon_GP_FastOpen",
		}
		table.insert(Products, product)
	end
end

-- L-440 (Features.CosmeticRobuxBuy) : armes et trails en Robux, un produit par objet. Prix de secours : tableau validé
-- par Clément (L-687, 09/12 ; docs/claude/gamepasses/prix-robux-armes-trails-v0.md), sauf Magma Hammer à 499 (au lieu de
-- 299). Les 7 premiers rangs de chaque famille (poings et 6 armes, 7 trails : zones 1 et 2) ne sont pas vendus en Robux :
-- pas de ligne ici, leur bouton RobuxBuyButton reste caché (comme les auras, retirées, L-645). Ids renseignés (produits créés sur le Creator Hub, au nom du groupe) ; un objet sans Id ou coupé : bouton « Soon », rien vendu. Un objet absent de
-- la liste de ce jeu (WeaponsV2 ou Trails21 coupé) garde sa ligne, jamais vendue (MonetizationService ne l'indexe pas).
local ItemRobuxOffers: { ItemRobuxOffer } = {
	{ Key = "WeaponCrowbar", Kind = "Weapon", ItemId = "Crowbar", Id = 3743226914, Price = 19, Ready = true },
	{ Key = "WeaponShovel", Kind = "Weapon", ItemId = "Shovel", Id = 3743227021, Price = 29, Ready = true },
	{ Key = "WeaponCactusClub", Kind = "Weapon", ItemId = "CactusClub", Id = 3743227040, Price = 29, Ready = true },
	{ Key = "WeaponPickaxe", Kind = "Weapon", ItemId = "Pickaxe", Id = 3743227053, Price = 49, Ready = true },
	{ Key = "WeaponShipOar", Kind = "Weapon", ItemId = "ShipOar", Id = 3743227073, Price = 49, Ready = true },
	{ Key = "WeaponHammer", Kind = "Weapon", ItemId = "Hammer", Id = 3743227210, Price = 79, Ready = true },
	{ Key = "WeaponAnchor", Kind = "Weapon", ItemId = "Anchor", Id = 3743227237, Price = 79, Ready = true },
	{ Key = "WeaponIcePick", Kind = "Weapon", ItemId = "IcePick", Id = 3743227249, Price = 99, Ready = true },
	{ Key = "WeaponSledgehammer", Kind = "Weapon", ItemId = "Sledgehammer", Id = 3743227272, Price = 99, Ready = true },
	{ Key = "WeaponFireAxe", Kind = "Weapon", ItemId = "FireAxe", Id = 3743227411, Price = 149, Ready = true },
	{ Key = "WeaponObsidianAxe", Kind = "Weapon", ItemId = "ObsidianAxe", Id = 3743227439, Price = 149, Ready = true },
	{ Key = "WeaponAngleGrinder", Kind = "Weapon", ItemId = "AngleGrinder", Id = 3743227461, Price = 199, Ready = true },
	{ Key = "WeaponChainsaw", Kind = "Weapon", ItemId = "Chainsaw", Id = 3743227494, Price = 299, Ready = true },
	{ Key = "WeaponMagmaHammer", Kind = "Weapon", ItemId = "MagmaHammer", Id = 3743227645, Price = 499, Ready = true }, -- L-687 : 499, pas 299
	{ Key = "TrailWind", Kind = "Trail", ItemId = "Wind", Id = 3743227674, Price = 49, Ready = true },
	{ Key = "TrailSnow", Kind = "Trail", ItemId = "Snow", Id = 3743227691, Price = 49, Ready = true },
	{ Key = "TrailFootprints", Kind = "Trail", ItemId = "Footprints", Id = 3743227718, Price = 79, Ready = true },
	{ Key = "TrailCandyCane", Kind = "Trail", ItemId = "CandyCane", Id = 3743227837, Price = 79, Ready = true },
	{ Key = "TrailAurora", Kind = "Trail", ItemId = "Aurora", Id = 3743227857, Price = 99, Ready = true },
	{ Key = "TrailTurbo", Kind = "Trail", ItemId = "Turbo", Id = 3743227872, Price = 99, Ready = true },
	{ Key = "TrailLightningTrail", Kind = "Trail", ItemId = "LightningTrail", Id = 3743227883, Price = 149, Ready = true },
	{ Key = "TrailRainbow", Kind = "Trail", ItemId = "Rainbow", Id = 3743228001, Price = 149, Ready = true },
	{ Key = "TrailComet", Kind = "Trail", ItemId = "Comet", Id = 3743228023, Price = 199, Ready = true },
	{ Key = "TrailLava", Kind = "Trail", ItemId = "Lava", Id = 3743228045, Price = 199, Ready = true },
	{ Key = "TrailHyperspace", Kind = "Trail", ItemId = "Hyperspace", Id = 3743228066, Price = 199, Ready = true },
	{ Key = "TrailGalaxyTrail", Kind = "Trail", ItemId = "GalaxyTrail", Id = 3743228181, Price = 299, Ready = true },
	{ Key = "TrailPhoenix", Kind = "Trail", ItemId = "Phoenix", Id = 3743228199, Price = 399, Ready = true }, -- Cantin 11/12 : 399 (était 299, benchmark)
	{ Key = "TrailBlackHole", Kind = "Trail", ItemId = "BlackHole", Id = 3743228219, Price = 499, Ready = true }, -- Cantin 11/12 : 499 (était 299, benchmark)
}
local ItemRobuxByItem: { [string]: ItemRobuxOffer } = {}
for _, offer in ItemRobuxOffers do
	ItemRobuxByItem[offer.ItemId] = offer
end

-- 12/12 (décision de Cantin, demande de Clément ; Features.BubblesPaid / BubblesPaidDev) : bulles du tapis payantes dès
-- ×10, un produit par multiplicateur de Config/Bubbles.Paid. Prix (Cantin, 12/12 soir) : 3, 5, 9, 19 R$, calés sur les packs de Speed (une bulle = 3 s × N de tapis ; environ 2 à 3 fois le tarif d un pack). Produits
-- créés le 12/12 dans le DEV et la PROD (Ids PROD ici, DEV dans Config/ProductIds).
local BubbleOffers: { BubbleOffer } = {
	{ Key = "Bubble10", Id = 3744209772, Price = 3 },
	{ Key = "Bubble20", Id = 3744209787, Price = 5 },
	{ Key = "Bubble50", Id = 3744209809, Price = 9 },
	{ Key = "Bubble100", Id = 3744209822, Price = 19 },
}
-- 14/12 (Features.BubbleSevenPaid, BubbleSevenPaidDev ; Config/Bubbles) : la bulle ×7 payante, 2 R$ (V0). Produit pas encore
-- créé : Id 0 (PROD ici, DEV dans Config/ProductIds).
if switchOn("BubbleSevenPaid") then
	table.insert(BubbleOffers, 1, { Key = "Bubble7", Id = 3747317560, Price = 2 }) -- 17/12 tard : produit PROD créé par Open Cloud
end
local BubbleOfferByKey: { [string]: BubbleOffer } = {}
for _, offer in BubbleOffers do
	BubbleOfferByKey[offer.Key] = offer
end

-- Vague 63 (L-196 point 3, L-204) : les boutons en situation du HUD (Config/Boosts) aussi dans l'onglet Boosts.
-- Noms, effets, icônes (UI_Icon_Sleep) et couleurs : maquette de Clément (L-204). a319 (L-303) : la carte « ×2 Speed »
-- quitte l'onglet Boosts (le boost de 10 min est retiré) : c'est le gamepass DoubleSpeed de l'onglet Gamepasses.
local ShopBoosts: { ShopBoost } = {}
for _, entry in
	{
		-- Vague 71 (a238, L-213 point 1d) : nom de la carte V0 proposé (Clément voulait un texte, pas « zZz ») ;
		-- le bouton du HUD garde « zZz ».
		{ Key = "SleepGuards", Order = 2, DisplayName = "Sleeping Guards 60s", Effect = "Guards & police sleep 60s", Icon = "UI_Icon_Sleep", CardColor = Color3.fromHex("5B4BE0") },
		-- L-832 (Cantin 14/12 : « Mets la carte invisible 2 minutes dans l'onglet Boost ») : seul moyen de l'acheter (aucun
		-- bouton à l'écran). Carte seulement quand le boost est prêt (Ready : interrupteur allumé et produit créé), juste après
		-- Sleeping Guards (Order V0) ; nom, effet et icône : ceux de Config/Boosts.Invisible ; couleur de carte par défaut.
		{ Key = "Invisible", Order = 2.5, OnlyReady = true } :: any,
	} :: { any }
do
	for _, boost in Boosts.List do
		if boost.Key == entry.Key and not (entry.OnlyReady == true and boost.Ready ~= true) then
			table.insert(ShopBoosts, {
				Key = entry.Key,
				Order = entry.Order,
				DisplayName = entry.DisplayName or boost.DisplayName,
				Effect = entry.Effect or boost.Effect,
				Icon = entry.Icon or boost.Icon,
				CardColor = entry.CardColor,
				Boost = boost,
			})
		end
	end
end

local PassByKey: { [string]: Pass } = {}
for _, pass in Passes do
	PassByKey[pass.Key] = pass
end
local ProductByKey: { [string]: Product } = {}
for _, product in Products do
	ProductByKey[product.Key] = product
end

-- Cantin 18/12 (Features.RobuxGift / RobuxGiftDev) : offres offrables. Décisions de Cantin : les offres consommables à bouton
-- cadeau de la boutique, sauf les boosts du serveur (Server Luck, Server Cash, Server Speed : ils profitent déjà à tous) et la
-- caisse exclusive (achat au hasard). Offres permanentes (gamepasses, VIP compris) : offrables (Cantin 18/12), derrière
-- Features.RobuxGiftPasses / RobuxGiftPassesDev (Monetization.GiftPassesOn, lu à chaque demande ; coupé : aucun gamepass
-- proposé, mais leurs offres restent dans Offers / ByKey pour qu'un cadeau déjà payé soit toujours reçu et livré).
-- Cartes à paliers (échelles ×N Cash et ×N Speed) : Réserve (Cantin 18/12), derrière Features.RobuxGiftTiers /
-- RobuxGiftTiersDev (Monetization.GiftTiersOn), de la même façon : pas proposées, mais reçues et livrées si déjà payées.
-- V0 du code, à confirmer : pas non plus les offres qui changent des chances au hasard (×3 Luck, gamepasses ×2 à ×64 Luck : règle des
-- objets payants au hasard du compte du DESTINATAIRE), ni Open Now (son prix dépend de l'objet qui attend chez le
-- destinataire), ni le pack de départ (offre unique de la première heure), ni Sleeping Guards et Invisible (boosts du HUD à
-- effet immédiat). Une offre pas Ready dans ce jeu n'est pas offrable.
-- Ids PROD des produits cadeau (clé = clé de l'offre) : 0 tant qu'ils ne sont pas créés (au nom du groupe, au prix de
-- l'offre, nom « Gift: <nom de l'offre> ») ; Ids DEV dans Config/ProductIds, clé « Gift<Key> ». Un Id posé ne se supprime ni
-- ne se réutilise.
local GIFT_PROD_IDS: { [string]: number } = {
	-- Gamepasses (proposés avec Features.RobuxGiftPasses ; ceux des échelles Cash et Speed : avec RobuxGiftTiers aussi,
	-- Réserve : leurs produits ne sont pas à créer pour l'instant)
	DoubleCash = 0,
	DoubleTraining = 0,
	DoubleSpeed = 0,
	VIP = 3747529574,
	AutoCollect = 3747529577,
	FastOpen = 3747529582,
	ExtraStands = 3747529587,
	TrainingTier8 = 0,
	TrainingTier16 = 0,
	TrainingTier32 = 0,
	TrainingTier64 = 0,
	CashTier4 = 0,
	CashTier8 = 0,
	CashTier16 = 0,
	CashTier32 = 0,
	CashTier64 = 0,
	-- Produits
	Cash10 = 3747529592,
	Cash30 = 3747529595,
	Cash60 = 3747529597,
	Cash180 = 3747529602,
	Cash300 = 3747529604,
	Cash720 = 3747529666,
	Speed10 = 3747529668,
	Speed30 = 3747529670,
	Speed60 = 3747529672,
	Speed180 = 3747529673,
	Speed480 = 3747529676,
	CashX2 = 3747529679,
	SpeedX2 = 3747529682,
	Lock10 = 3747529688,
}
local GIFT_KEY_PREFIX = "Gift"
local GIFT_NAME = "Gift: %s"
local GiftOffers: { GiftOffer } = {}
local GiftByKey: { [string]: GiftOffer } = {}
do
	-- Clés des échelles à paliers, tous paliers compris quels que soient les interrupteurs des échelles.
	local ladderKeys: { [string]: boolean } = {}
	for _, ladder in { TRAINING_LADDER, CASH_LADDER, CASH_LADDER_L950 } do
		for _, step in ladder do
			ladderKeys[step.Key] = true
		end
	end
	local function add(key: string, kind: "Pass" | "Product", price: number, displayName: string)
		local prodId = GIFT_PROD_IDS[key]
		if prodId == nil then
			return
		end
		local giftKey = GIFT_KEY_PREFIX .. key
		local id = ProductIds.Pick(giftKey, prodId)
		local product: any = {
			Key = giftKey,
			Tab = "Offers",
			Order = 0,
			DisplayName = string.format(GIFT_NAME, displayName),
			Effect = "",
			Icon = "",
			Price = price,
			Id = id,
			Ready = true,
		}
		local offer: GiftOffer = { Key = key, GiftKey = giftKey, Kind = kind, Id = id, Price = price, DisplayName = displayName, Ladder = kind == "Pass" and ladderKeys[key] == true, Product = product }
		table.insert(GiftOffers, offer)
		GiftByKey[key] = offer
	end
	for _, pass in Passes do
		if pass.Ready then
			add(pass.Key, "Pass", pass.Price, pass.DisplayName)
		end
	end
	for _, product in Products do
		if product.Ready then
			add(product.Key, "Product", product.Price, product.DisplayName)
		end
	end
end

-- L-1002 (Cantin, 22/12) : paliers de la copie d'un objet volé : 19 R$ de Commun à Rare, 49 R$ Épique et Légendaire, 99 R$
-- Mythique et au-dessus. L'ordre ne change jamais : le numéro est gardé dans les profils. DEV : créés le 23/12 (Config/ProductIds) ; PROD : créés hors vente le 26/12.
-- READY passe à true avec la création des produits ; à false, rien n'est proposé et un reçu attend (NotProcessedYet).
local REVENGE_READY = true
local RevengeOffers: { RevengeOffer } = {}
for index, tier in
	{
		{ Id = 3752449856, Price = 19, Rarities = { "Common", "Uncommon", "Rare" } },
		{ Id = 3752449864, Price = 49, Rarities = { "Epic", "Legendary" } },
		{ Id = 3752449870, Price = 99, Rarities = { "Mythic", "Secret", "Divine" } },
	} :: { { Id: number, Price: number, Rarities: { string } } }
do
	local key = `Revenge{index}`
	local id = ProductIds.Pick(key, tier.Id)
	local product: any = {
		Key = key,
		Tab = "Offers",
		Order = 0,
		DisplayName = "Stolen Item Copy", -- V0 (anglais)
		Effect = "",
		Icon = "",
		Price = tier.Price,
		Id = id,
		Ready = REVENGE_READY,
	}
	table.insert(RevengeOffers, { Index = index, Key = key, Id = id, Price = tier.Price, Rarities = tier.Rarities, Product = product })
end

-- L-817, L-905 : offres proposées selon l'endroit (Config/ContextOffers). PROD : Ids à 0, à poser ici une fois les produits
-- créés (au nom du groupe) ; DEV : Config/ProductIds. Module absent (faux arbre d'un banc) : aucune ligne.
local ContextOfferList: { ContextOffer } = {}
do
	local prodIds: { [string]: number } = { ShopLock30 = 0, DoorSmash = 0, WindowSmash = 0, QuickGrab = 0 }
	local module = script.Parent:FindFirstChild("ContextOffers")
	local ok, config = pcall(function(): any
		return if module ~= nil then (require :: any)(module) else nil
	end)
	for _, offer in if ok and type(config) == "table" then config.Offers else {} do
		local id = ProductIds.Pick(offer.Key, prodIds[offer.Key] or 0)
		local product: any = {
			Key = offer.Key,
			Tab = "Offers",
			Order = 0,
			DisplayName = offer.DisplayName,
			Effect = offer.Effect,
			Icon = "",
			Price = offer.Price,
			Id = id,
			Ready = true, -- don codé ; la vente se décide dans Monetization.ContextOfferFor
			LockMinutes = offer.LockMinutes,
		}
		table.insert(ContextOfferList, { Key = offer.Key, Id = id, Price = offer.Price, Feature = offer.Feature, Uses = offer.Uses, Product = product })
	end
end

local Monetization = {
	Passes = Passes,
	Products = Products,
	PassByKey = PassByKey, -- clé = PassKey ; une clé inconnue renvoie nil
	ProductByKey = ProductByKey, -- clé = ProductKey
	ShopBoosts = ShopBoosts, -- vague 63 : boosts du HUD dans l'onglet Boosts (même produit, Config/Boosts)
	-- a500 (26/11, Cantin) : achats Robux coupés sur ce serveur (jeu TEST, Config/ProductIds.PurchasesDisabled) : tous les
	-- Ids y valent 0 ; la boutique reste visible, chaque carte dit « Not available in test » et ne lance rien.
	-- 07/12 : valeur lue au chargement ; côté client, ce qui ouvre un achat lit Monetization.PurchasesBlocked() (plus bas),
	-- qui compte aussi le client du jeu DEV publié sans l'état du serveur.
	PurchasesDisabled = ProductIds.PurchasesDisabled == true,
	-- Cantin (07/12, Features.Luck3OnHold) : true = la dose ×3 Luck est en attente d'une décision : montrée avec
	-- « Soon », jamais vendue (son Id est lu 0, voir la fin du module).
	Luck3OnHold = LUCK3_ON_HOLD,
	-- Luck P3 additive (18/12) : textes de Luck exacts allumés dans ce jeu (LUCK_P3_TEXTS plus haut ; lu par MonetizationService).
	LuckP3Texts = LUCK_P3_TEXTS,
	-- a485 (L-351 question 2) : true (Features.TrainingX4 dans ce jeu) = les gains du tapis prennent le plus fort de
	-- ×2 Speed et ×4 Training, sans les cumuler ; false = leur produit, comme avant (TrainingMultiplier plus bas).
	-- L-547 : vrai aussi avec Features.TrainingTiers (le plus haut palier possédé compte seul).
	TrainingLadder = TRAINING_X4 or TRAINING_TIERS,
	-- L-547 (Features.TrainingTiers dans ce jeu) : Enabled ; Ladder = l'échelle ×2 → ×64 (clé du gamepass, multiplicateur),
	-- du plus bas au plus haut (TRAINING_LADDER plus haut).
	TrainingTiers = {
		Enabled = TRAINING_TIERS,
		Ladder = TRAINING_LADDER,
	},
	-- L-807 (Features.CashTiers dans ce jeu) : Enabled ; Ladder = l'échelle ×2 → ×16 Cash (CASH_LADDER plus haut).
	CashTiers = {
		Enabled = CASH_TIERS,
		Ladder = CASH_LADDER,
	},
	-- L-1035 (Features.LuckLadder dans ce jeu) : Enabled ; Ladder = l'échelle ×2 → ×64 Luck (LUCK_LADDER plus haut), toujours entière.
	LuckTiers = {
		Enabled = LUCK_TIERS,
		Ladder = LUCK_LADDER,
	},
	-- L-807 (Features.SpeedPacks dans ce jeu ; ECO-001 section 4) : packs de Speed (produits à SpeedMinutes). Live =
	-- l'interrupteur de ce jeu ; GainAttribute = attribut du Player posé par MonetizationService (gain de Speed d'une seconde
	-- de tapis, base des packs : niveau du tapis × gamepasses Speed ; sans bulle, événement ni admin abuse), lu par la
	-- boutique pour écrire le montant de chaque carte (× le trail, comme le HUD).
	SpeedPacks = {
		Live = SPEED_PACKS,
		GainAttribute = "SpeedPackGain",
	},
	-- L-804 (Features.VIPPass dans ce jeu) : offre VIP. Live = l'interrupteur de ce jeu ; IncomeBonus = bonus en pour cent
	-- (fraction) additionné à Premium et aux autres (DisplayService.GetIncomeBonus) ; TitleId = titre de Config/Titles donné
	-- au porteur ; ChatTag et ChatTagColor = préfixe du chat (VipChatTagController), dans l'or du titre (ECO-001 section 9).
	-- Le +10 s du verrou est le CurtainBonus de la ligne VIP (SkillTreeService.GetLockBonus).
	-- Décision n° 13 (Features.PaidEffectKept) : Live = les effets du gamepass VIP possédé (revenu, titre, tag, verrou) sont
	-- donnés, VIPPass coupé compris ; la vente suit toujours VIPPass seul (Ready de la ligne VIP). Coupé : VIPPass, comme avant.
	-- 14/12 (L-886, VipAndX2Boosts) : IncomeBonus 0,15 (avant 0,1) ; SpeedBonus = bonus des gains du tapis (fraction, ×(1 + SpeedBonus),
	-- TrainingService.GetGainMultiplier) ; nil coupé.
	VIP = {
		Live = VIP_PASS or PAID_EFFECT_KEPT,
		IncomeBonus = if VIP_X2 then 0.15 else 0.1,
		SpeedBonus = if VIP_X2 then 0.15 else nil :: number?,
		TitleId = "VIP",
		ChatTag = "[VIP]",
		ChatTagColor = "#FFC21A",
	},
	-- 14/12 (L-886, Features.VipAndX2Boosts) : produits CashX2 et SpeedX2 (Product.X2), pour le joueur seul. Live = l'interrupteur de
	-- ce jeu (vente : Ready). Minutes par achat (un rachat les ajoute au temps qui reste) ; Multiplier sur les revenus (Cash, comme
	-- le boost ×2 argent, multiplié avec lui) ou sur les gains du tapis (Speed). Fin gardée dans le profil (Boosts[Attribute],
	-- os.time(), comptée même hors ligne) et posée en attribut du Player (même nom ; absent ou passé = inactif), lu par les
	-- pastilles (L-875). Un boost payé garde son effet interrupteur coupé.
	X2Boosts = {
		Live = VIP_X2,
		Minutes = 30,
		Multiplier = 2,
		Cash = { Key = "CashX2", Attribute = "CashX2Until" },
		Speed = { Key = "SpeedX2", Attribute = "SpeedX2Until" },
		Text = "×2 %s for %d min!", -- V0 (anglais) : « Cash » ou « Speed », minutes restantes
	},
	-- 14/12 (L-901, Features.LockOffersL901) : produit Lock10 (Product.LockMinutes). Text : message du joueur (V0, anglais).
	Lock10 = {
		Text = "Your shop is locked for %d min!",
	},
	-- L-950 (Features.RobuxCatalogL950) : gamepass ×2 Luck permanent, premier palier de LuckTiers (L-1035). Live = vendu dans ce jeu
	-- (Ready de la ligne DoubleLuck) ; Attribute = attribut Pass<Clé> du Player posé par MonetizationService (possession) ; Factor =
	-- facteur de la chance personnelle (LuckFactor de la ligne). L'effet (LuckMultiplier) suit la possession seule (un gamepass payé
	-- garde son effet interrupteur coupé).
	DoubleLuck = {
		Live = L950 and LUCK_V2,
		Key = "DoubleLuck",
		Attribute = "PassDoubleLuck",
		Factor = 2,
	},
	-- L-950 (Features.RobuxCatalogL950) : Server Cash et Server Speed (produits à Server, ServerFactor, ServerMinutes), même
	-- logique que la chance du serveur (ServerLuck plus bas) : chaque achat est une tranche (facteur, durée) en file pour tout le
	-- serveur ; seule la tranche au plus fort facteur tourne (la plus ancienne à égalité), les autres attendent sans perdre de
	-- temps ; file gardée à l'arrêt du serveur comme Server Luck (Features.ServerLuckKeep, Keep.StoreName propre à la famille) ;
	-- achat en escalier comme Server Luck (ServerLuck.Stairs.Needs, Features.ServerLuckStairs). Effets (MonetizationService) :
	-- Cash = revenus de tous × facteur (temporaire, comme le ×2 Cash de 30 min : ni hors ligne, ni packs d'argent) ; Speed =
	-- gains du tapis de tous × facteur. Cumul avec les boosts personnels et les gamepasses : multiplication (V0). Live =
	-- l'interrupteur de ce jeu (vente : Ready) ; une tranche payée tourne jusqu'au bout, interrupteur coupé compris.
	-- Par famille, attributs du Workspace lus par le client : Attribute (facteur en cours, absent sans boost), EndsAtAttribute
	-- (heure du serveur où ce facteur finit), ByAttribute (nom de l'acheteur), QueuedMaxAttribute (plus fort facteur en attente).
	ServerBoosts = {
		Live = L950,
		Kinds = { "Cash", "Speed" },
		Cash = { Attribute = "ServerCash", EndsAtAttribute = "ServerCashEndsAt", ByAttribute = "ServerCashBy", QueuedMaxAttribute = "ServerCashQueuedMax", StoreName = "ServerCashCredit", Word = "CASH", Line = "More cash for everyone", Color = "45D63A" },
		Speed = { Attribute = "ServerSpeed", EndsAtAttribute = "ServerSpeedEndsAt", ByAttribute = "ServerSpeedBy", QueuedMaxAttribute = "ServerSpeedQueuedMax", StoreName = "ServerSpeedCredit", Word = "SPEED", Line = "Faster treadmill for everyone", Color = "F2553A" },
		-- Textes V0 (anglais) : acheteur, « ×8 », « CASH », durée ; Queued ajoute le facteur en cours ; Resumed : reprise après
		-- l'arrêt d'un serveur. Annonce à tous : Shared/Announce.serverBoost (même phrase que Server Luck).
		Messages = {
			Started = "%s gave the whole server %s %s for %s!",
			Queued = "%s gave the server %s %s for %s! Starts after the current one.",
			Resumed = "%s's %s %s resumed for %s!",
		},
		Refused = "×%d Server %s must be active first!", -- Notify du serveur qui refuse la demande (escalier) : facteur, famille
	},
	-- 15/12 (L-911, Clément : « 30 secondes de vitesse ×2 sur le tapis » ; Features.TreadmillAd / TreadmillAdDev) : pub
	-- récompensée du tapis (AdRewardService, TreadmillAdController). Live = l'interrupteur de ce jeu, lu au chargement. Id =
	-- produit développeur de la récompense (PROD ici, DEV : clé AdSpeedX2 de Config/ProductIds ; 0 = carte jamais montrée,
	-- reçu jamais accepté). Seconds de ×Multiplier sur les gains du tapis (TrainingService.GetGainMultiplier), en mémoire du
	-- serveur seulement (rien dans le profil : la récompense ne survit pas au départ) ; un reçu pendant un boost ajoute
	-- Seconds à sa fin. Attribute = heure serveur de fin (Workspace:GetServerTimeNow), posée sur le Player, retirée à la fin.
	-- Cooldown (V0) : secondes entre deux demandes de pub d'un joueur (le serveur refuse avant). Text : message (V0, anglais).
	TreadmillAd = {
		Live = switchOn("TreadmillAd"),
		Key = "AdSpeedX2",
		Id = ProductIds.Pick("AdSpeedX2", 3747317575), -- 17/12 tard : produit PROD créé par Open Cloud
		Seconds = 30,
		Multiplier = 2,
		Attribute = "AdSpeedX2EndsAt",
		Cooldown = 5,
		Text = "×2 treadmill speed for %d s!",
	},
	-- L-617 (Features.TrainingTierPicker, TrainingTierPickerDev en DEV ; seulement avec TrainingTiers) : carte de l'échelle
	-- « ×A → ×B speed on the treadmill » (L-644) et bouton « View all tiers » (RobuxShopController, RobuxShop/TrainingTiers).
	TrainingPicker = switchOn("TrainingTierPicker") and TRAINING_TIERS,
	-- L-617 (Features.RobuxPriceStrict, RobuxPriceStrictDev en DEV) : prix pas lu chez Roblox = « Buy », jamais celui de la
	-- Config, boutique ouverte (RobuxShopController.refreshCard).
	PriceStrict = switchOn("RobuxPriceStrict"),
	-- L-583 (Features.ChanceDetailsView, ChanceDetailsViewDev en DEV) : bouton « Chances » et vue « Détails des chances »
	-- sur les offres au hasard (RobuxShopController, RobuxShop/ChanceView ; chiffres de Shared/ChanceDetails.ForOffer).
	ChanceView = switchOn("ChanceDetailsView"),
	-- L-885 (Features.ChanceDropScreen, ChanceDropScreenDev en DEV) : le ChancesButton de repli du code est une pastille (au
	-- moins 44 px de large et de haut). Le reste de L-885 (RobuxShop/ChanceView) lit l'interrupteur à chaque ouverture.
	ChanceDrop = switchOn("ChanceDropScreen"),
	-- Cantin, 11/12 (Features.LuckOddsHidden) : ChancesButton caché sur les offres de Luck, gardé sur la caisse exclusive.
	LuckOddsHidden = switchOn("LuckOddsHidden"),
	-- a485 (brief L-351 point 5) : +4 Displays proposé seulement si la boutique du joueur a ses présentoirs bonus.
	-- Gate (Features.ExtraStandsGate dans ce jeu) : MonetizationService pose l'attribut Attribute du Player (true = les
	-- présentoirs DisplaySlot_21 à 20 + Stands sont utilisables : posés dans la parcelle, ou dans le Floor_2 une fois
	-- l'étage acheté, Cantin le 25/11 ; absent sinon) et RobuxShopController cache la carte sans lui (sauf gamepass
	-- possédé) ; son achat passe par le serveur (remote PromptExtraStands), qui le refuse sans lui. Gate à false : carte
	-- toujours montrée, attribut jamais posé, fenêtre d'achat ouverte par le client, comme avant.
	ExtraStands = {
		Gate = switchOn("ExtraStandsGate"),
		Attribute = "ExtraStandsReady",
	},
	-- L-440 (Features.CosmeticRobuxBuy, CosmeticRobuxBuyDev en DEV) : armes et trails en Robux (ItemRobuxOffers plus haut).
	-- Live = l'interrupteur de ce jeu : false = boutons RobuxBuyButton cachés, aucun reçu de ces produits accepté.
	-- ByItem : clé = Id de l'arme ou du trail (même espace d'Id que BuyItem, ShopService) ; une clé inconnue renvoie nil.
	-- Prompt : délai (s) pendant lequel un 2e clic sur le même bouton n'ouvre pas une 2e fenêtre d'achat (V0).
	ItemRobux = {
		Live = switchOn("CosmeticRobuxBuy"),
		Offers = ItemRobuxOffers,
		ByItem = ItemRobuxByItem,
		PromptCooldown = 1,
		-- Textes du bouton (en anglais, L-036 ; V0 : ceux de la boutique Robux).
		SoonText = "Soon",
		BuyText = "Buy",
		TestText = "Not available in test",
	},
	-- 12/12 (Features.BubblesPaid, BubblesPaidDev en DEV ; Config/Bubbles.Paid) : bulles payantes du tapis. Live =
	-- l'interrupteur de ce jeu (lu au chargement : pris au prochain serveur) : false = aucune bulle payante, ×10 et ×20
	-- gratuits comme avant. Les reçus de ces produits sont livrés même coupé (rien n'est perdu après un paiement).
	-- ByKey : clé = ProductKey ; une clé inconnue renvoie nil.
	BubblesPaid = {
		Live = switchOn("BubblesPaid"),
		Offers = BubbleOffers,
		ByKey = BubbleOfferByKey,
	},
	-- L-467 partie 1 (Cantin 15/12 tard ; Features.TreadmillLevelRobux / TreadmillLevelRobuxDev, lus à chaque appel :
	-- LevelSkipOn plus bas) : bouton « +1 LEVEL » (RobuxButton du panneau du tapis, UpgradeController) ; le serveur choisit le
	-- palier selon le niveau du tapis (LevelSkipTierFor), ouvre la fenêtre d'achat (remote PromptLevelSkip) et le reçu monte le
	-- tapis d'un niveau par ShopService.GrantTreadmillLevel, comme l'achat en $ (MonetizationService.LevelSkip). Prix : Cantin ;
	-- Ids à 0 tant que les produits ne sont pas créés (au nom du groupe) : bouton caché, rien vendu.
	-- Découpe des achats (V0 du chef code, 15/12, à trancher par Cantin) : sur les prix en $ de la table active
	-- (Config/Economy, table 2 « poids » : 150 $ au 1er achat, 2,5 Q$ au 24e), un palier commence à chaque grand saut de prix
	-- (achats 12 et 16 : ×1 000 et ×100) et les deux bouts sont coupés à l'ordre de grandeur : 1 à 6 (150 $ à 480 K),
	-- 7 à 11 (970 K à 9,4 M), 12 à 15 (9,4 B à 85 B), 16 à 19 (8,5 T à 300 T), 20 à 24 (460 T à 2,5 Q). Au-delà de UpTo du
	-- dernier : le dernier palier.
	LevelSkip = {
		Key = "LevelSkip",
		Upgrade = "Treadmill", -- Id de Config/Upgrades : le tapis seulement
		Tiers = {
			{ Id = 3747317637, Price = 19, UpTo = 6 }, -- 17/12 tard : produits PROD créés par Open Cloud
			{ Id = 3747317645, Price = 39, UpTo = 11 },
			{ Id = 3747317649, Price = 79, UpTo = 15 },
			{ Id = 3747317652, Price = 149, UpTo = 19 },
			{ Id = 3747317658, Price = 299, UpTo = 24 },
		} :: { LevelSkipTier },
		-- Relecture du 15/12 (R1, R2 ; V0 du chef code, à dire à Cantin) : durée de vie (s) d'une fenêtre « +1 LEVEL » ouverte
		-- par le serveur : une seule à la fois par joueur pendant ce temps (sauf fermée sans achat ou servie), et un reçu de
		-- son palier reste livrable si le tapis a monté en $ entre-temps ; au-delà, un palier trop bas est refusé.
		OfferSeconds = 120,
	},
	-- Cantin 17/12 (« Fais le x2 à 49 Robux » ; d'abord « ×10 à 99 R$ ») ; Features.OfflineX2 / OfflineX2Dev, lus à chaque appel
	-- (OfflineDoubleOffer plus bas) : DoubleButton de l'écran UI_Offline (OfflineController) ouvre la fenêtre d'achat de ce
	-- produit ; son reçu verse Config/Offline.PaidMultiplier × les gains hors ligne en attente (OfflineService.ClaimPaid, par
	-- le chemin idempotent commun de MonetizationService). Id PROD à 0 tant que le produit n'est pas créé (au nom du groupe) :
	-- « Soon », rien vendu ; DEV : clé OfflineX2 de Config/ProductIds. Price = prix de Roblox (Cantin 11/12), écrit par le code
	-- dans DoubleButton.Content.PriceLabel.
	OfflineDouble = {
		Key = "OfflineX2",
		Id = 3747317551, -- 17/12 tard : produit PROD créé par Open Cloud
		Price = 49,
	} :: OfflineDoubleOffer,

	-- Vague 63 (L-200, L-204) : caisse exclusive de UI_RobuxShop_v2 (section Crate). Montrée seulement avec
	-- Features.RobuxCrate, des chances pour chaque case (Odds) et là où Roblox permet les objets payants au
	-- hasard (PolicyService : ArePaidRandomItemsRestricted faux) ; sinon la section est cachée. Sans Ready, ses
	-- boutons montrent « Soon » (rien n'est vendu).
	-- Prix : décision de Clément du 2026-11-16 (repris de Steal an Egg).
	-- a285 (21/11) : contenu (Items) et don codés (MonetizationService : Count tirages selon Odds, un objet par
	-- tirage dans l'inventaire, achat idempotent).
	-- a294 (21/11, Cantin) : montrée seulement si Live (calculé plus bas, avant le gel) :
	-- Features.RobuxCrate (partout, PROD comprise : false) ou Features.RobuxCrateDev dans le jeu DEV
	-- (Config/ProductIds.IsDev) ; vendue si Live et Ready, même boutique coupée (Features.RobuxShop = false) ; sans Ready, ou sans Id (0) dans ce jeu,
	-- ses boutons restent « Soon ».
	Crate = {
		-- a485 (L-351, V0 de Cantin du 25/11 en attendant Clément, L-415) : nom affiché de la caisse, en anglais, la seule
		-- valeur à changer : produit de la caisse et message de l'objet reçu (MonetizationService, « <nom>: you got … »).
		-- Le titre de la carte (Crate.Title de UI_RobuxShop_v2) est le texte de Clément, pas écrit par le code.
		DisplayName = "Exclusive Crate",
		Ready = true, -- a285 : contenu et don codés (vendue seulement avec Live : Features.RobuxCrate, RobuxCrateDev en DEV)
		Live = false, -- a294 : posé plus bas (l'interrupteur de ce jeu), ne pas l'écrire ici
		UnitPrice = 99, -- prix d'une caisse seule : OldPrice d'un lot = UnitPrice × Count (caché sans remise)
		Packs = {
			{ Count = 1, Price = 99, Id = 3744400517 },
			{ Count = 3, Price = 249, Id = 3744400534 },
			{ Count = 10, Price = 799, Id = 3744400550 },
		} :: { CratePack },
		-- Chances (en %) des cases Odd_1 à Odd_6, de la plus commune à la plus rare ; vide = pas décidées
		-- (caisse cachée : règle Roblox, chances affichées avant l'achat). Écrites telles quelles dans Odd_n.Chance.
		-- a294 (L-276) : jamais sous Épique, total 100. Cases de UI_RobuxShop_v2 : Disco Ball (Épique) 30, Golden
		-- Gramophone (Épique) 30, Golden Rocket (Légendaire) 25, Crystal Skull (Mythique) 10, Neon Jukebox (Secret) 4,
		-- Golden Planet (Divine) 1.
		-- L-985 (Cantin, 22/12 ; Features.ExclusiveCrateFive) : 5 cases, Disco Ball (Épique) 60, Golden Gramophone (Légendaire)
		-- 25, Crystal Skull 10, Neon Jukebox 4, Golden Planet 1 : mêmes totaux par rareté, plus de Golden Rocket. Odds et Items
		-- gardent toujours la même longueur.
		Odds = (if CRATE_FIVE then { 60, 25, 10, 4, 1 } else { 30, 30, 25, 10, 4, 1 }) :: { number }, -- 6 cases : validé par Cantin, 21/11
		-- a285 (21/11) : ItemId de chaque case, dans l'ordre d'Odds (Odd_1 à Odd_6 ; noms des icônes ICON_Exclusive_*
		-- de Clément, L-247 et L-252). Objets de Config/Items.Exclusives, jamais tirés d'un colis.
		Items = (if CRATE_FIVE
			then {
				"Exclusive_DiscoBall",
				"Exclusive_GoldenGramophone",
				"Exclusive_CrystalSkull",
				"Exclusive_NeonJukebox",
				"Exclusive_GoldenPlanet",
			}
			else {
				"Exclusive_DiscoBall",
				"Exclusive_GoldenGramophone",
				"Exclusive_GoldenRocket",
				"Exclusive_CrystalSkull",
				"Exclusive_NeonJukebox",
				"Exclusive_GoldenPlanet",
			}) :: { string },
		-- a285 : objets reçus même au-delà de la place de l'inventaire (Balance.Display.InventoryMax) : le joueur a
		-- payé. V0 proposé le 2026-11-21, absent du doc.
		IgnoreInventoryMax = true,
		-- a285 : clé du crochet de Studio et préfixe des clés de Config/ProductIds (Crate1, Crate3, Crate10).
		KeyPrefix = "Crate",
		-- a294 (21/11, V0 de Cantin « en attendant mieux ») : après le don, l'ouverture des colis (RevealStarted avec un
		-- plan Shared/UnboxPlan, RevealController et Reveal/Unbox chez le client) se joue devant l'acheteur pour l'objet
		-- tiré : nombre de coups (Unbox.New.ActionsByRarity) et cote finale (« 1 IN N », N = 100 / sa chance) selon sa
		-- rareté ; tout est tiré par le serveur. Un lot de plusieurs caisses joue l'objet le plus rare du lot (les
		-- autres sont nommés par leur message). L'acheteur est immobilisé et protégé (comme l'ouvreur d'un colis) jusqu'à
		-- RevealDone, ou au plus la durée la plus longue du plan (UnboxPlan.serverMaxSeconds).
		Reveal = {
			Enabled = true, -- V0 de Cantin, 21/11 ; false = objets donnés sans ouverture (comme a285)
			SafeZoneOnly = true, -- validé par Cantin, 21/11 (V0 d'a294) : hors zone safe (braquage, poursuite), pas d'ouverture
			ShopId = "ExclusiveCrate", -- V0 (a294) : ShopId du remote, aucun magasin : le colis sort devant l'acheteur
			SlotName = "Crate", -- V0 (a294)
			StartRarity = "Epic", -- V0 proposé le 2026-11-21 (a294) : rareté montrée sur le colis, la plus basse de la caisse
		},
	},

	-- Vague 63 (L-200) : UI_RobuxShop_v2. V0 proposé, absent du doc : durée (s) du défilement de List jusqu'à la
	-- section d'un onglet.
	Shop = {
		ScrollTime = 0.35,
		-- Vague 73 (a253, L-242 point 3, L-243) : rayons des cartes, des cases de la caisse et du pack de départ (tout
		-- Rays de l'écran hors Crate.Backdrop, que tourne CrateLoop) : RaysTurn degrés toutes les RaysPeriod s, leur
		-- UIGradient Fade à l'inverse. V0 proposé, absent du doc : comme les rayons de la caisse (Config/ShopFx.Crate).
		RaysTurn = -45,
		RaysPeriod = 4,
		-- Vague 73 (a253, L-247 point 1b) : la caméra de Crate.Icon.Preview (caisse 3D) se balance de ± PreviewSway
		-- degrés autour de la caisse, un aller-retour en PreviewSwayPeriod s (fiche Throw a Seed reprise par Clément).
		PreviewSway = 12,
		PreviewSwayPeriod = 3.5,
	},

	-- Cantin 18/12 (Features.RobuxGift / RobuxGiftDev ; GiftService, GiftController) : offrir une offre à un joueur du serveur.
	-- Interrupteur : Monetization.GiftsOn(), lu à chaque appel (boutons cadeau et fenêtres d'achat ; un cadeau déjà payé est
	-- toujours livré, interrupteur coupé compris).
	-- Offers / ByKey (clé de l'offre offerte) : voir GiftOffer et GIFT_PROD_IDS plus haut. Valeurs V0 proposées, absentes du doc.
	Gifts = {
		Offers = GiftOffers,
		ByKey = GiftByKey,
		-- DataStore des cadeaux payés pas encore reçus, clé « Player_<UserId du destinataire> » (+ DataService.GetDataSuffix()
		-- du jeu TEST) ; valeur : liste { Id = PurchaseId, Key, From, FromName, At }. Ne jamais renommer (cadeaux oubliés).
		StoreName = "GiftInbox",
		QueueMax = 100, -- cadeaux en attente au plus par destinataire (au-delà, le reçu attend : NotProcessedYet)
		OfferSeconds = 120, -- s : une fenêtre d'achat de cadeau à la fois par acheteur, oubliée après ce temps sans réponse
		PollSeconds = 300, -- s : relecture des cadeaux en attente d'un joueur présent (cadeau payé sur un autre serveur)
		FirstDelay = 5, -- s après le chargement du profil : première lecture (les autres services ont posé la boutique)
		Attempts = 3, -- essais d'écriture ou de lecture de la DataStore
		RetryDelay = 1, -- s entre deux essais
		SentHistory = 100, -- cadeaux envoyés gardés dans le profil de l'acheteur (PurchaseId → destinataire)
		DoneHistory = 300, -- cadeaux reçus gardés dans le profil du destinataire (jamais deux fois le même PurchaseId)
		Messages = { -- en anglais (L-036)
			Received = "%s gifted you %s!", -- au destinataire : acheteur, offre
			Sent = "Your gift %s is on its way to %s!", -- à l'acheteur : offre, destinataire
			Announce = "%s gifted %s to %s!", -- à tout le serveur : acheteur, offre, destinataire
			Self = "You can't gift yourself.",
			Gone = "This player left the server.",
			Owned = "%s already owns %s.", -- destinataire, offre
			Busy = "A gift purchase is already open.",
			NotNow = "%s can't receive %s right now.", -- destinataire, offre
			OnHold = "Your gift is on hold. It will be delivered shortly.",
		},
		-- Textes de l'écran de choix (UI_GiftPicker de Clément).
		Picker = {
			Title = "Gift %s to…", -- offre
			Owned = "Already owned",
			Empty = "No other player on this server",
		},
	},

	-- L-1002 (Cantin, 22/12 ; Features.Revenge / RevengeDev) : la victime d'un vol entre joueurs achète une copie exacte de
	-- l'objet, le voleur garde le sien (RevengeService). Remplace l'ancien « Teleport behind your thief ». Durées, tailles et
	-- textes : V0.
	Revenge = {
		Ready = REVENGE_READY,
		Offers = RevengeOffers,
		OfferSeconds = 600, -- s après le vol : au-delà, la copie ne se demande plus
		MaxThefts = 10, -- fiches de vol jamais demandées, gardées par profil (les plus anciennes partent)
		-- V0 (22/12) : fenêtres d'achat ouvertes au plus pour un même vol, donc copies au plus (un client modifié peut dire une
		-- fenêtre fermée et la payer ; chaque fenêtre permise et payée est livrée).
		MaxWindows = 3,
		SaveWait = 15, -- s : attente au plus de la sauvegarde de la fiche avant d'ouvrir la fenêtre d'achat
		-- s après l'arrivée du joueur : une demande d'une séance précédente restée sans reçu ne bloque plus une nouvelle demande
		-- (Roblox rappelle un reçu en attente à l'arrivée).
		StaleSeconds = 120,
		Messages = { -- en anglais (L-036)
			Display = "You got a copy of your %s! It's on display in your shop.",
			Inventory = "You got a copy of your %s! It's in your inventory.",
			Limit = "You already bought a copy today after a steal with this player. Come back tomorrow!",
			Busy = "A purchase is already in progress.",
			Expired = "This offer is no longer available.",
			Retry = "Couldn't open the purchase. Please try again.",
		},
	},

	-- L-817, L-905 : offres proposées selon l'endroit (ContextOfferList plus haut ; règles : ContextOfferService).
	ContextOffers = ContextOfferList,

	-- Achats de produits (9.6).
	Receipts = {
		-- V0 proposé, absent du doc : PurchaseId gardés dans Purchases du profil (les plus anciens
		-- partent au-delà) ; 100 comme l'exemple de ProfileStore. Roblox ne rappelle un reçu que tant
		-- qu'il n'est pas accepté : seuls les derniers comptent. a275 (audit a272 F5, V0 proposé, Cantin, 23/11) :
		-- 500 (avant 100), pour qu'un reçu rappelé tard ne soit jamais redonné si des produits bon marché arrivent ;
		-- une entrée pèse environ 50 octets : 25 Ko au plus, et seulement après 500 achats Robux.
		History = 500,
		-- V0 proposé, absent du doc : attente (s) du profil d'un joueur qui vient d'arriver avant de
		-- répondre NotProcessedYet (Roblox rappelle le reçu plus tard).
		ProfileWait = 30,
		-- 29/11 (don raté), V0 proposés, absents du doc : un don qui lève une erreur (ex. AddCash refusé) est gardé dans
		-- PendingGrants du profil et redonné PendingFirstDelay s après le chargement du profil (les autres services ont
		-- posé la boutique : le revenu d'un pack d'argent est le bon), puis toutes les PendingRetry s tant que le joueur
		-- est là ; au plus PendingMaxTries essais ratés, le premier (celui du reçu) compris ; au-delà, l'entrée reste
		-- (à compenser à la main, un avertissement à chaque chargement).
		PendingFirstDelay = 5,
		PendingRetry = 60,
		PendingMaxTries = 5,
	},

	-- V0 proposé, absent du doc : lecture de la possession des gamepasses à l'arrivée
	-- (UserOwnsGamePassAsync) : Attempts essais espacés de RetryDelay s, puis un nouvel essai toutes
	-- les SlowRetry s tant que Roblox ne répond pas.
	PassCheck = {
		Attempts = 3,
		RetryDelay = 2,
		SlowRetry = 60,
	},

	-- Bonus des abonnés Roblox Premium (règles Roblox de 4.2) : +10 % de revenus.
	Premium = {
		IncomeBonus = 0.1,
	},

	-- Boost ×2 argent (pack de départ ; plus tard les récompenses, 3.3) : double les revenus, compté
	-- seulement pendant le jeu ; un 2e boost prolonge le premier au lieu de le doubler (proposition V0
	-- de la section 3.3, reprise telle quelle).
	CashBoost = {
		Multiplier = 2,
	},

	-- Pack de départ (4.2) : « Offre unique la 1re heure : ×2 argent 1 h + Marteau + 50 000 $ ».
	StarterPack = {
		Window = 3600, -- 1re heure, comptée en temps de jeu (Lifetime.PlaySeconds + session : V0, le doc ne précise pas)
		BoostSeconds = 3600, -- ×2 argent 1 h
		Tool = "Hammer", -- Config/Tools
		Cash = 2_600, -- V0 proposé (Cantin, 20/11), avant : 50_000 (vague 76 : revenus remis à l'échelle ; texte Effect du produit suivi)
		-- Vague 73 (a253, L-242 point 3) : ancien prix (Robux) écrit dans Featured.OldPrice ; la remise de
		-- Featured.DiscountTag.DiscountLabel (« 75% OFF ») en est tirée avec le prix affiché. V0 proposé, absent du doc,
		-- à valider par Clément ; nil (ou pas plus cher que le prix) = ni ancien prix ni étiquette.
		-- a485 (L-351, rapport monetisation 6.3) : nil (avant 399, « 75% OFF ») : le pack n'a jamais été vendu 399 et Roblox
		-- interdit les remises qui ne sont pas réelles. Ne remettre un ancien prix que pour une vraie baisse de prix.
		OldPrice = nil :: number?,
	},

	-- Packs d'argent (4.2) : V0 proposé, absent du doc : au moins 50 $ par minute, la proposition V0
	-- des récompenses « X min de revenus » (3.3), pour qu'un joueur sans revenu reçoive quelque chose.
	CashPacks = {
		MinPerMinute = 50,
	},
	-- Décision n° 4 de Cantin (13/12, Features.RewardIncomeNoTemp) : attribut du Player posé par le serveur (MonetizationService,
	-- chaque seconde) : le revenu par seconde des gains en « minutes de revenus » (packs d'argent, récompenses), celui du HUD
	-- sans les multiplicateurs temporaires ; absent coupé. Lu par RobuxShopController et RewardsController à la place d'Income.
	RewardIncomeAttribute = "RewardIncome",

	-- Ouvrir maintenant (4.2) : V0 proposé, absent du doc : pas proposé sous 10 s d'attente restante
	-- (le colis serait prêt avant la fin de l'achat).
	OpenNow = {
		MinRemaining = 10,
		-- Cantin 18/12 (Features.OpenNowPriceSync) : secondes de tolérance du serveur au passage d'un palier à l'autre
		-- (heure serveur estimée par le client, rafraîchissement de l'étiquette) ; LockedSkipTierOffered.
		SyncMargin = 1,
	},

	-- Vague 72 (a247, L-216 point 8) : chance du serveur (produits ServerLuck2, 4 et 8 ; MonetizationService).
	-- Effet : la chance tirée à l'ouverture de chaque colis de rayon, pour tous les joueurs du serveur, est
	-- multipliée par Luck (StoreHeistService lit l'attribut Attribute du Workspace ; absent = 1), en plus des
	-- événements live. Cumul (V0 proposé) : chaque achat est une tranche (facteur, durée) mise en file ; seule la
	-- tranche au plus fort facteur tourne (la plus ancienne à facteur égal), les autres attendent sans perdre de
	-- temps : un ×2 acheté pendant un ×8 commence à la fin du ×8 ; deux ×4 font 1 h de ×4 (a476 : 30 min chacun). La file
	-- reste au serveur tant qu'il vit, même quand l'acheteur part (elle a été donnée à tout le serveur).
	-- Arrêt du serveur : 09/12 (Cantin, Features.ServerLuckKeep / ServerLuckKeepDev, réglages Keep plus bas) : le temps
	-- pas encore joué de chaque tranche (reste de celle qui tourne, tranches en file) est rendu à son acheteur, présent ou
	-- parti, et remis en file à son prochain chargement de profil, une seule fois. Interrupteur coupé : comme avant, un
	-- serveur qui s'arrête perd la file (l'achat reste noté, comme tout produit). Plantage du serveur (aucun BindToClose) :
	-- la file est perdue dans les deux cas.
	-- Attributs du Workspace (lus par le client) : Attribute (facteur en cours, absent sans chance), EndsAtAttribute
	-- (heure du serveur où ce facteur finit, tranches de même facteur comprises), ByAttribute (nom de l'acheteur).
	ServerLuck = {
		Enabled = SERVER_LUCK,
		Attribute = "ServerLuck",
		EndsAtAttribute = "ServerLuckEndsAt",
		ByAttribute = "ServerLuckBy",
		-- 01/12 (L-583) : plus fort facteur des tranches en attente derrière le facteur qui tourne (les tranches de même
		-- facteur que lui le prolongent et n'y comptent pas) ; absent : aucune. Lu par ChanceDetails.ServerLuckQueue.
		QueuedMaxAttribute = "ServerLuckQueuedMax",
		AnnounceKind = "Announce", -- Notify à tous, comme l'annonce d'un objet Légendaire (Config/Unbox.AnnounceKind)
		-- Textes V0 (anglais) : acheteur, « ×8 », durée ; Queued ajoute le facteur en cours.
		Messages = {
			Started = "%s gave the whole server %s LUCK for %s!",
			Queued = "%s gave the server %s LUCK for %s! Starts after the current one.",
			-- 09/12 (ServerLuckKeep) : tranche rendue après l'arrêt d'un serveur, remise en file à l'arrivée de son
			-- acheteur (acheteur, « ×8 », durée arrondie à la minute au-dessus). V0.
			Resumed = "%s's %s LUCK resumed for %s!",
		},
		-- 09/12 (Features.ServerLuckKeep / ServerLuckKeepDev ; Shared/ServerLuckKeep, MonetizationService). Valeurs V0
		-- proposées, absentes du doc.
		Keep = {
			-- DataStore des crédits, clé « Player_<UserId> » (+ DataService.GetDataSuffix() du jeu TEST) ; valeur : liste
			-- { F = facteur, S = secondes }, une entrée par facteur. Ne jamais renommer (un autre nom = crédits oubliés).
			StoreName = "ServerLuckCredit",
			MinSeconds = 10, -- reste plus court (par acheteur et par facteur) : pas rendu
			MaxSeconds = 7 * 24 * 3600, -- borne d'une entrée relue (valeur abîmée)
			CloseBudget = 25, -- s : au plus ce temps dans BindToClose (Roblox en laisse 30), en parallèle de ProfileStore
			Attempts = 3, -- essais d'écriture ou de lecture
			RetryDelay = 1, -- s entre deux essais
		},
		-- a285 (21/11, L-240 point 3) : la chance en cours dans UI_EventBanner (Banner.Card.Title, Effect, Timer),
		-- quand aucun événement live n'y est déjà (EventBannerController). Textes de L-240 (« SERVER LUCK ×2 »,
		-- « Rarer boxes for everyone », « 14:59 ») ; %s = le facteur (« ×2 »).
		Banner = {
			Title = "SERVER LUCK %s",
			Effect = if LUCK_P3_TEXTS then "Rarer boxes, more mutations for everyone" else "Rarer boxes for everyone",
		},
		-- L-731 (Clément et Cantin, 10/12 ; Features.ServerLuckStairs / ServerLuckStairsDev, Shared/ServerLuckStairs) : achat en
		-- escalier. Needs : facteur qui doit TOURNER sur le serveur pour acheter l'offre (règle de L-731). Textes et gris : V0.
		Stairs = {
			Needs = { ServerLuck4 = 2, ServerLuck8 = 4 },
			LockedText = "Needs ×%d", -- à la place du prix d'une carte verrouillée (%d = facteur qui doit tourner)
			Refused = "×%d Server Luck must be active first!", -- Notify du serveur quand il refuse la demande
			LockedColor = Color3.fromRGB(120, 120, 120), -- CardColor d'une carte verrouillée (RobuxShopController.paintCard)
		},
	},
}

-- L-950 (Features.RobuxCatalogL950) : Server Cash et Server Speed s'achètent en escalier comme Server Luck (×4 quand un ×2 au
-- moins de la même famille tourne, ×8 quand un ×4 au moins tourne ; Shared/ServerLuckStairs, par clé d'offre).
if L950 then
	local needs: { [string]: number } = Monetization.ServerLuck.Stairs.Needs :: any
	needs.ServerCash4 = 2
	needs.ServerCash8 = 4
	needs.ServerSpeed4 = 2
	needs.ServerSpeed8 = 4
end

-- a285 (21/11, L-067) : Ids du jeu en cours (DEV ou PROD, Config/ProductIds), posés avant le gel.
for _, pass in Passes do
	pass.Id = ProductIds.Pick(pass.Key, pass.Id)
end
local shieldOnSale = false -- L-981 : une durée du bouclier de base au moins est en vente dans ce jeu
for _, product in Products do
	product.Id = ProductIds.Pick(product.Key, product.Id)
	if product.ShieldSeconds ~= nil and product.Id == 0 then
		product.Ready = false -- L-981 : bouclier de base pas encore créé dans ce jeu : ni carte, ni « Soon », ni achat
	end
	shieldOnSale = shieldOnSale or (product.ShieldSeconds ~= nil and product.Ready)
	if product.Tiers then
		for index, tier in product.Tiers do
			tier.Id = ProductIds.Pick(`{product.Key}{index}`, tier.Id)
		end
	end
	if product.RetiredTiers then -- a485 : par leur numéro d'origine (OpenNow3, OpenNow4)
		for index, tier in product.RetiredTiers do
			tier.Id = ProductIds.Pick(`{product.Key}{index}`, tier.Id)
		end
	end
end
for _, pack in Monetization.Crate.Packs do
	pack.Id = ProductIds.Pick(`{Monetization.Crate.KeyPrefix}{pack.Count}`, pack.Id)
end
for _, offer in ItemRobuxOffers do -- L-440 : clé Weapon<Id> ou Trail<Id> de Config/ProductIds
	offer.Id = ProductIds.Pick(offer.Key, offer.Id)
end
for _, offer in BubbleOffers do -- 12/12 : clé Bubble<N> de Config/ProductIds
	offer.Id = ProductIds.Pick(offer.Key, offer.Id)
end
for index, tier in Monetization.LevelSkip.Tiers do -- L-467 : clé LevelSkip<n> de Config/ProductIds
	tier.Id = ProductIds.Pick(`{Monetization.LevelSkip.Key}{index}`, tier.Id)
end
Monetization.OfflineDouble.Id = ProductIds.Pick(Monetization.OfflineDouble.Key, Monetization.OfflineDouble.Id) -- Cantin 17/12
-- Cantin (07/12 : « laisse le ×3 Luck en attente de décision explicite » ; Features.Luck3OnHold) :
-- la dose ×3 Luck reste montrée (Ready = LUCK_V2) mais pas vendue : son Id est lu 0 dans ce jeu, comme
-- une offre pas encore créée (« Soon » en permanence, aucune fenêtre d'achat, aucun reçu accepté : MonetizationService
-- ne l'indexe pas). Coupé (le fichier, partout) : rien ne change. Le crochet de test de Studio (MonetizationTest
-- « <joueur> Luck3 ») ne passe pas par l'Id : il reste utilisable (T-366).
if LUCK3_ON_HOLD then
	ProductByKey.Luck3.Id = 0
end
-- a294 (21/11, Cantin) : caisse allumée partout avec Features.RobuxCrate, sinon dans le jeu DEV seulement avec
-- Features.RobuxCrateDev (montrée ; vendue avec Ready aussi : don codé).
Monetization.Crate.Live = Features.RobuxCrate == true
	or ((Features :: any).RobuxCrateDev == true and ProductIds.IsDev == true)

-- Palier d'« Ouvrir maintenant » pour un colis qui attend encore `remaining` secondes : le plus petit
-- palier dont Skip couvre l'attente (le dernier au-delà) ; nil sous OpenNow.MinRemaining (pas proposé).
function Monetization.OpenNowTier(remaining: number): OpenNowTier?
	local tiers = ProductByKey.OpenNow.Tiers
	if tiers == nil or type(remaining) ~= "number" or remaining ~= remaining or remaining <= Monetization.OpenNow.MinRemaining then
		return nil
	end
	for _, tier in tiers do
		if tier.Skip >= remaining then
			return tier
		end
	end
	return tiers[#tiers]
end

-- Chef code (07/12) : les achats Robux sont-ils fermés MAINTENANT sur ce serveur ou ce client, et pourquoi
-- (Config/ProductIds.PurchasesBlocked) ? Comme PurchasesDisabled, plus le client du jeu DEV publié qui n'a pas encore
-- reçu l'état du serveur, ou qui a reçu en retard une coupure des achats (Features.DevPublishedPurchases).
-- À lire à chaque clic d'achat et à
-- chaque mise à jour d'un prix côté client (RobuxShopController, HudMenuController, ExclusiveShowcaseController), jamais
-- gardé dans une variable. Sans Config/ProductIds (bancs) ou avant cette fonction : PurchasesDisabled.
function Monetization.PurchasesBlocked(): (boolean, string?)
	local blocked = ProductIds.PurchasesBlocked
	if blocked ~= nil then
		return blocked()
	end
	return ProductIds.PurchasesDisabled == true, nil
end

-- L-821 (13/12, V0 du chef) : le tuto est-il en cours pour ce joueur (attribut TutorialStep différent de 0 et de nil, posé
-- par TutorialService) ET Features.TutorialNoPaidOffers (partout) ou TutorialNoPaidOffersDev (jeu DEV, TEST, LAB) allumé ?
-- Vrai : aucune offre payante montrée ni surgissant (bulles payantes du tapis, boutons ×2 Speed et ×N, boosts du HUD).
-- Elles reviennent seules à la fin du tuto. Ne touche à aucun achat demandé par le joueur lui-même (boutique Robux du menu).
-- Lu à chaque appel (surcharges sans republier). Coupé : toujours faux, comme avant.
function Monetization.TutorialNoPaidOffersAt(step: any): boolean
	return switchOn("TutorialNoPaidOffers") and step ~= nil and step ~= 0
end

function Monetization.TutorialNoPaidOffers(player: Instance?): boolean
	if player == nil then
		return false
	end
	return Monetization.TutorialNoPaidOffersAt(player:GetAttribute("TutorialStep"))
end

-- a520 (L-410) : E sur son objet encore sous antivol propose-t-il Open Now ? Features.OpenNowOnLocked (partout) ou
-- OpenNowOnLockedDev (jeu DEV et TEST), lus à chaque appel (surcharges sans republier, Shared/LiveFeatures).
function Monetization.OpenNowOnLocked(): boolean
	local features = Features :: any
	return features.OpenNowOnLocked == true or (features.OpenNowOnLockedDev == true and ProductIds.IsDev == true)
end

-- Cantin, 11/12 : la carte Open Now de la boutique Robux est-elle cachée ? Features.OpenNowShopHidden (partout) ou
-- OpenNowShopHiddenDev (jeu DEV et TEST). L'offre sur l'objet verrouillé (OpenNowOnLocked) n'en dépend pas.
function Monetization.OpenNowShopHidden(): boolean
	local features = Features :: any
	return features.OpenNowShopHidden == true or (features.OpenNowShopHiddenDev == true and ProductIds.IsDev == true)
end

-- L-984 (Clément 22/12) : l'offre `key` est-elle une offre de serveur retirée (Server Luck, Server Cash, Server Speed) ?
-- Features.ServerOffersHidden (partout) ou ServerOffersHiddenDev (jeu DEV, TEST, LAB), lus à chaque appel. Ne décide que de la
-- proposition (carte, chances, fenêtre d'achat) : Ready ne change pas, un reçu payé est toujours livré.
function Monetization.ServerOfferHidden(key: string): boolean
	local features = Features :: any
	if features.ServerOffersHidden ~= true and not (features.ServerOffersHiddenDev == true and ProductIds.IsDev == true) then
		return false
	end
	local product = ProductByKey[key]
	return product ~= nil and (product.Luck ~= nil or product.Server ~= nil)
end

-- L-981 (Clément 23/12) : l'offre `key` est-elle retirée de la boutique ? Une offre de serveur retirée, ou Lock 10 min quand le
-- bouclier de base est en vente. Ne décide que de la proposition, comme ServerOfferHidden : un reçu payé est toujours livré.
function Monetization.OfferHidden(key: string): boolean
	return Monetization.ServerOfferHidden(key) or (key == "Lock10" and shieldOnSale)
end

-- a520 (L-410) : le palier d'Open Now que E propose pour un objet qui attend encore `remaining` s, ou nil (rien de
-- proposé) : boutique Robux allumée (Features.RobuxShop), OpenNowOnLocked, achats permis sur ce serveur (pas le jeu
-- TEST), Open Now codé (Ready) et un palier créé (Id ≠ 0) au-delà de OpenNow.MinRemaining. Même règle côté client
-- (invite) et serveur (fenêtre d'achat, MonetizationService), qui seul décide. 07/12 : « achats permis » lu par
-- PurchasesBlocked() (côté serveur : PurchasesDisabled, comme avant ; côté client : aussi sans l'état du serveur).
-- 23/12 (L-821, Features.TutorialNoPaidOffers) : `player` dans son tuto : rien de proposé (le cadeau du tuto attend 3 min au sol).
function Monetization.LockedSkipTier(remaining: number, player: Instance?): OpenNowTier?
	if player ~= nil and Monetization.TutorialNoPaidOffers(player) then
		return nil
	end
	if (Features :: any).RobuxShop ~= true or not Monetization.OpenNowOnLocked() or (Monetization.PurchasesBlocked()) then
		return nil
	end
	local product = ProductByKey.OpenNow
	if product == nil or not product.Ready then
		return nil
	end
	local tier = Monetization.OpenNowTier(remaining)
	return if tier and tier.Id ~= 0 then tier else nil
end

-- Cantin 18/12 : Features.OpenNowPriceSync (partout) ou OpenNowPriceSyncDev (jeu DEV, TEST, LAB), lus à chaque appel.
function Monetization.OpenNowPriceSyncOn(): boolean
	local features = Features :: any
	return features.OpenNowPriceSync == true or (features.OpenNowPriceSyncDev == true and ProductIds.IsDev == true)
end

-- Cantin 18/12 : le palier que la fenêtre d'achat ouvre (serveur) pour un objet qui attend encore `remaining` s. Allumé
-- (OpenNowPriceSyncOn) : le moins cher des paliers de `remaining` et de `remaining - OpenNow.SyncMargin`, pour qu'un client
-- dont l'heure serveur estimée avance un peu (étiquette déjà passée au palier d'en dessous) ne paie jamais plus que
-- l'étiquette ; coupé : LockedSkipTier(remaining), comme avant.
function Monetization.LockedSkipTierOffered(remaining: number, player: Instance?): OpenNowTier?
	local tier = Monetization.LockedSkipTier(remaining, player)
	if tier == nil or not Monetization.OpenNowPriceSyncOn() then
		return tier
	end
	local early = Monetization.LockedSkipTier(remaining - Monetization.OpenNow.SyncMargin)
	return if early and early.Price < tier.Price then early else tier
end

-- Cantin 17/12 : ×2 des gains hors ligne allumé ? Features.OfflineX2 (partout) ou OfflineX2Dev (jeu DEV, TEST, LAB), lus à
-- chaque appel (surcharges sans republier, Shared/LiveFeatures).
function Monetization.OfflineDoubleOn(): boolean
	local features = Features :: any
	return features.OfflineX2 == true or (features.OfflineX2Dev == true and ProductIds.IsDev == true)
end

-- Cantin 17/12 : le produit ×2 proposé par DoubleButton, ou nil (« Soon », comme avant) : boutique Robux allumée
-- (Features.RobuxShop), interrupteur allumé, achats permis (PurchasesBlocked : jeu TEST, DEV publié coupé, client sans l'état
-- du serveur) et produit créé (Id ≠ 0). Affichage et fenêtre d'achat côté client ; le serveur ne livre qu'au reçu.
function Monetization.OfflineDoubleOffer(): OfflineDoubleOffer?
	if (Features :: any).RobuxShop ~= true or not Monetization.OfflineDoubleOn() or (Monetization.PurchasesBlocked()) then
		return nil
	end
	local offer = Monetization.OfflineDouble
	return if offer.Id ~= 0 then offer else nil
end

-- L-467 partie 1 : « +1 LEVEL » du tapis allumé ? Features.TreadmillLevelRobux (partout) ou TreadmillLevelRobuxDev (jeu DEV,
-- TEST, LAB), lus à chaque appel (surcharges sans republier, Shared/LiveFeatures).
function Monetization.LevelSkipOn(): boolean
	local features = Features :: any
	return features.TreadmillLevelRobux == true or (features.TreadmillLevelRobuxDev == true and ProductIds.IsDev == true)
end

-- L-467 partie 1 : numéro et palier du « +1 LEVEL » pour un tapis au niveau ENREGISTRÉ `level` (0 au départ ; l'achat est le
-- (level + 1)-ième) ; nil si `level` est illisible. Ne regarde ni le niveau max, ni l'Id, ni l'interrupteur.
function Monetization.LevelSkipTierFor(level: number): (number?, LevelSkipTier?)
	if type(level) ~= "number" or level ~= level or level < 0 or level == math.huge then
		return nil, nil
	end
	local tiers = Monetization.LevelSkip.Tiers
	local step = math.floor(level) + 1
	for index, tier in tiers do
		if step <= tier.UpTo then
			return index, tier
		end
	end
	return #tiers, tiers[#tiers]
end

-- L-467 partie 1 : le palier proposé pour ce niveau enregistré, ou nil (rien de proposé) : boutique Robux allumée
-- (Features.RobuxShop : sinon le remote n'est pas écouté), interrupteur allumé, achats permis (PurchasesBlocked : jeu TEST,
-- DEV publié coupé, client sans l'état du serveur) et produit du palier créé (Id ≠ 0). Même règle côté client (bouton) et
-- serveur (fenêtre d'achat, MonetizationService), qui seul décide. Niveau max et tuto : vus par l'appelant.
function Monetization.LevelSkipOffer(level: number): (number?, LevelSkipTier?)
	if (Features :: any).RobuxShop ~= true or not Monetization.LevelSkipOn() or (Monetization.PurchasesBlocked()) then
		return nil, nil
	end
	local index, tier = Monetization.LevelSkipTierFor(level)
	if tier == nil or tier.Id == 0 then
		return nil, nil
	end
	return index, tier
end

-- a485 (L-351 question 2) : multiplicateur des gains du tapis venu des gamepasses ×2 Training (×4 Training) et ×2 Speed,
-- `owns(clé)` disant s'il est possédé. TrainingLadder : le plus fort des deux (×4 avec ×4 Training, ×2 avec ×2 Speed
-- seul) ; sinon leur produit, comme avant (×4 avec les deux). 1 sans gamepass. Même calcul côté serveur
-- (MonetizationService, TrainingService.GetGainMultiplier) et client (HudMenuController, pastille TrainingBoost).
-- L-547 (Features.TrainingTiers) : toute l'échelle (TrainingTiers.Ladder), le plus haut palier possédé seul ; L-644
-- (Clément, 07/12) : rien ne se multiplie entre les marches (×64 et ×2 Speed possédés : ×64 ; ×4 et ×2 : ×4).
local TRAINING_PASSES: { string } = { "DoubleTraining", "DoubleSpeed" }
local TRAINING_TIER_KEYS: { string } = {}
for _, step in TRAINING_LADDER do
	table.insert(TRAINING_TIER_KEYS, step.Key)
end
-- Décision n° 13 (Features.PaidEffectKept) : TrainingTiers coupé (paliers plus vendus), un palier ×8 à ×64 possédé garde son
-- effet (×N, le plus haut l'emporte sur le calcul d'avant) ; ×2 Speed et ×2 / ×4 Training comptent comme avant.
function Monetization.TrainingMultiplier(owns: (key: string) -> boolean): number
	local result = 1
	local keys: { string } = if TRAINING_TIERS then TRAINING_TIER_KEYS else TRAINING_PASSES
	for _, key in keys do
		if owns(key) then
			local pass = PassByKey[key]
			local value = if pass then pass.Multiplier else nil
			local factor = if type(value) == "number" and value == value and value > 0 and value < math.huge then value else 1
			result = if Monetization.TrainingLadder then math.max(result, factor) else result * factor
		end
	end
	if PAID_EFFECT_KEPT and not TRAINING_TIERS then
		for _, key in TRAINING_TIER_KEYS do
			if table.find(TRAINING_PASSES, key) == nil and owns(key) then
				local pass = PassByKey[key]
				local value = if pass then pass.Multiplier else nil
				result = math.max(result, if type(value) == "number" and value == value and value > 0 and value < math.huge then value else 1)
			end
		end
	end
	return result
end

-- L-547 (Features.TrainingTiers) : clé du gamepass de la carte Training de la boutique Robux, `owns(clé)` disant s'il est
-- possédé : le palier juste au-dessus du plus haut possédé (achat hors jeu compris), ou le dernier (×64, « Owned ») s'il
-- est possédé ; ×2 sans aucun palier. nil avec l'interrupteur coupé (toutes les cartes, comme avant).
function Monetization.TrainingCardKey(owns: (key: string) -> boolean): string?
	if not TRAINING_TIERS then
		return nil
	end
	local highest = 0
	for index, key in TRAINING_TIER_KEYS do
		if owns(key) then
			highest = index
		end
	end
	return TRAINING_TIER_KEYS[math.min(highest + 1, #TRAINING_TIER_KEYS)]
end

-- L-547 : `key` est-il un palier de l'échelle de l'entraînement (Features.TrainingTiers allumé) ?
function Monetization.IsTrainingTier(key: string): boolean
	return TRAINING_TIERS and table.find(TRAINING_TIER_KEYS, key) ~= nil
end

-- L-807 (Features.CashTiers) : multiplicateur des revenus venu des gamepasses d'argent, `owns(clé)` disant s'il est possédé.
-- Allumé : le plus haut palier possédé de l'échelle ×2 → ×16 Cash, seul (×16 et ×2 possédés : ×16) ; coupé : ×2 Cash seul,
-- comme avant (un palier ×4 à ×16 possédé ne compte pas). 1 sans gamepass. Même calcul côté serveur (MonetizationService,
-- DisplayService.GetIncomeMultiplier) et client (HudMenuController, pastille CashBoost). Le boost ×2 argent temporaire se
-- multiplie par-dessus, comme avant (MonetizationService.incomeMultiplier).
local CASH_TIER_KEYS: { string } = {}
for _, step in CASH_LADDER do
	table.insert(CASH_TIER_KEYS, step.Key)
end
-- Décision n° 13 (Features.PaidEffectKept) : CashTiers coupé (paliers plus vendus), un palier ×4 à ×16 possédé garde son
-- effet : toute l'échelle compte, le plus haut seul (×2 Cash seul possédé : ×2, comme avant).
-- L-950 (relecture du 17/12) : un palier ×32 ou ×64 possédé compte dès que l'échelle compte, RobuxCatalogL950 allumé ou non
-- (CASH_PAID_KEYS : toute l'échelle jusqu'à ×64) : l'interrupteur ne décide que de la vente et des cartes ; recoupé après une
-- vente, un joueur qui a payé le ×64 ne retombe jamais à ×16. Sans Id, ces deux paliers ne peuvent pas être possédés.
local CASH_PAID_KEYS: { string } = table.clone(CASH_TIER_KEYS)
if not L950 then
	for _, step in CASH_LADDER_L950 do
		table.insert(CASH_PAID_KEYS, step.Key)
	end
end
function Monetization.CashMultiplier(owns: (key: string) -> boolean): number
	local result = 1
	local keys: { string } = if CASH_TIERS or PAID_EFFECT_KEPT then CASH_PAID_KEYS else { "DoubleCash" }
	for _, key in keys do
		if owns(key) then
			local pass = PassByKey[key]
			local value = if pass then pass.Multiplier else nil
			local factor = if type(value) == "number" and value == value and value > 0 and value < math.huge then value else 1
			result = math.max(result, factor)
		end
	end
	return result
end

-- L-807 (Features.CashTiers) : clé du gamepass de la carte Cash de la boutique Robux : le palier juste au-dessus du plus
-- haut possédé, ou le dernier (×16, « Owned ») s'il est possédé ; ×2 sans aucun palier. nil coupé (cartes comme avant).
function Monetization.CashCardKey(owns: (key: string) -> boolean): string?
	if not CASH_TIERS then
		return nil
	end
	local highest = 0
	for index, key in CASH_TIER_KEYS do
		if owns(key) then
			highest = index
		end
	end
	return CASH_TIER_KEYS[math.min(highest + 1, #CASH_TIER_KEYS)]
end

-- L-807 : `key` est-il un palier de l'échelle de l'argent (Features.CashTiers allumé) ?
function Monetization.IsCashTier(key: string): boolean
	return CASH_TIERS and table.find(CASH_TIER_KEYS, key) ~= nil
end

-- L-1035 (Features.LuckLadder) : ×N de Luck permanente d'un joueur, `owns(clé)` disant s'il possède un gamepass : le plus haut palier
-- possédé, seul ; 1 sans palier. Vente coupée, un palier payé compte toujours (décision n° 13, PaidEffectKept), comme CashMultiplier ;
-- les deux coupés : la ×2 Luck seule, comme avant. Lu des deux côtés par Shared/OpenLuck.PassFactorOf.
function Monetization.LuckMultiplier(owns: (key: string) -> boolean): number
	local result = 1
	for _, step in LUCK_LADDER do
		if (LUCK_TIERS or PAID_EFFECT_KEPT or step.Key == "DoubleLuck") and owns(step.Key) then
			result = math.max(result, step.Multiplier)
		end
	end
	return result
end

-- L-1035 : clé du gamepass de la carte Luck de la boutique Robux : le palier juste au-dessus du plus haut possédé, ou le dernier
-- (×64, « MAX ») s'il est possédé ; ×2 sans aucun palier. nil coupé (la ×2 Luck, comme avant).
function Monetization.LuckCardKey(owns: (key: string) -> boolean): string?
	if not LUCK_TIERS then
		return nil
	end
	local highest = 0
	for index, step in LUCK_LADDER do
		if owns(step.Key) then
			highest = index
		end
	end
	return LUCK_LADDER[math.min(highest + 1, #LUCK_LADDER)].Key
end

-- L-1035 : `key` est-il un palier de l'échelle de la Luck (Features.LuckLadder allumé) ?
function Monetization.IsLuckTier(key: string): boolean
	return LUCK_TIERS and Monetization.IsLuckPass(key)
end

-- L-1035 : `key` est-il un gamepass de Luck permanente (×2 à ×64), interrupteur allumé ou non ? Il change des chances d'objets
-- payants au hasard : vue Odds, et jamais vendu à un compte que la règle Roblox restreint.
function Monetization.IsLuckPass(key: string): boolean
	local pass = PassByKey[key]
	return pass ~= nil and pass.LuckFactor ~= nil
end

-- L-807 (Features.SpeedPacks ; ECO-001 section 4) : Speed d'un pack de `minutes` minutes pour un gain de `gainPerSecond`
-- Speed par seconde de tapis (niveau du tapis × gamepasses Speed) : gain × 60 × minutes, en Speed entière ; 0 pour un gain
-- illisible (le serveur refuse alors le don, le reçu reste à Roblox).
function Monetization.SpeedPackAmount(gainPerSecond: number, minutes: number): number
	local gain = if type(gainPerSecond) == "number" and gainPerSecond == gainPerSecond and gainPerSecond > 0 and gainPerSecond < math.huge
		then gainPerSecond
		else 0
	local span = if type(minutes) == "number" and minutes == minutes and minutes > 0 and minutes < math.huge then minutes else 0
	return math.floor(gain * 60 * span)
end

-- Argent d'un pack de `minutes` minutes pour un revenu de `incomePerSecond` $/s (celui du HUD, bonus
-- compris) : au moins CashPacks.MinPerMinute $ par minute, en dollars entiers.
function Monetization.CashPackAmount(incomePerSecond: number, minutes: number): number
	local income = if type(incomePerSecond) == "number" and incomePerSecond == incomePerSecond and incomePerSecond > 0 and incomePerSecond < math.huge
		then incomePerSecond
		else 0
	return math.floor(math.max(income * 60 * minutes, Monetization.CashPacks.MinPerMinute * minutes))
end

-- Cantin 18/12 : cadeaux allumés ? Features.RobuxGift (partout) ou RobuxGiftDev (jeu DEV, TEST, LAB), lus à chaque appel
-- (surcharges sans republier, Shared/LiveFeatures).
function Monetization.GiftsOn(): boolean
	local features = Features :: any
	return features.RobuxGift == true or (features.RobuxGiftDev == true and ProductIds.IsDev == true)
end

-- Cantin 18/12 : gamepasses proposés en cadeau ? Features.RobuxGiftPasses (partout) ou RobuxGiftPassesDev (jeu DEV, TEST,
-- LAB), lus à chaque appel. Ne décide que de la proposition (bouton, fenêtre d'achat) : un cadeau payé est toujours livré.
function Monetization.GiftPassesOn(): boolean
	local features = Features :: any
	return features.RobuxGiftPasses == true or (features.RobuxGiftPassesDev == true and ProductIds.IsDev == true)
end

-- Cantin 18/12 : gamepasses des échelles à paliers (×N Cash, ×N Speed) proposés en cadeau ? Features.RobuxGiftTiers (partout)
-- ou RobuxGiftTiersDev (jeu DEV, TEST, LAB), lus à chaque appel. Comme GiftPassesOn : ne décide que de la proposition.
function Monetization.GiftTiersOn(): boolean
	local features = Features :: any
	return features.RobuxGiftTiers == true or (features.RobuxGiftTiersDev == true and ProductIds.IsDev == true)
end

-- Cantin 18/12 : l'offre `offer` est-elle proposée en cadeau par les interrupteurs (gamepass : RobuxGiftPasses ; palier d'une
-- échelle : RobuxGiftTiers en plus) ? La même règle pour le bouton (GiftOfferFor) et la demande (GiftService).
-- L-981 : jamais une offre retirée de la boutique (OfferHidden).
function Monetization.GiftProposed(offer: GiftOffer): boolean
	if Monetization.OfferHidden(offer.Key) or (offer.Kind == "Pass" and not Monetization.GiftPassesOn()) then
		return false
	end
	return not offer.Ladder or Monetization.GiftTiersOn()
end

-- Cantin 18/12 : l'offre `key` peut-elle être offerte maintenant ? Son GiftOffer, ou nil : boutique Robux coupée, interrupteur
-- coupé (RobuxGift ; pour un gamepass, RobuxGiftPasses aussi ; pour un palier d'échelle, RobuxGiftTiers aussi), achats fermés (jeu TEST, DEV publié coupé, client sans l'état
-- du serveur), offre pas offrable ou produit cadeau pas créé (Id à 0). Bouton cadeau côté client et demande côté serveur
-- lisent la même règle ; le serveur revérifie tout le reste.
function Monetization.GiftOfferFor(key: string): GiftOffer?
	if (Features :: any).RobuxShop ~= true or not Monetization.GiftsOn() or (Monetization.PurchasesBlocked()) then
		return nil
	end
	local offer = Monetization.Gifts.ByKey[key]
	if offer == nil or offer.Id == 0 or not Monetization.GiftProposed(offer) then
		return nil
	end
	return offer
end

-- Cantin 18/12 (cadeaux) : le gamepass `key` n'apporterait rien à un joueur dont `owns(clé)` dit la possession : il l'a
-- déjà, ou il possède un palier plus haut de la même échelle quand le plus haut palier compte seul (×N Cash, ×N Speed).
-- Même règle côté serveur (GiftService, refus avant la fenêtre d'achat) et client (liste des joueurs, « Already owned »).
function Monetization.GiftCovered(key: string, owns: (key: string) -> boolean): boolean
	return Monetization.GiftCoveredBy(key, owns) ~= nil
end

-- La clé du gamepass possédé qui rend `key` inutile : `key` lui-même, sinon le plus haut palier possédé au-dessus de lui dans
-- son échelle ; nil si rien ne le couvre (pour le message « <Nom> already owns <ce qu'il possède vraiment> »).
function Monetization.GiftCoveredBy(key: string, owns: (key: string) -> boolean): string?
	if owns(key) then
		return key
	end
	local ladders: { { { Key: PassKey, Multiplier: number } } } = {}
	if CASH_TIERS or PAID_EFFECT_KEPT then
		local cash = table.clone(CASH_LADDER)
		if not L950 then -- coupé : un ×32 ou ×64 possédé compte quand même (CASH_PAID_KEYS)
			for _, step in CASH_LADDER_L950 do
				table.insert(cash, step)
			end
		end
		table.insert(ladders, cash)
	end
	if TRAINING_X4 or TRAINING_TIERS then
		table.insert(ladders, TRAINING_LADDER)
	end
	for _, ladder in ladders do
		local mine: number? = nil
		for _, step in ladder do
			if step.Key == key then
				mine = step.Multiplier
			end
		end
		if mine ~= nil then
			local best: string? = nil
			local bestMultiplier = mine
			for _, step in ladder do
				if step.Multiplier > bestMultiplier and owns(step.Key) then
					best = step.Key
					bestMultiplier = step.Multiplier
				end
			end
			if best ~= nil then
				return best
			end
		end
	end
	return nil
end

-- L-1002 : copie d'un objet volé allumée ? Features.Revenge (partout) ou RevengeDev (jeu DEV, TEST, LAB), valeur fixée au
-- démarrage du serveur.
-- Ne décide que de l'offre et de la fenêtre d'achat : un reçu payé est livré interrupteur coupé compris.
function Monetization.RevengeOn(): boolean
	local features = Features :: any
	return features.Revenge == true or (features.RevengeDev == true and ProductIds.IsDev == true)
end

-- L-1002 : le palier vendu maintenant pour cette rareté, ou nil (rien de proposé) : boutique Robux et interrupteur allumés,
-- achats permis (jeu TEST, DEV publié coupé), Ready, produit créé (Id ≠ 0), rareté connue.
function Monetization.RevengeOfferFor(rarity: string): RevengeOffer?
	if (Features :: any).RobuxShop ~= true or not Monetization.RevengeOn() or not REVENGE_READY or (Monetization.PurchasesBlocked()) then
		return nil
	end
	for _, offer in RevengeOffers do
		if table.find(offer.Rarities, rarity) ~= nil then
			return if offer.Id ~= 0 then offer else nil
		end
	end
	return nil
end

-- L-817, L-905 : l'offre `key` se vend-elle maintenant ? nil : non. Boutique Robux et achats permis (PurchasesBlocked),
-- Features.ContextOffers et l'interrupteur de l'offre allumés (X, ou XDev dans le jeu DEV ; relus à chaque appel), produit créé,
-- prix et nombre d'utilisations fixés. Ne décide que de la proposition et de la fenêtre d'achat : un reçu payé est livré vente
-- coupée comprise.
function Monetization.ContextOfferFor(key: string): ContextOffer?
	if (Features :: any).RobuxShop ~= true or not switchOn("ContextOffers") or (Monetization.PurchasesBlocked()) then
		return nil
	end
	for _, offer in ContextOfferList do
		if offer.Key == key then
			return if switchOn(offer.Feature) and offer.Id ~= 0 and offer.Price > 0 and offer.Uses ~= 0 then offer else nil
		end
	end
	return nil
end

export type Monetization = typeof(Monetization)

return DeepFreeze(Monetization)
