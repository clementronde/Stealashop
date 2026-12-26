--!strict
-- RobuxShopController (DEV-100, client) : boutique Robux, écran UI_RobuxShop_v2 de Clément (UI-100, noms
-- validés en L-047 ; Partie 2, sections 3.1 et 4 ; offres : Config/Monetization). Seulement si
-- Features.RobuxShop ou Features.RobuxShopPreview : les deux à false, rien n'est branché et l'écran
-- reste fermé.
--
-- Vitrine (L-071, décision d'Ironix du 2026-11-08) : avec Features.RobuxShop à false (jusqu'à la
-- MAJ 1 ; MonetizationService coupé) et Features.RobuxShopPreview à true, l'écran s'ouvre comme
-- ci-dessous (bouton du HUD, invite du comptoir, plaque ShopPad), avec les mêmes onglets, cartes et
-- prix, mais rien ne s'achète : aucun appel à MarketplaceService (ni fenêtre d'achat, ni lecture des
-- prix chez Roblox : ceux de la Config), et un clic sur BuyButton écrit SOON_TEXT (« Soon ») à la
-- place du prix pendant SOON_DURATION secondes. Le même retour vaut, boutique ouverte, pour une offre
-- dont l'Id est encore à 0. Le serveur étant coupé, la vitrine ne montre ni gamepass possédé, ni pack
-- de départ (onglet Offers vide), ni colis à ouvrir (« No box is waiting »). Avec Features.RobuxShop à
-- true, tout marche comme ci-dessous (vague 13), sauf ce retour « Soon » sur une offre à l'Id 0.
--
-- Rôle :
--   - ouvre l'écran par UI_HUD.RobuxShopButton (partout ; un 2e appui le ferme) et par une invite
--     (ProximityPrompt « RobuxShopPrompt » : « Shop », « Robux Shop ») sur le comptoir taggé RobuxShop
--     de la zone safe (sa PrimaryPart, sinon sa première pièce), ou en marchant sur la plaque ShopPad
--     du comptoir (ShopPadController, L-071) ; CloseButton le ferme. Il ne se ferme pas quand on
--     s'éloigne du comptoir : la boutique Robux s'ouvre partout (5.9) ;
--   - 4 onglets : Tabs.OffersTab (pack de départ, tant que l'attribut StarterPackEndsAt le propose),
--     GamepassesTab, CashTab (packs d'argent), BoostsTab (Ouvrir maintenant). À l'ouverture : Offres si
--     le pack de départ est proposé, sinon Gamepasses ; ensuite le dernier onglet choisi ;
--   - une carte par offre codée (Ready) de l'onglet, clonée depuis List.Template, dans l'ordre de la
--     Config :
--       Icon       image de l'offre : Decal nommé comme son Icon dans ReplicatedStorage/Assets (rendus
--                  MOD-100), sinon l'image d'une carte de la maquette dont l'attribut IconAsset porte ce
--                  nom (lue avant que les cartes Preview_* soient retirées), sinon celle du Template ;
--       ItemName   nom (Config) ;
--       Effect     ligne d'effet ; pack d'argent : « +$12.4K · 10 min of income » (revenu du HUD,
--                  attribut Income, Monetization.CashPackAmount) ; Ouvrir maintenant : attente du colis
--                  qui attend le plus (attribut OpenNowReadyAt) ;
--       Price      prix en Robux : celui de Roblox (MarketplaceService:GetProductInfoAsync, gardé en
--                  cache) quand l'Id existe, sinon celui de la Config ; Ouvrir maintenant : le palier de
--                  l'attente restante (Monetization.OpenNowTier) ; L-617 (Features.RobuxPriceStrict,
--                  Monetization.PriceStrict) : boutique ouverte, offre en vente (Id ≠ 0, ni « Soon » ni jeu TEST) dont
--                  le prix n'est pas (encore) lu chez Roblox : « Buy », jamais le prix de la Config (Ouvrir
--                  maintenant sans colis : le prix Roblox de son premier palier créé, sinon « Buy ») ; la vitrine
--                  garde le prix de la Config ;
--       BuyButton  ouvre la fenêtre d'achat de Roblox (PromptGamePassPurchase, PromptProductPurchase) ;
--                  Id à 0 : pas d'achat, « Soon » à la place du prix (vitrine, plus haut) et une ligne
--                  dans la sortie en Studio. Ouvrir maintenant sans colis à ouvrir : visible (vague 71) ;
--                  vague 66 (a218, L-210) : offre pas en vente (Id à 0, effet pas codé, aucun palier
--                  d'Ouvrir maintenant créé) : Price dit « Soon » en permanence, bouton visible ;
--       Owned      gamepass possédé (attribut Pass<Clé> du Player, posé par MonetizationService) :
--                  Owned visible et BuyButton caché (la coche verte et le bouton gris de la maquette).
--     L-547 (Features.TrainingTiers) : une seule carte Training dans Gamepasses, le palier suivant le plus haut
--     possédé (×2 → ×64, Monetization.TrainingCardKey : nom, effet, prix et icône UI_Icon_GP_x{N}Training de ce
--     palier) ; le dernier possédé (×64) : « Owned ». Palier pas encore créé (Id 0) : « Soon ».
--     L-644 (Clément, 07/12) : noms « ×N Speed » (Config/Monetization), plus jamais « Training » à l'écran.
--     L-807 (Features.CashTiers) : de même une seule carte Cash, le palier suivant de l'échelle ×2 → ×16 Cash
--     (Monetization.CashCardKey), « Owned » au dernier. L-807 (Features.SpeedPacks) : packs de Speed dans SpeedSection
--     (BUY SPEED, sous CashSection ; absente : copie de CashSection faite ici), Effect « +1.38M Speed · 10 min of
--     treadmill » (attribut SpeedPackGain du serveur × trail, Monetization.SpeedPackAmount).
--     L-617 (Features.TrainingTierPicker, Monetization.TrainingPicker) : la carte Training écrit dans Effect
--     « ×A → ×B speed on the treadmill » (A = gain actuel, Monetization.TrainingMultiplier ; B = celui du palier de la
--     carte ; ×64 possédé : « ×64 speed on the treadmill ») et montre TiersButton (« View all tiers » ; caché ailleurs ;
--     absent du Template : un bouton gris du code, attribut CodeFallback) qui ouvre la vue de tous les paliers
--     (RobuxShop/TrainingTiers, écran UI_TrainingTiers) : achat direct de n'importe quel palier au-dessus du plus haut
--     possédé, par le même chemin qu'une carte (jeu TEST, vitrine, Id 0 : rien). La vue suit les mises à jour des cartes
--     (chaque seconde, attributs Pass<Clé>) et se ferme avec la boutique.
--     L-583 (Features.ChanceDetailsView, Monetization.ChanceView ; plan de sortie section 6) : chaque offre au hasard
--     (cartes ×2, ×4, ×8 Server Luck et ×3 Luck, caisse exclusive : RobuxShop/ChanceView.Concerns) montre ChancesButton
--     (« Odds » ; absent : un bouton gris du code, attribut CodeFallback, au-dessus de toutes les couches du cadre) qui ouvre
--     la vue « Détails des chances » (RobuxShop/ChanceView, écran UI_ChanceDetails) AVANT l'achat : vraies chances en %
--     de Shared/ChanceDetails, maintenant → après l'achat → quand le boost tournera. La vue suit chaque seconde et se ferme
--     avec la boutique. Coupé : ChancesButton de Clément caché, rien d'autre.
--     Les cartes suivent les attributs du Player (Pass…, StarterPackEndsAt, OpenNowReadyAt, Income) et
--     se mettent à jour chaque seconde tant que l'écran est ouvert ;
--   - les cartes d'exemple de la maquette (Preview_*, à côté du Template) sont retirées de la copie du
--     joueur, comme dans les boutiques d'armes et d'auras.
-- Ouverture et fermeture animées (DEV-052) par UI/Motion, comme les boutiques d'armes et d'auras : les
-- cartes restent écran fermé (vague 65, a216 : refaites seulement si les offres ont changé), et une réouverture
-- pendant la fermeture la rattrape.
-- Seuls sont touchés : Enabled de l'écran, les textes, la visibilité, le nom et l'ordre des cartes
-- clonées, l'image de Icon (2.2, « Libre pour Ironix ») ; jamais un style (l'effet d'échelle de Motion
-- est passager). Texte d'un élément : sur lui
-- s'il en porte un, sinon dans son premier TextLabel ; en capitales si le texte d'exemple l'est
-- (« ×2 CASH »). Le serveur décide tout (MonetizationService) : le client n'envoie rien, il ouvre la
-- fenêtre d'achat de Roblox et affiche.
--
-- Vague 63 (a208 ; L-196, L-200, L-204) :
--   - 6 packs d'argent ; le boost du HUD « zZz » (a319 : « ×2 Speed » est devenu un gamepass) (Monetization.ShopBoosts, prix, Id et Ready
--     de Config/Boosts : même produit que les boutons du HUD) dans l'onglet Boosts, avant Ouvrir maintenant.
--     Pas encore codés côté serveur (Ready = false) : la carte montre le prix et « Soon » au clic, rien n'est
--     vendu, même boutique ouverte ;
--   - UI_RobuxShop_v2 (L-200, noms v3 de L-204 ; a438 : le seul écran, l'ancien UI_RobuxShop est retiré et
--     gardé éteint s'il est encore livré). Une seule liste List qui défile :
--       Tabs.*Tab   ne filtrent plus : ils font défiler List jusqu'à leur section (Shop.ScrollTime) :
--                   OffersTab = Crate, ou Featured si la caisse est cachée, sinon GamepassesSection ;
--       GamepassesSection, BoostsSection, CashSection : Grid remplie depuis son Template (mêmes champs que
--                   les cartes plus haut, sauf Effect, jamais écrit : caché par Clément) ; section cachée
--                   sans offre ; la Grid prend le nombre de rangées de ses cartes (attribut Columns de la
--                   Grid) et List.Content suit (seules les hauteurs en Scale et les rapports changent) ;
--       CardColor   couleur de chaque carte (Config/Monetization, proposition de Clément en L-204) : les tons
--                   du UIGradient de la carte et ses Studs passent de la couleur du Template à la sienne,
--                   en gardant les mêmes écarts (plus clair, plus foncé) ;
--       Featured    pack de départ tant qu'il est proposé (caché sinon) : ItemName, Perks.Perk1 à 3 (Label,
--                   d'après la Config), Timer.Label (« Ends in 42:10 »), BuyButton (Price) ;
--       Crate       caisse exclusive (Monetization.Crate) : cachée sauf Monetization.Crate.Live (a294), chances
--                   décidées (Odds) et PolicyService:GetPolicyInfoForPlayerAsync qui permet les objets
--                   payants au hasard (ArePaidRandomItemsRestricted faux ; erreur = cachée). Odd_n.Chance =
--                   chance réelle, BuyRow.BuyButton1 à 3 : Price, Count (« 3 CRATES ») et OldPrice
--                   (UnitPrice × Count, caché sans remise). Crate.Ready à false : « Soon », rien de vendu.
--   - lueur d'achat (L-204 point 2) : juste avant d'ouvrir une fenêtre d'achat de Roblox, PurchaseGlow.Show()
--     (Controllers/UI/PurchaseGlow, a209) s'il existe ; jamais sur « Soon » (aucune fenêtre ne se fermerait).
--
-- API (client) :
--   RobuxShopController.Open(anchor?)
--       Ouvre l'écran, comme le bouton du HUD (sans effet s'il est déjà ouvert, ou si la boutique et
--       sa vitrine sont coupées). `anchor` est ignoré : la boutique Robux ne se ferme pas quand on
--       s'éloigne. Appelé par ShopPadController (plaque ShopPad du comptoir, L-071).
--   RobuxShopController.Leave(anchor?)
--       Vague 66 (L-210 point 7) : le joueur descend de la plaque du comptoir : l'écran se ferme s'il est ouvert.
--   RobuxShopController.OpenOn(tab) -> boolean
--       Cantin 17/12 (L-935 point 33) : ouvre l'écran et le fait défiler sur la section de l'onglet (« Offers » : la caisse),
--       comme les « + » du HUD ; vrai si l'écran est ouvert. Appelé par ExclusiveShowcaseController.
--
-- Vague 71 (a238, L-213 point 1) :
--   (a) v2 : List.CanvasSize posé par le code (AutomaticCanvasSize = None) à la hauteur de List.Content plus le
--       UIPadding de List (haut + bas, en px), refait à chaque changement de Content.AbsoluteSize : la dernière
--       rangée (3 h, 5 h, 12 h) n'est plus sous le bord (AutomaticCanvasSize ne suivait pas fitGrid et fitContent) ;
--   (b) Ouvrir maintenant garde son bouton de prix sans objet à ouvrir : prix du premier palier (Config), et au
--       clic « No item » (ou « Almost ready » sous OpenNow.MinRemaining) à la place du prix pendant SOON_DURATION s ;
--   (c) Clip.Watermark de chaque carte clonée reprend l'image de son Icon (sans Watermark : rien).
--
-- Vague 72 (a247, L-229, L-216 point 8) : son Shop_Buy (Motion.PlaySound, Assets/Sounds ; absent = muet) quand une
-- fenêtre d'achat de Roblox se ferme sur un achat fait (PromptProductPurchaseFinished, PromptGamePassPurchaseFinished
-- du joueur local), boutique ouverte seulement (Features.RobuxShop), quel que soit le bouton qui l'a ouverte. Les
-- cartes de la chance du serveur (ServerLuck2, 4, 8) sont des produits comme les autres (onglet Boosts).
-- L-731 (Features.ServerLuckStairs / ServerLuckStairsDev, Shared/ServerLuckStairs) : ×4 et ×8 en escalier : tant que ×2
-- (pour le ×4) ou ×4 (pour le ×8) ne tourne pas sur le serveur (attribut ServerLuck du Workspace), carte grisée
-- (Monetization.ServerLuck.Stairs.LockedColor, comme CardColor) et « Needs ×N » à la place du prix ; l'achat passe par le
-- serveur (remote PromptServerLuck), qui refuse et le dit sans palier. Coupé : comme avant.
-- L-890 (Features.RobuxTierCards / RobuxTierCardsDev) : une seule carte Server Luck, le prochain palier d'après le facteur
-- en cours (luckCard), jamais de carte grisée « Needs ×N » ; dernier palier possédé de Cash et de Speed : « MAX » dans
-- Owned. Mêmes produits et même chemin d'achat (la carte montrée est achetée comme avant). Coupé : comme avant.
-- 14/12 (L-890, boutique v8.6 ; Features.RobuxTierCardsV86 / RobuxTierCardsV86Dev, lu à chaque rafraîchissement, avec
-- RobuxTierCards) : la carte d'une échelle qui porte TitleMult (carte v8.6) reçoit aussi TitleMult (« DOUBLE », « ×4 »…),
-- Title (« Cash! »), GainFrom (palier possédé, ou facteur qui tourne pour Server Luck, « 2x ») et Gain (palier de la carte) ;
-- au dernier palier possédé : Price « MAX », RobuxIcon, GainFrom et GainArrow cachés, voile DisabledVeil montré, BuyButton
-- visible et sans achat (TIER_V86). Au passage au palier suivant, la carte fait un pop (Motion.Pop 1,06 → 1 en 0,2 s ; rien
-- avec les animations réduites). Carte sans TitleMult : comme avant.
-- 16/12 (L-929 point 3, L-935 points 14 et 20 ; Features.RobuxShopFixes1612 / RobuxShopFixes1612Dev, lu à chaque appel) :
--   - écran v26 : GamepassesSection.VipFeatured (carte VIP du haut) est une carte non clonée de l'offre VIP : Price, BuyButton
--     caché quand le VIP est possédé (Owned de la carte s'il existe), clic = achat par buy() comme toute carte ; la carte VIP
--     n'est alors plus clonée dans la grille. Son ItemName, ses Perks et le reste gardent les textes de Clément ;
--   - UI_HUD : CashPlusButton et SpeedPlusButton (« + » en bas à gauche ; sinon un bouton de CashRow ou SpeedRow dont le nom
--     contient « Plus ») ouvrent la boutique et la font défiler sur CashSection ou SpeedSection (openOn).
--   - textes écrits par le code (setText) : l'ombre F2R_Shadow_<Nom> de la v26, sœur du texte, reçoit le même texte (L-927
--     point 1 : elle gardait le texte d'exemple).
--   Coupé : VipFeatured inerte, VIP dans la grille, « + » sans effet, ombres non écrites, comme avant.
-- Chantier de fidélité du 16/12, lot D :
--   - F-040 (Features.RobuxShopRaysOwner / …Dev, lu à chaque ouverture) : un Rays qui porte FigmaSpin est tourné par
--     UI/FramewispFx seul (SpinSpeed de Clément) : collectSpins le saute. Coupé : les deux boucles, comme avant ;
--   - F-063 (Features.SpendFxL338 / …Dev, Controllers/UI/SpendFx) : une carte, un lot de la caisse ou le pack cliqués
--     retiennent leur BuyButton juste avant la fenêtre d'achat ; quand Roblox la ferme sur un achat fait du même Id
--     (PromptProductPurchaseFinished, PromptGamePassPurchaseFinished), gerbe RobuxBit depuis ce bouton ; fermée sans
--     achat : rien. Aucune fenêtre ouverte ici sans clic. Coupé : comme avant.
-- 16/12 tard (Cantin et Clément : « le shop n'est pas pareil que ce que Clément a sorti » ; Features.RobuxShopV26Fixes1612 / …Dev,
-- lu à chaque appel ; rapport agents/protocole/boutique-rapport.md) :
--   - un texte caché par setVisible cache aussi son ombre F2R_Shadow_<Nom> (sœur) : plus de « 1x » / « 2x » / « DOUBLE » noirs
--     seuls sur les boosts hors échelle (Lock 10 min, Sleeping Guards) ni sur GainFrom au MAX ;
--   - dernier palier possédé d'une échelle sur une carte sans TitleMult ni Owned (Template des gamepasses de la v26) : Price
--     « MAX », RobuxIcon caché, BuyButton montré sans achat (règle MAX de L-890). Coupé : comme avant.
--
-- Vague 73 (a253 ; L-242 point 3, L-243, L-247) :
--   - lots de la caisse : Count = « Buy x1 », « Buy x3 », « Buy x10 » ; Effect de nouveau écrit dans les cartes clonées
--     de la v2 (effectOf) ;
--   - Featured : OldPrice = Monetization.StarterPack.OldPrice, DiscountTag.DiscountLabel = « 75% OFF » (tiré du prix
--     affiché) ; les deux cachés sans remise. OfferLabel garde le texte de Clément ;
--   - écran allumé : chaque Rays (cartes, cases de la caisse, Featured ; hors Template et hors Crate.Backdrop, que tourne
--     CrateLoop) tourne de Shop.RaysTurn par Shop.RaysPeriod, son UIGradient Fade à l'inverse ; tout revient à la
--     valeur de Clément à l'extinction de l'écran et au réglage « animations réduites » ;
--   - ViewportFrame Preview : CurrentCamera remis sur sa Camera après la copie dans le PlayerGui (L-247 a) ; celle de la
--     caisse (Crate.Icon.Preview) se balance de ± Shop.PreviewSway° autour du pivot de son modèle (L-247 b).
--     a278 (L-272) : Crate en IconHover = Spring : au survol (ou au toucher), la caisse se tourne vers le pointeur à la
--     place du balancement (UI/UiAttrFx.Spring, Config/UiMotion.AttrFx.IconHover.Spring), puis le balancement reprend.
--   Onglets (Root.Tabs, cachés par Clément, L-243 c) : leur code reste, il ne touche jamais leur visibilité.
--
-- 23/12 (L-981) :
--   - ShieldSection (écran v38 ; RobuxShopController.Models) : les durées du bouclier de base en vente (BaseShieldShop et produits
--     créés) y vont, chacune dans une copie de son Template_<Clé> ; section cachée sans offre. Écran sans elle : BoostsSection ;
--   - cartes à paliers (Features.RobuxPriceCenter, RobuxShopController.PriceFit) : icône Robux et prix centrés ensemble dans leur
--     bouton, qui ne bouge pas.
-- 23/12 (L-1008) : écran v38 de Clément, un modèle par offre (RobuxShopController.Models). Reconnu à ce que porte UI_RobuxShop_v2
-- (Models.screen) : un écran d'avant garde tout ce qui précède. Modèle d'une carte, dans l'ordre :
--   1. Template_<Clé> dans la Grid de sa section : image et textes de Clément, seul le montant des packs est écrit ;
--   2. palier ×4 à ×64 de Cash ou de Speed : la carte ×2 de son échelle (Template_DoubleCash, Template_DoubleSpeed) ;
--   3. offre sans carte : pas montrée (Clément 24/12 : « trop d'offres de cash et de speed » ; produits et achats faits gardés).
--      Seules les échelles, sur un écran sans leur carte, prennent Template : nom, effet et icône de la Config.
-- DealsSection porte les échelles permanentes (×N Cash, ×N Speed, ×N Luck), une carte chacune, au palier suivant. Les cartes d'exemple
-- Preview_* sont retirées ; une section sans offre est cachée.
-- 24/12 (L-1035 ; Clément : docs/claude/notes/2026-12-24_cartes_x2_a_x64.md) :
--   - Luck permanente par paliers (Features.LuckLadder, Monetization.LuckCardKey) : une seule carte, comme Cash et Speed, « MAX » au
--     bout, bouton ODDS sur chacune, jamais vendue à un compte restreint. Sa carte : Template_<Clé> du palier, sinon
--     Template_DoubleLuck, dans DealsSection ; sans l'une ni l'autre là-bas, dans GamepassesSection (jamais les deux sections). Écran
--     d'aujourd'hui : les mêmes noms dans ReplicatedStorage.UI_Gamepasses_v26. Coupé : la ×2 Luck dans GamepassesSection, comme avant ;
--   - cartes d'échelle à GainArrow de la v38 : « DOUBLE » au ×2, puis « ×4 »… ; « Cash! », « Speed! », « Luck! » ; dernier palier
--     possédé : Gain caché, MaxGain montré (« 64x »). Une carte v38 sans GainArrow : « ×2 », « CASH », comme avant.

local CollectionService = game:GetService("CollectionService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Features = require(Config:WaitForChild("Features"))
local Monetization = require(Config:WaitForChild("Monetization"))
local Find = require(Shared:WaitForChild("Contract"):WaitForChild("Find"))
local Format = require(Shared:WaitForChild("Format"))
local Motion = require(script.Parent:WaitForChild("UI"):WaitForChild("Motion"))
local LiveFeatures = require(Shared:WaitForChild("LiveFeatures"))
-- Chantier de fidélité, lot D (F-063, Features.SpendFxL338) : Controllers/UI/SpendFx s'il est là ; absent (bancs à liste de
-- modules fixe) : aucune gerbe, comme avant.
local SpendFx: any = (function(): any
	local ok, result = pcall(function(): any
		local ui = script.Parent:FindFirstChild("UI")
		local module = if ui then ui:FindFirstChild("SpendFx") else nil
		if module == nil or not module:IsA("ModuleScript") then
			return nil
		end
		return (require :: any)(module)
	end)
	return if ok and type(result) == "table" then result else nil
end)()
-- L-900 (Features.UiMatchMockups) : Controllers/UI/UiMatch s'il est là ; absent (bancs à liste de modules fixe) : coupé.
local uiMatch: any = (function(): any
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("UiMatch") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- L-731 (Features.ServerLuckStairs, lu à chaque appel) : Shared/ServerLuckStairs s'il est là ; absent : aucune règle.
local luckStairs: any = (function(): any
	local module = Shared:FindFirstChild("ServerLuckStairs")
	if module == nil then
		return nil
	end
	local ok, result = pcall(require, module :: any)
	return if ok and type(result) == "table" then result else nil
end)()
-- a278 (L-272) : IconHover = Spring sur Crate : UI/UiAttrFx suit le pointeur (UiAttrFx.Spring) ; module absent ou
-- Features.UiAttrFx coupé : poids 0, la caméra de la caisse se balance comme avant.
local springOf = function(_: Instance): (number, number, number)
	return 0, 0, 0
end
do
	local folder = script.Parent:FindFirstChild("UI")
	local module = if folder then folder:FindFirstChild("UiAttrFx") else nil
	if module and module:IsA("ModuleScript") then
		local ok, loaded = pcall(require, module)
		if ok and type(loaded) == "table" and type((loaded :: any).Spring) == "function" then
			springOf = (loaded :: any).Spring
		end
	end
end

-- L-617 (Monetization.TrainingPicker) : vue de tous les paliers de l'entraînement (RobuxShop/TrainingTiers), chargée à la
-- première ouverture, sans require statique (absente : le bouton « View all tiers » ne fait rien).
type TiersApi = {
	owned: (key: string) -> boolean,
	price: (id: number) -> number?,
	buy: (key: string) -> (),
	unavailable: () -> string?,
	displayOrder: number?,
}
type TiersView = {
	ScreenName: string,
	Open: (api: TiersApi) -> (),
	Close: () -> (),
	IsOpen: () -> boolean,
	Refresh: () -> (),
}
local tiersView: TiersView? = nil
local tiersLoaded = false
local function trainingTiersView(): TiersView?
	if not tiersLoaded then
		tiersLoaded = true
		local folder = script.Parent:FindFirstChild("RobuxShop")
		local module = if folder then folder:FindFirstChild("TrainingTiers") else nil
		if module and module:IsA("ModuleScript") then
			local ok, loaded = pcall(require, module)
			if ok and type(loaded) == "table" then
				tiersView = loaded :: any
			elseif not ok then
				warn(`[RobuxShop] RobuxShop/TrainingTiers : {loaded}`)
			end
		end
	end
	return tiersView
end

-- L-583 (Monetization.ChanceView ; plan de sortie, section 6) : vue « Détails des chances » (RobuxShop/ChanceView), chargée
-- au premier besoin, sans require statique (absente : aucun bouton « Odds »).
type ChanceApi = { zone: () -> number?, displayOrder: number?, scroller: (() -> ScrollingFrame?)? }
type ChanceViewModule = {
	ScreenName: string,
	FallbackName: string,
	Concerns: (key: string) -> boolean,
	Open: (key: string, api: ChanceApi) -> (),
	Close: () -> (),
	IsOpen: () -> boolean,
	Refresh: () -> (),
}
local chanceView: ChanceViewModule? = nil
local chanceLoaded = false
local function chanceDetailsView(): ChanceViewModule?
	if not chanceLoaded then
		chanceLoaded = true
		local folder = script.Parent:FindFirstChild("RobuxShop")
		local module = if folder then folder:FindFirstChild("ChanceView") else nil
		if module and module:IsA("ModuleScript") then
			local ok, loaded = pcall(require, module)
			if ok and type(loaded) == "table" then
				chanceView = loaded :: any
			elseif not ok then
				warn(`[RobuxShop] RobuxShop/ChanceView : {loaded}`)
			end
		end
	end
	return chanceView
end

-- Onglet (Monetization.Tab), en texte : l'ancien solveur élargit ses valeurs d'un module à l'autre.
type Tab = string
type Pass = Monetization.Pass
type Product = Monetization.Product
type ShopBoost = Monetization.ShopBoost
type CratePack = Monetization.CratePack

-- Une offre de l'écran : un gamepass, un produit développeur, un boost du HUD ou un lot de la caisse.
type Offer = {
	key: string,
	tab: Tab,
	order: number,
	displayName: string,
	effect: string,
	icon: string,
	color: Color3?,
	pass: Pass?,
	product: Product?,
	boost: ShopBoost?,
	crate: CratePack?,
}

-- Une carte : clonée (cloned = true, retirée à la fermeture) ou un cadre de Clément de la v2 (Featured, un
-- bouton de la caisse : gardés).
type Card = {
	offer: Offer,
	frame: GuiObject,
	buy: GuiObject?,
	owned: GuiObject?,
	soonUntil: number?, -- os.clock() jusqu'où Price montre SOON_TEXT (clic sans achat possible)
	soonText: string?, -- vague 71 : texte montré à la place de SOON_TEXT (Ouvrir maintenant sans objet)
	cloned: boolean,
	locked: boolean?, -- L-731 : carte peinte en Stairs.LockedColor (palier de Server Luck manquant)
	foreign: boolean?, -- L-950 : copie d'un modèle de Clément hors de l'écran (UI_Gamepasses_v26, UI_ServerBoosts_v26)
	-- Cantin 18/12 (cadeaux) : GiftButton de la carte et son ombre, cherchés une fois (RobuxShopController.Gift.bind)
	gift: GuiObject?,
	giftShadow: GuiObject?,
	-- L-981 (RobuxShopController.PriceFit) : prix, ombre et icône du bouton, tels que Clément les a posés (false : pas de quoi
	-- centrer) ; texte pour lequel ils sont placés (nil : comme Clément).
	priceParts: any?,
	priceFor: string?,
	-- L-1008 (écran v38) : modèle copié : « own » (celui de l'offre), « family » (la carte ×2 de son échelle), « common »
	-- (Template) ; nil sur un écran d'avant.
	model: string?,
}

-- Hauteurs d'une section de la v2, en largeurs de la section, lues au branchement (fitGrid).
type GridFit = {
	ratio: UIAspectRatioConstraint,
	grid: GuiObject,
	layout: UIGridLayout,
	height: number, -- hauteur de la section
	gridHeight: number,
	cell: number, -- hauteur d'une carte
	gap: number, -- écart entre deux rangées
	columns: number,
	scales: { [GuiObject]: { position: number, size: number } }, -- Scale en Y des enfants de la section
}

-- Une section à cartes de la v2.
-- L-900 point 1 (Features.UiMatchMockups) : grille de cartes en plus de Grid (boutique v8 : GridLarge, GridWide).
type ExtraGrid = { grid: GuiObject, template: GuiObject?, icons: { [string]: boolean } }

type Section = {
	tab: Tab,
	frame: GuiObject,
	grid: GuiObject?,
	template: GuiObject?,
	fit: GridFit?,
	extras: { ExtraGrid }?, -- L-900 point 1 : nil coupé ou sans grille en plus (comme avant)
	routes: { [string]: GuiObject }?, -- L-890 (écran v26) : modèle de carte propre à une offre (clé), nil hors écran v26
	kinds: { [string]: string }?, -- L-1008 (écran v38) : Card.model de chaque offre de routes ; nil sur un écran d'avant
}

-- List.Content de la v2 : hauteur gardée en rapport largeur / hauteur (fitContent).
type ContentFit = {
	ratio: UIAspectRatioConstraint,
	layout: UIListLayout,
	gap: number, -- écart entre deux blocs, en largeurs de Content
	extra: number, -- marge en bas, en largeurs de Content
}

-- Écran branché.
type Shop = {
	gui: ScreenGui,
	icons: { [string]: string }, -- [IconAsset] = image, lues dans les cartes de la maquette
	connections: { RBXScriptConnection },
	cards: { Card },
	-- v2
	list: ScrollingFrame?,
	content: ContentFit?,
	sections: { Section },
	featured: GuiObject?,
	featuredCard: Card?,
	crate: GuiObject?,
	crateCards: { Card },
	crateCells: boolean, -- L-985 : une case Odd_<n> par objet de la caisse, vu (crateShown)
	-- L-929 / L-935 (Features.RobuxShopFixes1612) : carte VIP du haut de GamepassesSection (écran v26), nil sans elle ou sans VIP
	-- en vente.
	vipCard: Card?,
	perOffer: boolean, -- L-1008 : écran v38, un modèle par offre (RobuxShopController.Models.screen)
	state: string?, -- pack de départ et caisse montrés à la dernière construction
}

local SCREEN = "UI_RobuxShop_v2" -- vague 63 (L-200) ; a438 : le seul écran (l'ancien UI_RobuxShop est retiré)
local RETIRED_SCREEN = "UI_RobuxShop" -- a438 : ancien écran, plus lu ; s'il est encore livré, gardé éteint
local HUD = "UI_HUD"
local HUD_BUTTON = "RobuxShopButton"
local SHOP_TAG = "RobuxShop"
local PROMPT_NAME = "RobuxShopPrompt"
local CARD_PREFIX = "Offer_" -- nom des cartes clonées (jamais « Template »)
local ASSETS_FOLDER = "Assets" -- icônes de Clément (MOD-100), depuis ReplicatedStorage
local ICON_ASSET_ATTRIBUTE = "IconAsset" -- posé par Clément sur les Icon de la maquette
local CARD_COLOR_ATTRIBUTE = "CardColor" -- posé par Clément sur chaque carte de la v2 (L-204)
local COLUMNS_ATTRIBUTE = "Columns" -- posé par Clément sur chaque Grid de la v2 (L-204)

-- Onglets, dans l'ordre de l'écran (L-047).
local TABS: { { Tab: Tab, Path: string } } = {
	{ Tab = "Offers", Path = "Tabs.OffersTab" },
	{ Tab = "Gamepasses", Path = "Tabs.GamepassesTab" },
	{ Tab = "Cash", Path = "Tabs.CashTab" },
	{ Tab = "Boosts", Path = "Tabs.BoostsTab" },
}
local TAB_RANK: { [string]: number } = { Offers = 1, Gamepasses = 2, Cash = 3, Boosts = 4, Speed = 5 }
-- Sections à cartes de la v2 (L-200), dans l'ordre de la liste. L-807 (Features.SpeedPacks) : SpeedSection, BUY SPEED sous
-- BUY CASH ; absente de l'écran de Clément : une copie de CashSection faite ici (speedSectionFallback).
local SECTIONS: { { Tab: Tab, Name: string } } = {
	{ Tab = "Gamepasses", Name = "GamepassesSection" },
	{ Tab = "Boosts", Name = "BoostsSection" },
	{ Tab = "Cash", Name = "CashSection" },
	{ Tab = "Speed", Name = "SpeedSection" },
	{ Tab = "Shield", Name = "ShieldSection" }, -- L-981 : écran v38 ; absente : rien (RobuxShopController.Models)
	{ Tab = "Deals", Name = "DealsSection" }, -- L-1008 : de même
}
local SPEED_SECTION = "SpeedSection"
local CASH_SECTION = "CashSection"
-- L-807 : texte de la carte d'un pack de Speed (« +1.38M Speed · 10 min of treadmill » : montant, effet) et titre de la
-- copie de CashSection (« CASH » remplacé par « SPEED » dans ses textes hors Grid). En anglais (L-036), V0.
local SPEED_PACK_TEXT = "+%s Speed · %s"
local TRAIL_ATTRIBUTE = "TrailMultiplier" -- posé par StatsService (Speed affichée = Speed × trail, comme le HUD)

-- Attributs du Player posés par DisplayService et MonetizationService (mêmes noms là-bas).
local INCOME_ATTRIBUTE = "Income"
local PASS_ATTRIBUTE_PREFIX = "Pass"
local STARTER_ATTRIBUTE = "StarterPackEndsAt"
local OPEN_NOW_ATTRIBUTE = "OpenNowReadyAt"

-- V0 proposé, absent du doc : textes (en anglais, L-036) et portée de l'invite (comme les autres
-- comptoirs).
local ACTION_TEXT = "Shop"
local OBJECT_TEXT = "Robux Shop"
local PROMPT_DISTANCE = 10
local OPEN_NOW_TEXT = {
	Waiting = "%s (%s left)", -- effet, attente restante
	NoBox = "No item is waiting", -- vague 53 : l'antivol d'un objet posé (V0, anglais)
	AlmostReady = "Your item is almost unlocked",
	-- Vague 71 (a238), V0 proposé, absent du doc : écrits dans Price au clic sans palier à acheter.
	NoItemPrice = "No item",
	AlmostReadyPrice = "Almost ready",
}
local CASH_PACK_TEXT = "+%s · %s" -- montant, effet
-- Vague 63, V0 proposé, absent du doc (textes de la maquette de Clément, L-200) : minuteur du pack de départ,
-- lot de la caisse, chance d'une case, avantages du pack de départ.
local TIMER_TEXT = "Ends in %s"
-- Vague 73 (a253, L-243 a) : « Buy x1 », « Buy x3 », « Buy x10 » de la maquette de Clément.
local CRATE_COUNT_TEXT = { One = "Buy x%d", Many = "Buy x%d" }
-- Vague 73 (a253, L-242 point 3), V0 proposé, absent du doc : remise du pack de départ (Featured.DiscountTag).
local DISCOUNT_TEXT = "%d%% OFF"
-- Vague 73 (a253) : rayons qui tournent (Shop.RaysTurn) et caméra de la caisse 3D (Crate.Icon.Preview, L-247).
local RAYS_NAME = "Rays"
local FADE_NAME = "Fade"
local BACKDROP_NAME = "Backdrop" -- Crate.Backdrop.Rays : tournés par CrateLoop, pas ici
local TEMPLATE_NAME = "Template"
-- L-890 (boutique v26 de Clément, UI_RobuxShop_v2_F2R puis UI_RobuxShop_v2 ; lue seulement avec UiMatchMockups). V0 :
-- Clément n'a rien écrit sur qui va où. Modèles de BoostsSection.Grid par offre (les autres boosts : Template) ; grille de
-- CashSection et SpeedSection par offre (10 min, 30 min, 1 h : Grid ; les autres : celle-ci, sans elle : Grid). Un modèle
-- ou une grille absents (écran v8.6) : Template et Grid, comme avant.
local V26_BOOST_TEMPLATES: { [string]: string } = { CashX2 = "Template_Cash", SpeedX2 = "Template_Speed", OpenNow = "Template_OpenNow" }
local V26_PACK_GRIDS: { [string]: string } = { Cash180 = "GridLarge", Cash300 = "GridLarge", Cash720 = "GridWide", Speed180 = "GridLarge", Speed480 = "GridLarge" }
local PREVIEW_NAME = "Preview"
local REDUCED_CHECK = 0.5 -- s entre deux lectures du réglage « animations réduites »
local PERK_TEXT = { Boost = "×%d Cash %s", Hours = "%dh", Minutes = "%d min" }
-- V0 proposé, absent du doc : cadence (s) de la mise à jour des cartes, écran ouvert.
local REFRESH_INTERVAL = 1
-- V0 proposé, absent du doc (L-071) : texte écrit à la place du prix quand on clique sur une offre
-- qu'on ne peut pas encore acheter (vitrine, ou Id à 0), en anglais (L-036), et durée (s) de ce texte.
local SOON_TEXT = "Soon"
-- 01/12 (L-583) : V0 proposés, à la place du prix un instant (showSoon) quand le serveur refuse ou n'a pas encore lu la
-- règle Roblox des objets payants au hasard pour ce compte.
local POLICY_TEXT = { Restricted = "Unavailable", Retry = "Try again" }
local SOON_DURATION = 2
-- Vague 72 (a247, L-229) : son d'un achat Robux réussi.
local BUY_SOUND = "Shop_Buy"

local IS_STUDIO = RunService:IsStudio()
-- Achats réels (MAJ 1) ; sinon, la vitrine (Features.RobuxShopPreview) : aucun appel à
-- MarketplaceService.
local LIVE = Features.RobuxShop
local ACTIVE = Features.RobuxShop or Features.RobuxShopPreview
-- a294 (L-276, Cantin 21/11) : caisse allumée = Monetization.Crate.Live (jeu DEV avec Features.RobuxCrateDev, ou
-- Features.RobuxCrate partout) ; ses lots se vendent même boutique coupée (vitrine), les autres offres restent « Soon ».
local CRATE_FEATURE = Monetization.Crate.Live == true
-- a500 (26/11, Cantin) : jeu TEST (Monetization.PurchasesDisabled, dit par le serveur de Config : Config/ProductIds) : la
-- boutique reste visible, chaque carte écrit TEST_TEXT dans son Price à la place du prix et un clic ne lance rien
-- (aucune fenêtre d'achat de Roblox, aucune lueur). Texte en anglais (L-036), demandé par Cantin.
local PURCHASES_OFF = Monetization.PurchasesDisabled == true
local TEST_TEXT = "Not available in test"
-- L-617 (Cantin, 05/12) : carte Training (Features.TrainingTierPicker) et prix sûrs (Features.RobuxPriceStrict). Textes
-- en anglais (L-036), V0 de Cantin.
local TRAINING_PICKER = Monetization.TrainingPicker == true
local PRICE_STRICT = Monetization.PriceStrict == true
local BUY_TEXT = "Buy" -- à la place d'un prix pas encore lu chez Roblox
-- L-644 (Clément, 07/12 : « il n'y a plus de training, c'est seulement speed ») : même tournure que l'effet de chaque
-- palier (« ×N speed on the treadmill », Config/Monetization) ; avant : « Treadmill gains: ×A → ×B ».
local TRAINING_EFFECT_TEXT = { Gain = "×%d → ×%d speed on the treadmill", Max = "×%d speed on the treadmill" }
-- L-929 / L-935 (Features.RobuxShopFixes1612) : carte VIP du haut de la v26 (GamepassesSection.VipFeatured) et boutons « + »
-- du HUD (noms proposés à Clément, facultatifs) : section ouverte par chacun.
local VIP_KEY = "VIP"
local VIP_FEATURED = "VipFeatured"
local PLUS_BUTTONS: { { Name: string, Row: string, Tab: Tab } } = {
	{ Name = "CashPlusButton", Row = "CashRow", Tab = "Cash" },
	{ Name = "SpeedPlusButton", Row = "SpeedRow", Tab = "Speed" },
}
local SHADOW_PREFIX = "F2R_Shadow_" -- L-927 point 1 : ombre d'un texte de la v26 (frère du texte, même nom préfixé)
local OPEN_WAIT = 1 -- s au plus : fin de l'ouverture de la fenêtre (Motion) avant le défilement vers la section (V0)
local TIERS_BUTTON = "TiersButton" -- nom proposé à Clément (Contract/UI, carte de GamepassesSection)
local TIERS_BUTTON_TEXT = "View all tiers"
local TIERS_SCREEN = "UI_TrainingTiers" -- écran de la vue (RobuxShop/TrainingTiers.ScreenName), éteint à son arrivée
local CODE_FALLBACK_ATTRIBUTE = "CodeFallback" -- posé sur le bouton gris construit ici
-- L-583 (Features.ChanceDetailsView, Monetization.ChanceView) : bouton « Odds » sur chaque offre au hasard (cartes ×2, ×4, ×8
-- Server Luck et ×3 Luck, caisse exclusive), qui ouvre la vue des vraies chances avant l'achat. Texte en anglais (L-036),
-- V0 du chef code.
local CHANCE_VIEW = Monetization.ChanceView == true
local LUCK_ODDS_HIDDEN = Monetization.LuckOddsHidden == true -- Features.LuckOddsHidden : pas d'Odds sur les offres de Luck
local CHANCES_BUTTON = "ChancesButton" -- nom proposé à Clément (Contract/UI : Template des sections, Crate)
local CHANCES_BUTTON_TEXT = "Odds"
local CHANCE_SCREEN = "UI_ChanceDetails" -- écran de la vue (RobuxShop/ChanceView.ScreenName), éteint à son arrivée

-- Achat réel permis pour cette offre : boutique ouverte, ou lot de la caisse allumée.
local function liveFor(offer: Offer): boolean
	return LIVE or (CRATE_FEATURE and offer.crate ~= nil)
end

local RobuxShopController = {}

local localPlayer = Players.LocalPlayer
local started = false -- Start est passé avec la boutique ou sa vitrine
local offers: { Offer } = {}
local crateOffers: { Offer } = {}
local shop: Shop? = nil
local isOpen = false
local prices: { [number]: number } = {} -- [Id Roblox] = prix lu chez Roblox
local fetching: { [number]: boolean } = {}
local prompts: { [Instance]: ProximityPrompt } = {}
local shopConnections: { [Instance]: { RBXScriptConnection } } = {}
local reported: { [string]: boolean } = {}
-- Règle Roblox des objets payants au hasard (caisse) : "unknown" tant que PolicyService n'a pas répondu.
local cratePolicy: "unknown" | "allowed" | "restricted" = "unknown"
local scrollTween: Tween? = nil
-- Vague 73 (a253) : rayons qui tournent écran allumé, et caméra de la caisse 3D qui se balance.
type Spin = { object: GuiObject, rotation: number, fade: UIGradient?, fadeRotation: number }
type Sway = { camera: Camera, base: CFrame, focus: Vector3 }
local spins: { Spin } = {}
local sway: Sway? = nil
-- a285 (21/11, L-247 c) : modèle 3D de la caisse (Crate.Icon.Preview), tagué CarryRainbow tant que la caisse se voit
-- (CarryController colore ses pièces Tint aux RainbowColors du Secret, comme un colis Secret porté).
local crateModel: Model? = nil
local CRATE_RAINBOW_TAG = "CarryRainbow"
local motionLoop: RBXScriptConnection? = nil
local motionStart = 0
local reducedAt = -math.huge
local reducedNow = false

-- Cantin 18/12 (Features.RobuxGift / RobuxGiftDev, Monetization.GiftsOn lu à chaque appel ; GiftController, GiftService) :
-- bouton cadeau des cartes. Le GiftButton d'une carte n'est montré (avec son ombre F2R_Shadow_GiftButton) que si son offre
-- peut être offerte maintenant (interrupteur allumé et Monetization.GiftOfferFor : offre offrable, produit cadeau créé,
-- achats permis) ; son clic ouvre le choix du joueur (GiftController.Open). Jamais sur un boost du serveur, la caisse
-- exclusive ni une offre de chance (pas dans Monetization.Gifts). Coupé (Réserve, Cantin 18/12 : « il ne faut plus que le
-- bouton cadeau […] soit visible ») : aucun bouton cadeau visible sur aucune carte, ceux que la maquette laisse visibles
-- compris, et aucun clic branché. Sur la table du module (plafond de variables locales du fichier).
-- Gap, Far : parts de la largeur de la carte, écart voulu avec le bouton d'achat et écart à partir duquel il est mal posé.
RobuxShopController.Gift = { controller = nil :: any, tried = false, Gap = 0.013, Far = 0.06 }

function RobuxShopController.Gift.on(): boolean
	local on: (() -> boolean)? = (Monetization :: any).GiftsOn
	return on ~= nil and on() == true
end

-- GiftController (frère), chargé au premier besoin, sans require statique (absent d'un banc : aucun cadeau).
function RobuxShopController.Gift.module(): any
	local self = RobuxShopController.Gift
	if not self.tried then
		self.tried = true
		local module = script.Parent:FindFirstChild("GiftController")
		if module and module:IsA("ModuleScript") then
			local ok, result = pcall(require :: any, module)
			if ok and type(result) == "table" then
				self.controller = result
			end
		end
	end
	return self.controller
end

-- L'offre de la carte peut-elle être offerte maintenant ? (gamepass ou produit seulement ; Cantin 23/12 : et l'écran de choix
-- de Clément est dans la place)
function RobuxShopController.Gift.offered(offer: any): boolean
	local find: ((key: string) -> any)? = (Monetization :: any).GiftOfferFor
	if (offer.pass == nil and offer.product == nil) or find == nil or find(offer.key) == nil then
		return false
	end
	local controller = RobuxShopController.Gift.module()
	return controller ~= nil and controller.Ready()
end

-- Visibilité du bouton cadeau de la carte (et de son ombre) ; interrupteur coupé : caché.
function RobuxShopController.Gift.refresh(card: any)
	local button: GuiObject? = card.gift
	if button == nil then
		return
	end
	local shown = RobuxShopController.Gift.on() and RobuxShopController.Gift.offered(card.offer)
	if button.Visible ~= shown then
		button.Visible = shown
	end
	local shadow: GuiObject? = card.giftShadow
	if shadow and shadow.Visible ~= shown then
		shadow.Visible = shown
	end
end

-- Trouve le bouton cadeau de la carte, règle sa visibilité et branche son clic (sans effet tant que l'offre n'est pas
-- offrable) ; renvoie la connexion du clic, ou nil sans bouton.
function RobuxShopController.Gift.bind(card: any): RBXScriptConnection?
	local button = Find.path(card.frame, "GiftButton")
	if button == nil or not button:IsA("GuiObject") then
		return nil
	end
	local shadow = if button.Parent then button.Parent:FindFirstChild("F2R_Shadow_" .. button.Name) else nil
	card.gift = button
	card.giftShadow = if shadow and shadow:IsA("GuiObject") then shadow else nil
	-- Cantin 24/12 : sur les boosts de l'écran actuel (×2 Cash, ×2 Speed, Lock), le bouton cadeau flottait au milieu de la carte, à 13 %
	-- du bouton d'achat ; les autres cartes l'ont à 1,3 à 4 %. Trop loin : il se colle au bouton d'achat, au même écart que les
	-- grandes cartes. La v38 de Clément l'a déjà à sa place.
	local buy: GuiObject? = card.buy
	local a: Vector2?, b: Vector2? = button.AnchorPoint, if buy then buy.AnchorPoint else nil -- nil : faux écran d'un banc
	if buy and buy.Parent == button.Parent and a ~= nil and a.X == 0 and b ~= nil and b.X == 0 then
		local self = RobuxShopController.Gift
		local shift = buy.Position.X.Scale - button.Size.X.Scale - self.Gap - button.Position.X.Scale
		if shift > self.Far - self.Gap then
			for _, object in { button, card.giftShadow } :: { GuiObject } do
				local at = object.Position
				object.Position = UDim2.new(at.X.Scale + shift, at.X.Offset, at.Y.Scale, at.Y.Offset)
			end
		end
	end
	RobuxShopController.Gift.refresh(card)
	local function open()
		local controller = RobuxShopController.Gift.module()
		if controller and RobuxShopController.Gift.on() and RobuxShopController.Gift.offered(card.offer) then
			controller.Open(card.offer.key)
		end
	end
	if button:IsA("GuiButton") then
		return Motion.Activated(button :: GuiButton):Connect(open) -- L-270 : le relâché au bord du bouton écrasé compte
	end
	return button.InputBegan:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			open()
		end
	end)
end

function RobuxShopController.Gift.close()
	local controller = RobuxShopController.Gift.controller
	if controller then
		controller.Close()
	end
end

-- Une ligne de sortie par sujet, en Studio seulement.
local function reportOnce(key: string, message: string)
	if IS_STUDIO and not reported[key] then
		reported[key] = true
		print(message)
	end
end

-- Chef code (07/12) : achats fermés MAINTENANT ? PURCHASES_OFF (lu au chargement), ou, dans le jeu DEV publié, un client
-- qui n'a pas encore reçu l'état du serveur (il ignore si le serveur est en séance V1 candidate) ou qui a reçu en retard
-- un profil qui coupe les achats (Monetization.PurchasesBlocked, Config/ProductIds). Même comportement que PURCHASES_OFF :
-- TEST_TEXT à la place du prix, aucun prix lu chez Roblox, aucune fenêtre d'achat. Lu à chaque clic et à chaque mise à
-- jour d'une carte, jamais gardé : la boutique suit seule quand l'état arrive (cartes mises à jour à l'ouverture et
-- toutes les REFRESH_INTERVAL s). Une ligne dans la sortie la première fois (jeu publié compris).
local function purchasesOff(): boolean
	if PURCHASES_OFF then
		return true
	end
	local blockedNow: (() -> (boolean, string?))? = (Monetization :: any).PurchasesBlocked
	if blockedNow == nil then
		return false
	end
	local blocked, why = blockedNow()
	if blocked == true and not reported.blocked then
		reported.blocked = true
		warn(`[RobuxShop] achats fermés sur ce client ({if why == "Pending" then "état du serveur pas encore reçu" else "profil du serveur reçu en retard, qui coupe les achats"}) : « {TEST_TEXT} », aucune fenêtre d'achat`)
	end
	return blocked == true
end

-- Offres -----------------------------------------------------------------------------------------

local function buildOffers()
	table.clear(offers)
	for _, pass in Monetization.Passes do
		if pass.Ready then
			local offer: Offer = {
				key = pass.Key :: string,
				tab = "Gamepasses",
				order = pass.Order,
				displayName = pass.DisplayName,
				effect = pass.Effect,
				icon = pass.Icon,
				color = pass.CardColor,
				pass = pass :: Pass?,
				product = nil :: Product?,
				boost = nil :: ShopBoost?,
				crate = nil :: CratePack?,
			}
			table.insert(offers, offer)
		end
	end
	for _, product in Monetization.Products do
		if product.Ready then
			local offer: Offer = {
				key = product.Key :: string,
				tab = product.Tab,
				order = product.Order,
				displayName = product.DisplayName,
				effect = product.Effect,
				icon = product.Icon,
				color = product.CardColor,
				pass = nil :: Pass?,
				product = product :: Product?,
				boost = nil :: ShopBoost?,
				crate = nil :: CratePack?,
			}
			table.insert(offers, offer)
		end
	end
	-- Vague 63 : boosts du HUD, montrés même pas codés (« Soon » au clic, comme leur bouton du HUD).
	for _, boost in Monetization.ShopBoosts do
		-- Cantin (13/12) : pas de carte « Soon » pour un boost pas encore en vente (Sleeping Guards) ; elle revient seule
		-- quand son effet est allumé (Boost.Ready).
		if boost.Boost.Ready ~= true then
			continue
		end
		local offer: Offer = {
			key = boost.Key,
			tab = "Boosts",
			order = boost.Order,
			displayName = boost.DisplayName,
			effect = boost.Effect,
			icon = boost.Icon,
			color = boost.CardColor,
			pass = nil :: Pass?,
			product = nil :: Product?,
			boost = boost :: ShopBoost?,
			crate = nil :: CratePack?,
		}
		table.insert(offers, offer)
	end
	table.sort(offers, function(a: Offer, b: Offer): boolean
		if a.tab ~= b.tab then
			return (TAB_RANK[a.tab] or 0) < (TAB_RANK[b.tab] or 0)
		end
		return a.order < b.order
	end)
	table.clear(crateOffers)
	for index, pack in Monetization.Crate.Packs do
		local offer: Offer = {
			key = `Crate{pack.Count}`,
			tab = "Crate",
			order = index,
			displayName = "",
			effect = "",
			icon = "",
			color = nil :: Color3?,
			pass = nil :: Pass?,
			product = nil :: Product?,
			boost = nil :: ShopBoost?,
			crate = pack :: CratePack?,
		}
		table.insert(crateOffers, offer)
	end
end

local function serverNow(): number
	return Workspace:GetServerTimeNow()
end

local function numberAttribute(name: string): number?
	local value = localPlayer:GetAttribute(name)
	return if type(value) == "number" and value == value then value else nil
end

local function starterOffered(): boolean
	local endsAt = numberAttribute(STARTER_ATTRIBUTE)
	return endsAt ~= nil and endsAt > serverNow()
end

-- Vague 63 : caisse montrée (interrupteur, chances décidées, règle Roblox du pays du joueur). 01/12 (L-583) : la règle
-- lue par le SERVEUR doit aussi la permettre (attribut PaidRandomItems = « allowed » ; carte cachée sinon, revue à son
-- changement).
-- L-985 (22/12) : et seulement si l'écran a exactement une case Odd_<n> par objet de la caisse : un objet tirable pas affiché,
-- ou une case en trop, fausserait l'information d'achat. Vu une fois par écran, une seule ligne dans la console.
local crateCellsSaid = false
local function crateShown(): boolean
	if not (CRATE_FEATURE and #Monetization.Crate.Odds > 0 and cratePolicy == "allowed" and localPlayer:GetAttribute("PaidRandomItems") == "allowed") then
		return false
	end
	local current = shop
	local crate = if current then current.crate else nil
	if current == nil or crate == nil or current.crateCells then
		return true
	end
	local fits, count = Find.numbered(crate, "Odd_", #Monetization.Crate.Odds)
	current.crateCells = fits
	if not fits and not crateCellsSaid then
		crateCellsSaid = true
		warn(`[RobuxShop] caisse retirée de la vente : {count} case(s) Odd_<n> dans UI_RobuxShop_v2, {#Monetization.Crate.Odds} objets dans Monetization.Crate (Features.ExclusiveCrateFive et l'écran vont ensemble)`)
	end
	return fits
end

-- Cantin 22/12 (Features.PassTrials) : un gamepass en essai gratuit (PassTrial<Clé>, MonetizationService) n'est pas possédé pour
-- la boutique : carte, palier, « Owned » et achat comme s'il ne l'avait pas. Son effet, lui, suit Pass<Clé>.
local PASS_TRIAL_PREFIX = "PassTrial"
local function hasBought(key: string): boolean
	return localPlayer:GetAttribute(PASS_ATTRIBUTE_PREFIX .. key) == true and localPlayer:GetAttribute(PASS_TRIAL_PREFIX .. key) ~= true
end

local function owns(offer: Offer): boolean
	return offer.pass ~= nil and hasBought(offer.key)
end

-- Attente restante (s) du colis qui attend le plus, nil sans colis en attente.
local function openNowRemaining(): number?
	local readyAt = numberAttribute(OPEN_NOW_ATTRIBUTE)
	local remaining = if readyAt then readyAt - serverNow() else 0
	return if remaining > 0 then remaining else nil
end

local function duration(seconds: number): string
	local whole = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", whole // 60, whole % 60)
end

-- Id Roblox à acheter et genre (gamepass ou produit), et prix de la Config ; Id 0 = pas créé, nil =
-- rien à acheter maintenant (Ouvrir maintenant sans colis).
local function purchaseOf(offer: Offer): (number?, boolean, number)
	local pass = offer.pass
	if pass then
		return pass.Id, true, pass.Price
	end
	local boost = offer.boost
	if boost then
		return boost.Boost.Id, false, boost.Boost.Price
	end
	local pack = offer.crate
	if pack then
		return pack.Id, false, pack.Price
	end
	local product = offer.product :: Product
	if product.Tiers then
		local remaining = openNowRemaining()
		local tier = if remaining then Monetization.OpenNowTier(remaining) else nil
		if tier == nil then
			return nil, false, product.Price
		end
		return tier.Id, false, tier.Price
	end
	return product.Id, false, product.Price
end

-- Effet pas encore codé (vague 63 : boost du HUD ou caisse) : « Soon » au clic, rien de vendu.
local function notReady(offer: Offer): boolean
	local boost = offer.boost
	if boost then
		return not boost.Boost.Ready
	end
	return offer.crate ~= nil and not Monetization.Crate.Ready
end

-- Vague 66 (a218, L-210 point 1) : offre pas encore en vente : effet pas codé, produit pas créé sur le Creator
-- Hub (Id à 0), ou Ouvrir maintenant dont aucun palier n'est créé. Sa carte montre « Soon » à la place du prix, en
-- permanence, bouton visible (au clic, rien), pour qu'on ne la croie pas en panne.
local function notForSale(offer: Offer, id: number?): boolean
	if id == 0 or notReady(offer) then
		return true
	end
	local product = offer.product
	local tiers = if product then product.Tiers else nil
	if tiers == nil then
		return false
	end
	for _, tier in tiers do
		if tier.Id ~= 0 then
			return false
		end
	end
	return true
end

-- L-731 (Features.ServerLuckStairs, Shared/ServerLuckStairs) : palier de Server Luck qui doit tourner sur le serveur pour
-- acheter cette offre (×4 : ×2, ×8 : ×4), ou nil (autre offre, offre pas codée, interrupteur coupé). Le serveur décide.
-- L-950 (Features.RobuxCatalogL950, Monetization.ServerBoosts et DoubleLuck ; dans une table : une seule variable locale) :
-- Server Cash et Server Speed (produits à Server), gamepass ×2 Luck, et leurs modèles de carte de Clément hors de l'écran :
-- ReplicatedStorage.UI_Gamepasses_v26.Template_DoubleLuck (copie dans GamepassesSection.Grid),
-- ReplicatedStorage.UI_ServerBoosts_v26.Template_ServerLuck / _ServerCash / _ServerSpeed (copies dans BoostsSection.Grid).
-- Ces copies gardent l'image, les couleurs et la composition du modèle (ni icône ni teinte posées par le code) ; le code
-- n'écrit que les textes (TitleMult, Title, GainFrom, Gain, Effect, ItemName, Price et leurs ombres) et la visibilité de
-- GainFrom / GainArrow, de BuyButton / Owned et de GiftButton (caché : aucun don de ces offres). Seulement sur l'écran v26
-- (routes) et interrupteur allumé ; sinon le modèle de la section, comme toute autre offre.
local L950 = {
	FOLDERS = { Gamepasses = "UI_Gamepasses_v26", Boosts = "UI_ServerBoosts_v26" },
	PASS_TEMPLATE = "Template_DoubleLuck",
	LUCK_TEMPLATE = "Template_ServerLuck",
	KIND_TEMPLATE = "Template_Server%s",
	TITLE = "Server %s!",
}

-- Famille de boost du serveur de l'offre (« Cash », « Speed »), nil pour toute autre offre.
function L950.kind(offer: Offer): string?
	local product = offer.product
	return if product then (product :: any).Server else nil
end

-- Facteur de la famille qui tourne sur le serveur (attribut du Workspace posé par le serveur), nil sans.
function L950.running(kind: string): number?
	local spec = (Monetization :: any).ServerBoosts[kind]
	local value = if type(spec) == "table" then Workspace:GetAttribute(spec.Attribute) else nil
	return if type(value) == "number" and value == value and value > 1 then value else nil
end

-- Facteur en cours pour l'escalier de l'offre : celui de sa famille (Server Cash, Server Speed), sinon la Server Luck.
function L950.stairsRunning(offer: Offer): number?
	local kind = L950.kind(offer)
	if kind then
		return L950.running(kind)
	end
	return luckStairs.Running()
end

local function stairsNeed(offer: Offer): number?
	local product = offer.product
	if luckStairs == nil or product == nil or (product.Luck == nil and L950.kind(offer) == nil) or not product.Ready then
		return nil
	end
	return luckStairs.Need(offer.key)
end
-- Le palier qui manque d'après l'attribut ServerLuck du Workspace (posé par le serveur), ou nil.
local function stairsMissing(offer: Offer): number?
	if stairsNeed(offer) == nil then
		return nil
	end
	return luckStairs.Missing(offer.key, L950.stairsRunning(offer))
end

-- Cantin 11/12 (Features.ServerLuckHideNext) : carte ×4 / ×8 cachée tant que son palier ne tourne pas sur le serveur.
local function stairsHidden(offer: Offer): boolean
	return stairsNeed(offer) ~= nil and luckStairs.HideNext(offer.key, L950.stairsRunning(offer))
end

-- a485 (brief L-351 point 5, Monetization.ExtraStands.Gate : Features.ExtraStandsGate) : la carte +4 Displays seulement si
-- le serveur a vu les présentoirs bonus utilisables dans la boutique du joueur (attribut ExtraStandsReady ; dans le
-- Floor_2 : une fois l'étage acheté, Cantin le 25/11), ou si le gamepass est déjà possédé (carte « Owned ») ; Gate
-- coupé : toujours, comme avant.
local function extraStandsShown(offer: Offer): boolean
	local gate = Monetization.ExtraStands
	if offer.key ~= "ExtraStands" or not gate.Gate then
		return true
	end
	return localPlayer:GetAttribute(gate.Attribute) == true or owns(offer)
end

-- L-547 (Features.TrainingTiers, Monetization.TrainingCardKey) : une seule carte Training, celle du palier suivant le plus
-- haut possédé (attributs Pass<Clé> posés par le serveur ; achat hors jeu compris), « Owned » au dernier (×64) ; les
-- autres paliers sont cachés. Coupé : toutes les cartes, comme avant.
local passOwned = hasBought
local function trainingCard(): string?
	return Monetization.TrainingCardKey(passOwned)
end
local function trainingShown(offer: Offer): boolean
	if offer.pass == nil or not Monetization.IsTrainingTier(offer.key) then
		return true
	end
	return offer.key == trainingCard()
end
-- L-807 (Features.CashTiers, Monetization.CashCardKey) : une seule carte Cash, celle du palier suivant le plus haut possédé
-- (×2 → ×16), « Owned » au dernier ; les autres paliers cachés. Coupé : comme avant (×2 Cash seul, paliers pas Ready).
local function cashCard(): string?
	return Monetization.CashCardKey(passOwned)
end
local function cashShown(offer: Offer): boolean
	if offer.pass == nil or not Monetization.IsCashTier(offer.key) then
		return true
	end
	return offer.key == cashCard()
end

-- L-890 (Features.RobuxTierCards / RobuxTierCardsDev, lu à chaque rafraîchissement) : une seule carte Server Luck, celle du
-- prochain palier d'après le facteur qui tourne sur le serveur (attribut ServerLuck du Workspace) : le plus petit facteur
-- au-dessus ; au plus haut (×8 en cours) : le plus haut, qui se rachète pour prolonger. Le serveur garde sa règle (L-731).
-- Coupé : nil, les cartes comme avant.
local function tierCardsOn(): boolean
	return LiveFeatures.On("RobuxTierCards")
end
-- L-929 point 3 et L-935 points 14 et 20 (Features.RobuxShopFixes1612, lu à chaque appel) : VipFeatured achetable et VIP hors de
-- la grille, boutons « + » du HUD. Coupé : comme avant.
local function fixesOn(): boolean
	return LiveFeatures.On("RobuxShopFixes1612")
end
-- La carte VIP du haut est branchée et l'interrupteur allumé : la carte VIP n'est pas clonée dans GamepassesSection.
local function vipOnTop(): boolean
	local current = shop
	return current ~= nil and current.vipCard ~= nil and fixesOn()
end
local function luckCard(): string?
	if not tierCardsOn() then
		return nil
	end
	local value = Workspace:GetAttribute(Monetization.ServerLuck.Attribute)
	local running = if type(value) == "number" and value == value then value else 0
	local nextKey, nextLuck, topKey, topLuck = nil, math.huge, nil, -math.huge
	for _, offer in offers do
		local product = offer.product
		local luck = if product then product.Luck else nil
		if type(luck) == "number" then
			if luck > running and luck < nextLuck then
				nextKey, nextLuck = offer.key, luck
			end
			if luck > topLuck then
				topKey, topLuck = offer.key, luck
			end
		end
	end
	return nextKey or topKey
end
local function luckShown(offer: Offer): boolean
	local product = offer.product
	if product == nil or product.Luck == nil then
		return true
	end
	local key = luckCard()
	return key == nil or offer.key == key
end
-- L-890 : dernier palier possédé d'une échelle de gamepasses (Cash, Speed) : « MAX » à la place de « Owned » (seule la
-- carte du dernier palier peut être possédée et montrée, trainingShown et cashShown cachent les autres).
-- L-950 : de même une seule carte Server Cash et une seule carte Server Speed (RobuxTierCards), le prochain palier d'après
-- le facteur de la famille qui tourne ; au plus haut : le plus haut, qui se rachète pour prolonger. Coupé : nil.
function L950.card(kind: string): string?
	if not tierCardsOn() then
		return nil
	end
	local running = L950.running(kind) or 0
	local nextKey, nextFactor, topKey, topFactor = nil, math.huge, nil, -math.huge
	for _, offer in offers do
		local product: any = offer.product
		local factor = if product and product.Server == kind then product.ServerFactor else nil
		if type(factor) == "number" then
			if factor > running and factor < nextFactor then
				nextKey, nextFactor = offer.key, factor
			end
			if factor > topFactor then
				topKey, topFactor = offer.key, factor
			end
		end
	end
	return nextKey or topKey
end
function L950.shown(offer: Offer): boolean
	local kind = L950.kind(offer)
	if kind == nil then
		return true
	end
	local key = L950.card(kind)
	return key == nil or offer.key == key
end
-- Cartes montrées des deux familles (v2State : cartes refaites quand le facteur en cours change).
function L950.state(): string
	local out = Monetization.LuckCardKey(passOwned) or (if Monetization.LuckMultiplier(passOwned) > 2 then "-" else "") -- L-1035 : la carte Luck montrée aussi (passShown)
	for _, kind in (Monetization :: any).ServerBoosts.Kinds do
		out ..= L950.card(kind) or ""
	end
	return out
end
-- L-1035 (Features.LuckLadder) : une seule carte de Luck permanente, celle du palier suivant. Coupé : la ×2 Luck, comme avant, sauf
-- pour qui a déjà un palier plus haut (acheté avant la coupure, il compte toujours) : elle ne lui apporterait rien.
function L950.passShown(offer: Offer): boolean
	if offer.pass == nil or not Monetization.IsLuckPass(offer.key) then
		return true
	elseif Monetization.IsLuckTier(offer.key) then
		return offer.key == Monetization.LuckCardKey(passOwned)
	end
	return owns(offer) or Monetization.LuckMultiplier(passOwned) <= (offer.pass.LuckFactor or 1)
end
-- Modèle de Clément de l'offre (hors de l'écran) pour la section `tab`, ou nil (interrupteur coupé, modèle absent, autre offre).
function L950.template(tab: Tab, offer: Offer): GuiObject?
	if (Monetization :: any).ServerBoosts.Live ~= true then
		return nil
	end
	local name: string? = nil
	local kind = L950.kind(offer)
	if tab == "Gamepasses" and offer.pass ~= nil and Monetization.IsLuckPass(offer.key) then
		name = L950.PASS_TEMPLATE
	elseif tab == "Boosts" and kind then
		name = string.format(L950.KIND_TEMPLATE, kind)
	elseif tab == "Boosts" and offer.product and offer.product.Luck ~= nil then
		name = L950.LUCK_TEMPLATE
	end
	local folderName = (L950.FOLDERS :: any)[tab]
	local folder = if name and folderName then ReplicatedStorage:FindFirstChild(folderName) else nil
	local model = if folder and name then folder:FindFirstChild(name) else nil
	if folder and name == L950.PASS_TEMPLATE then
		model = folder:FindFirstChild(`Template_{offer.key}`) or model -- L-1035 : la carte de ce palier, si elle est posée
	end
	if name and model == nil then
		reportOnce(`l950:{name}`, `[RobuxShop] {folderName or "?"}.{name} introuvable dans ReplicatedStorage : {offer.key} garde le modèle de sa section`)
	end
	return if model and model:IsA("GuiObject") then model else nil
end

local MAX_TEXT = "MAX"
local function ladderTop(offer: Offer): boolean
	return offer.pass ~= nil and tierCardsOn() and (Monetization.IsTrainingTier(offer.key) or Monetization.IsCashTier(offer.key) or Monetization.IsLuckTier(offer.key))
end

-- L-1008, L-981 : modèles de carte de l'écran v38 (voir l'en-tête). Règle : l'offre affichée est l'offre vendue ; une offre sans
-- image juste n'emprunte jamais celle d'une autre.
RobuxShopController.Models = {
	TEMPLATE = "Template_%s",
	SHIELD = "Shield" :: Tab,
	DEALS = "Deals" :: Tab,
	V26 = "Template_Cash", -- modèle propre à la boutique v26 : l'écran n'est pas la v38
	LADDER = { Cash = "DoubleCash", Speed = "DoubleSpeed", Luck = "DoubleLuck" } :: { [string]: string }, -- carte ×2 de chaque échelle
}

-- Échelle de gamepasses de l'offre (« Cash », « Speed », « Luck »), nil pour toute autre offre.
function RobuxShopController.Models.ladder(offer: any): string?
	if offer.pass == nil then
		return nil
	end
	return if Monetization.IsCashTier(offer.key) then "Cash" elseif Monetization.IsTrainingTier(offer.key) then "Speed" elseif Monetization.IsLuckTier(offer.key) then "Luck" else nil
end

-- L'écran a-t-il un modèle par offre (Template_<Clé>) ? Template_OpenNow existe aussi sur la v26, à côté de Template_Cash.
function RobuxShopController.Models.screen(gui: Instance): boolean
	if gui:FindFirstChild(RobuxShopController.Models.V26, true) ~= nil then
		return false
	end
	for _, offer in offers do
		if gui:FindFirstChild(string.format(RobuxShopController.Models.TEMPLATE, offer.key), true) ~= nil then
			return true
		end
	end
	return false
end

-- Modèles d'une Grid par offre, et leur genre (Card.model).
function RobuxShopController.Models.routes(tab: Tab, grid: Instance): ({ [string]: GuiObject }, { [string]: string })
	local found: { [string]: GuiObject } = {}
	local kinds: { [string]: string } = {}
	for _, offer in offers do
		local model = grid:FindFirstChild(string.format(RobuxShopController.Models.TEMPLATE, offer.key))
		local kind = "own"
		local ladder = RobuxShopController.Models.ladder(offer)
		if model == nil and ladder and (tab == RobuxShopController.Models.DEALS or ladder == "Luck") then
			model = grid:FindFirstChild(string.format(RobuxShopController.Models.TEMPLATE, RobuxShopController.Models.LADDER[ladder]))
			kind = "family"
		end
		if model and model:IsA("GuiObject") then
			found[offer.key] = model
			kinds[offer.key] = kind
		end
	end
	return found, kinds
end

-- Section d'une offre, nil : pas montrée. Bouclier de base : ShieldSection si l'écran l'a, et seulement avec le modèle de sa durée
-- (Duration n'est jamais réécrite : une autre carte vendrait la mauvaise) ; sans ShieldSection, BoostsSection. Échelles de Cash, de
-- Speed et de Luck : DealsSection si elle a leur carte. Écran v38, offre sans carte : pas montrée (Clément 24/12), sauf ces échelles, avec un
-- Template qui a Icon, pour y mettre la leur.
function RobuxShopController.Models.tab(offer: any): Tab?
	local current = shop
	if current == nil then
		return offer.tab
	end
	local shield = offer.product ~= nil and offer.product.ShieldSeconds ~= nil
	local special = if shield then RobuxShopController.Models.SHIELD elseif RobuxShopController.Models.ladder(offer) then RobuxShopController.Models.DEALS else nil
	local home: Section? = nil
	for _, section in current.sections do
		if section.tab == special then
			if section.routes and section.routes[offer.key] then
				return special
			elseif shield then
				reportOnce(`model:{offer.key}`, `[RobuxShop] {string.format(RobuxShopController.Models.TEMPLATE, offer.key)} introuvable dans ShieldSection.Grid : {offer.key} n'est pas montré`)
				return nil
			end
		elseif section.tab == offer.tab then
			home = section
		end
	end
	if current.perOffer and home and not (home.routes and home.routes[offer.key]) and L950.template(offer.tab, offer) == nil then
		if RobuxShopController.Models.ladder(offer) == nil then
			return nil
		end
		local icon = if home.template then Find.path(home.template, "Icon") else nil
		if icon == nil or not (icon:IsA("ImageLabel") or icon:IsA("ImageButton")) then
			reportOnce(`model:{offer.key}`, `[RobuxShop] {offer.key} : ni {string.format(RobuxShopController.Models.TEMPLATE, offer.key)} ni Template avec Icon dans {home.frame.Name}.Grid : pas montré`)
			return nil
		end
	end
	return offer.tab
end

local function offersOf(current: Tab): { Offer }
	local list: { Offer } = {}
	for _, offer in offers do
		if RobuxShopController.Models.tab(offer) == current and (offer.key ~= "StarterPack" or starterOffered()) and extraStandsShown(offer) and trainingShown(offer) and cashShown(offer) and L950.passShown(offer) and luckShown(offer) and L950.shown(offer) and not stairsHidden(offer) and not Monetization.OfferHidden(offer.key) and not (offer.key == "OpenNow" and Monetization.OpenNowShopHidden()) and not (offer.key == VIP_KEY and vipOnTop()) then
			table.insert(list, offer)
		end
	end
	return list
end

local function starterOffer(): Offer?
	for _, offer in offers do
		if offer.key == "StarterPack" then
			return offer
		end
	end
	return nil
end

-- Écran ------------------------------------------------------------------------------------------

-- En capitales si le texte d'exemple de Clément l'est (« ×2 CASH »), sinon tel quel.
local function matchCase(sample: string, text: string): string
	if string.find(sample, "%a") ~= nil and sample == string.upper(sample) then
		return string.upper(text)
	end
	return text
end

-- Où écrire le texte d'un élément : lui-même s'il porte un texte (ou n'est pas un bouton), sinon son
-- premier TextLabel.
local function textHolder(element: Instance): Instance?
	if element:IsA("TextLabel") or element:IsA("TextBox") then
		return element
	end
	if element:IsA("TextButton") and (element :: TextButton).Text ~= "" then
		return element
	end
	return element:FindFirstChildWhichIsA("TextLabel", true)
end

local function setText(root: Instance, name: string, text: string)
	local element = Find.path(root, name)
	local holder = if element then textHolder(element) else nil
	if holder then
		local label = holder :: any
		local written = matchCase(label.Text, text)
		if label.Text ~= written then
			label.Text = written
		end
		-- L-927 point 1 (RobuxShopFixes1612) : écran v26, l'ombre du texte (frère F2R_Shadow_<Nom>, faite par l'outil de Clément)
		-- reçoit le même texte ; avant, elle gardait le texte d'exemple de la maquette, visible derrière.
		local parent = holder.Parent
		local shadow = if parent and fixesOn() then parent:FindFirstChild(SHADOW_PREFIX .. holder.Name) else nil
		if shadow and (shadow:IsA("TextLabel") or shadow:IsA("TextButton")) and (shadow :: any).Text ~= written then
			(shadow :: any).Text = written
		end
	end
end

local function guiObject(root: Instance, name: string): GuiObject?
	local found = Find.path(root, name)
	return if found and found:IsA("GuiObject") then found :: GuiObject else nil
end

local function setVisible(element: GuiObject?, visible: boolean)
	if element and element.Visible ~= visible then
		element.Visible = visible
	end
	-- 16/12 (Features.RobuxShopV26Fixes1612, lu à chaque appel) : écran v26, l'ombre d'un texte (sœur F2R_Shadow_<Nom>, faite par
	-- l'outil de Clément, même visibilité que son texte dans la maquette) suit le texte ; avant, un texte caché laissait son
	-- ombre noire seule (« 1x » sur Lock 10 min et Sleeping Guards). Coupé : comme avant.
	if element and (element:IsA("TextLabel") or element:IsA("TextButton")) and LiveFeatures.On("RobuxShopV26Fixes1612") then
		local parent = element.Parent
		local shadow = if parent then parent:FindFirstChild(SHADOW_PREFIX .. element.Name) else nil
		if shadow and shadow:IsA("GuiObject") and shadow.Visible ~= visible then
			shadow.Visible = visible
		end
	end
end

-- Clic sur un élément : Activated pour un bouton, sinon toucher ou clic gauche sur le cadre.
local function onClick(element: Instance?, handler: () -> ()): RBXScriptConnection?
	if element == nil then
		return nil
	end
	if element:IsA("GuiButton") then
		return Motion.Activated(element :: GuiButton):Connect(function()
			handler()
		end)
	end
	if element:IsA("GuiObject") then
		return (element :: GuiObject).InputBegan:Connect(function(input: InputObject)
			local inputType = input.UserInputType
			if inputType == Enum.UserInputType.MouseButton1 or inputType == Enum.UserInputType.Touch then
				handler()
			end
		end)
	end
	return nil
end

-- Image d'un Decal de Clément nommé `name` (ReplicatedStorage/Assets, sous-dossiers compris). Vague 65 (a216) :
-- tout Assets est lu en une seule passe à la première carte de l'écran branché (avant : une passe de tout Assets par
-- carte, à chaque ouverture), puis gardé jusqu'au prochain branchement (bind).
local decalTextures: { [string]: string }? = nil
local function decalTexture(name: string): string?
	local textures = decalTextures
	if textures == nil then
		local assets = ReplicatedStorage:FindFirstChild(ASSETS_FOLDER)
		if assets == nil then
			return nil
		end
		local read: { [string]: string } = {}
		for _, found in assets:GetDescendants() do
			if found:IsA("Decal") and read[found.Name] == nil and (found :: Decal).Texture ~= "" then
				read[found.Name] = (found :: Decal).Texture -- le premier, comme Find.all avant
			end
		end
		decalTextures = read
		textures = read
	end
	return (textures :: { [string]: string })[name]
end

-- Vague 63 (L-204) : ton `sample` d'une carte de couleur `base` (base éclaircie ou foncée), refait sur `color`.
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)
local function retone(sample: Color3, base: Color3, color: Color3): Color3
	local s = { sample.R, sample.G, sample.B }
	local b = { base.R, base.G, base.B }
	if s[1] + s[2] + s[3] >= b[1] + b[2] + b[3] then
		-- sample = base:Lerp(blanc, k) : k lu sur le canal qui a le plus de marge
		local room, k = 0, 0
		for i = 1, 3 do
			if 1 - b[i] > room then
				room = 1 - b[i]
				k = (s[i] - b[i]) / room
			end
		end
		return color:Lerp(WHITE, math.clamp(k, 0, 1))
	end
	-- sample = base:Lerp(noir, k)
	local most, k = 0, 0
	for i = 1, 3 do
		if b[i] > most then
			most = b[i]
			k = 1 - s[i] / most
		end
	end
	return color:Lerp(BLACK, math.clamp(k, 0, 1))
end

local function sameColor(a: Color3, b: Color3): boolean
	return math.abs(a.R - b.R) + math.abs(a.G - b.G) + math.abs(a.B - b.B) < 0.02
end

-- Carte clonée repeinte à la couleur de son offre : seulement si Clément a posé CardColor sur le Template
-- (couleur de départ), et seulement les tons de la carte (ses UIGradient) et ses Studs, enfants directs.
local function paintCard(frame: GuiObject, color: Color3?)
	local base = frame:GetAttribute(CARD_COLOR_ATTRIBUTE)
	if color == nil or typeof(base) ~= "Color3" then
		return
	end
	local from = base :: Color3
	frame:SetAttribute(CARD_COLOR_ATTRIBUTE, color)
	if sameColor(from, color) then
		return
	end
	for _, child in frame:GetChildren() do
		if child:IsA("UIGradient") then
			local gradient = child :: UIGradient
			local keypoints = {}
			for _, keypoint in gradient.Color.Keypoints do
				table.insert(keypoints, ColorSequenceKeypoint.new(keypoint.Time, retone(keypoint.Value, from, color)))
			end
			gradient.Color = ColorSequence.new(keypoints)
		elseif child.Name == "Studs" and child:IsA("ImageLabel") and sameColor((child :: ImageLabel).ImageColor3, from) then
			(child :: ImageLabel).ImageColor3 = color
		end
	end
end

-- Prix Roblox d'un Id (cache), demandé une fois en tâche de fond ; la carte se met à jour à l'arrivée.
local refreshCards: () -> ()
local function robloxPrice(id: number, isPass: boolean): number?
	if purchasesOff() then
		return nil -- 07/12 : achats fermés : aucun prix lu chez Roblox (comme sur le jeu TEST, où tous les Ids valent 0)
	end
	local known = prices[id]
	if known or fetching[id] then
		return known
	end
	fetching[id] = true
	task.spawn(function()
		local infoType = if isPass then Enum.InfoType.GamePass else Enum.InfoType.Product
		local ok, info = pcall(function(): any
			return MarketplaceService:GetProductInfoAsync(id, infoType)
		end)
		local price = if ok and type(info) == "table" then info.PriceInRobux else nil
		if type(price) == "number" then
			prices[id] = price
			refreshCards()
		else
			reportOnce(`price:{id}`, `[RobuxShop] prix de {id} pas lu chez Roblox ({if ok then "pas de PriceInRobux" else tostring(info)}) : {if PRICE_STRICT then `« {BUY_TEXT} » affiché` else "prix de la Config affiché"}`)
			task.delay(30, function()
				fetching[id] = nil -- nouvel essai à la prochaine mise à jour (V0 : 30 s)
			end)
		end
	end)
	return nil
end

-- L-617 (Monetization.TrainingPicker) : « ×A → ×B speed on the treadmill » de la carte de l'échelle (A = gain actuel, le
-- plus haut palier possédé ; B = celui du palier de la carte, le suivant : seul le plus haut compte, L-644) ; palier de
-- la carte possédé (le dernier, ×64) : « ×A speed on the treadmill ».
local function trainingEffect(pass: Pass): string
	local current = math.floor(Monetization.TrainingMultiplier(passOwned))
	if passOwned(pass.Key) then
		return string.format(TRAINING_EFFECT_TEXT.Max, current)
	end
	return string.format(TRAINING_EFFECT_TEXT.Gain, current, math.floor(pass.Multiplier or 1))
end

-- Montant d'un pack d'argent (revenu du joueur) ou de Speed (gain du tapis du serveur × trail) ; nil hors pack, ou pack de
-- Speed sans gain encore reçu.
function RobuxShopController.PackValue(product: any): number?
	if product.Minutes then
		-- Décision n° 4 (Features.RewardIncomeNoTemp) : le revenu sans les multiplicateurs temporaires posé par le serveur, celui
		-- du versement (Monetization.RewardIncomeAttribute) ; absent (coupé) : Income, comme avant.
		local income = numberAttribute(Monetization.RewardIncomeAttribute) or numberAttribute(INCOME_ATTRIBUTE)
		return Monetization.CashPackAmount(income or 0, product.Minutes)
	elseif product.SpeedMinutes then
		-- L-807 : montant du serveur (gain du tapis, attribut SpeedPackGain) en Speed affichée (× trail, comme le HUD) ; sans
		-- gain encore reçu : nil.
		local gain = numberAttribute(Monetization.SpeedPacks.GainAttribute)
		if gain == nil or gain <= 0 then
			return nil
		end
		local trail = numberAttribute(TRAIL_ATTRIBUTE)
		return Monetization.SpeedPackAmount(gain, product.SpeedMinutes) * (if trail and trail > 0 then trail else 1)
	end
	return nil
end

-- Le même, tel qu'affiché.
local function packAmount(product: Product): string?
	local value = RobuxShopController.PackValue(product)
	if value == nil then
		return nil
	end
	return if product.Minutes then Format.money(value) else Format.short(value)
end

local function effectOf(offer: Offer): string
	local pass = offer.pass
	if TRAINING_PICKER and pass and Monetization.IsTrainingTier(offer.key) then
		return trainingEffect(pass)
	end
	local product = offer.product
	if product == nil then
		return offer.effect
	end
	if product.Minutes or product.SpeedMinutes then
		local amount = packAmount(product)
		if amount == nil then
			return offer.effect
		end
		return string.format(if product.Minutes then CASH_PACK_TEXT else SPEED_PACK_TEXT, amount, offer.effect)
	end
	if product.Tiers then
		local remaining = openNowRemaining()
		if remaining == nil then
			return OPEN_NOW_TEXT.NoBox
		end
		if Monetization.OpenNowTier(remaining) == nil then
			return OPEN_NOW_TEXT.AlmostReady
		end
		return string.format(OPEN_NOW_TEXT.Waiting, offer.effect, duration(remaining))
	end
	return offer.effect
end

-- Vague 63 : textes propres à la v2 (lot de la caisse, minuteur et avantages du pack de départ).
-- Vague 73 (a253, L-242 point 3) : `price` = prix affiché, pour l'ancien prix et la remise du pack de départ.
local function refreshExtras(card: Card, price: number)
	local offer = card.offer
	local pack = offer.crate
	if pack then
		setText(card.frame, "Count", string.format(if pack.Count == 1 then CRATE_COUNT_TEXT.One else CRATE_COUNT_TEXT.Many, pack.Count))
		local old = guiObject(card.frame, "OldPrice")
		local full = Monetization.Crate.UnitPrice * pack.Count
		local discounted = full > pack.Price
		local holder = if old and discounted then textHolder(old) else nil
		if holder and (holder :: any).Text ~= tostring(full) then
			(holder :: any).Text = tostring(full)
		end
		setVisible(old, discounted)
		return
	end
	if offer.key == "StarterPack" and not card.cloned then
		local endsAt = numberAttribute(STARTER_ATTRIBUTE)
		setText(card.frame, "Timer", string.format(TIMER_TEXT, duration(if endsAt then endsAt - serverNow() else 0)))
		local starter = Monetization.StarterPack
		local seconds = starter.BoostSeconds
		local length = if seconds % 3600 == 0
			then string.format(PERK_TEXT.Hours, seconds // 3600)
			else string.format(PERK_TEXT.Minutes, math.floor(seconds / 60))
		setText(card.frame, "Perk1", string.format(PERK_TEXT.Boost, Monetization.CashBoost.Multiplier, length))
		setText(card.frame, "Perk2", starter.Tool)
		setText(card.frame, "Perk3", Format.money(starter.Cash))
		-- Vague 73 (a253, L-242 point 3) : ancien prix et remise (Monetization.StarterPack.OldPrice) ; cachés sans remise.
		local oldPrice = starter.OldPrice
		local discounted = oldPrice ~= nil and oldPrice > price and price > 0
		if oldPrice ~= nil and discounted then
			setText(card.frame, "OldPrice", tostring(math.floor(oldPrice)))
			setText(card.frame, "DiscountTag.DiscountLabel", string.format(DISCOUNT_TEXT, math.floor((1 - price / oldPrice) * 100 + 0.5)))
		end
		setVisible(guiObject(card.frame, "OldPrice"), discounted)
		setVisible(guiObject(card.frame, "DiscountTag"), discounted)
	end
end

-- 14/12 (L-890, boutique v8.6 ; Features.RobuxTierCardsV86) : voir l'en-tête. Dans une table (une seule variable locale).
local TIER_V86 = {
	TITLE = { Cash = "Cash!", Speed = "Speed!", PassLuck = "Luck!", Luck = "Server Luck!", ServerCash = "Server Cash!", ServerSpeed = "Server Speed!" },
	DOUBLE = "DOUBLE",
	POP_FROM = 1.06,
	POP_TIME = 0.2,
	seen = {} :: { [string]: string }, -- [échelle] = état de sa carte au dernier rafraîchissement (pop au changement)
}

-- Échelle de la carte (« Cash », « Speed », « Luck » : Server Luck, « PassLuck » : Luck permanente), palier montré à gauche (GainFrom),
-- palier de la carte (Gain) et MAX ; nil hors échelle.
function TIER_V86.ladder(offer: Offer): (string?, number, number, boolean)
	local pass = offer.pass
	if pass and Monetization.IsCashTier(offer.key) then
		return "Cash", Monetization.CashMultiplier(passOwned), pass.Multiplier or 1, owns(offer)
	elseif pass and Monetization.IsTrainingTier(offer.key) then
		return "Speed", Monetization.TrainingMultiplier(passOwned), pass.Multiplier or 1, owns(offer)
	elseif pass and Monetization.IsLuckTier(offer.key) then
		-- L-1035 : la Luck PERMANENTE du joueur, avant → après (« 2x → 4x ») ; avec ses boosts en cours, le total est dans la vue Odds.
		return "PassLuck", Monetization.LuckMultiplier(passOwned), pass.LuckFactor or 1, owns(offer)
	end
	local product = offer.product
	if product and type(product.Luck) == "number" then
		local value = Workspace:GetAttribute(Monetization.ServerLuck.Attribute)
		return "Luck", if type(value) == "number" and value == value and value > 1 then value else 1, product.Luck, false
	end
	-- L-950 : Server Cash et Server Speed, comme la Server Luck (facteur de la famille qui tourne → facteur de la carte).
	local kind = L950.kind(offer)
	if product and kind and type((product :: any).ServerFactor) == "number" then
		return `Server{kind}`, L950.running(kind) or 1, (product :: any).ServerFactor, false
	end
	return nil, 1, 1, false
end

-- 15/12 : cartes hors échelle, qui gardaient le texte d'exemple de la maquette. Pack d'argent ou de Speed : Gain = le montant
-- (« +$331K », « +230K Speed »), Effect = la durée seule ; sans montant connu (Speed sans gain reçu) : Gain caché.
-- ×2 Cash et ×2 Speed : « DOUBLE Cash! 1x → 2x » ; ×3 Luck : « ×3 Luck! 1x → 3x » (Luck P3 : la vraie somme) ; toute autre carte (Sleeping Guards,
-- Lock 10 min…) : Title = son nom, TitleMult, GainFrom, flèche et Gain cachés.
function TIER_V86.plain(card: Card)
	local frame = card.frame
	local offer = card.offer
	local product = offer.product
	if product and (product.Minutes or product.SpeedMinutes) then
		local amount = packAmount(product)
		setText(frame, "Gain", if amount == nil then "" elseif product.Minutes then `+{amount}` else `+{amount} Speed`)
		setVisible(guiObject(frame, "Gain"), amount ~= nil)
		setText(frame, "Effect", offer.effect)
		return
	end
	if Find.path(frame, "TitleMult") == nil then
		return
	end
	local mult: string? = nil
	local word = ""
	local gain = 1
	if product and product.X2 then
		mult, word, gain = TIER_V86.DOUBLE, `{product.X2}!`, 2
	elseif offer.key == "Luck3" then
		local factor = tonumber(string.match(offer.displayName, "%d+")) or 1
		mult, word, gain = `×{factor}`, "Luck!", factor
	end
	local ranked = mult ~= nil
	local from: number = 1
	if offer.key == "Luck3" then
		-- Luck P3 additive (validation finale de Cantin, 18/12 nuit ; étude ADDITIF.md section 6 : « 1x → 3x » est faux dès
		-- qu'un autre bonus est actif) : la vraie somme des ×N du joueur, maintenant → avec la dose (Shared/ChanceDetails.P3Sum,
		-- les lectures du tirage ; ×2 + ×3 = « 2x → 5x »). Interrupteur coupé (P3Sum nil) ou module absent : « 1x → 3x ».
		pcall(function()
			local details: any = (require :: any)(Shared:WaitForChild("ChanceDetails"))
			local parts = details.PartsOf(localPlayer)
			local now = details.P3Sum(parts)
			parts.Dose = gain
			local after = details.P3Sum(parts)
			if type(now) == "number" and type(after) == "number" then
				from, gain = now, after
			end
		end)
	end
	setText(frame, "TitleMult", mult or "")
	setText(frame, "Title", if ranked then word else offer.displayName)
	setText(frame, "GainFrom", `{from}x`)
	setText(frame, "Gain", `{gain}x`)
	setVisible(guiObject(frame, "TitleMult"), ranked)
	setVisible(guiObject(frame, "GainFrom"), ranked)
	setVisible(guiObject(frame, "GainArrow"), ranked)
	setVisible(guiObject(frame, "Gain"), ranked)
end

function TIER_V86.refresh(card: Card)
	local frame = card.frame
	-- L-950 : une copie d'un modèle de Clément hors de l'écran (card.foreign) reçoit toujours ses vrais textes, jamais ceux
	-- d'exemple (« DOUBLE », « 1x → 2x ») ; les autres cartes : comme avant (RobuxTierCards et RobuxTierCardsV86).
	-- L-1008 : de même une carte de l'écran v38 : le « ×2 » de son modèle devient le palier vendu.
	if not card.cloned or not (card.foreign == true or card.model ~= nil or (tierCardsOn() and LiveFeatures.On("RobuxTierCardsV86"))) then
		return
	end
	local ladder, from, gain, max = TIER_V86.ladder(card.offer)
	if ladder == nil and card.model ~= nil then
		return -- textes : RobuxShopController.Models.texts
	elseif ladder == nil then
		TIER_V86.plain(card)
		return
	end
	if Find.path(frame, "TitleMult") == nil then
		-- 16/12 (Features.RobuxShopV26Fixes1612) : carte d'échelle sans TitleMult (Template des gamepasses de la v26, sans Owned),
		-- dernier palier possédé : la règle MAX de Clément (L-890) sur ce qu'a la carte : Price « MAX », RobuxIcon caché,
		-- BuyButton montré (clic ignoré : buy() ne vend pas un gamepass possédé). Coupé : bouton caché, comme avant.
		-- Carte avec Owned (écrans d'avant) : son Owned « MAX » (refreshCard), inchangé.
		if max and card.owned == nil and LiveFeatures.On("RobuxShopV26Fixes1612") then
			setVisible(guiObject(frame, "RobuxIcon"), false)
			setVisible(card.buy, true)
			setText(frame, "Price", MAX_TEXT)
		end
		return
	end
	local function times(value: number): string
		return `{math.floor(value)}x`
	end
	-- L-1035 (Clément 24/12) : cartes v38 des trois échelles permanentes, reconnues à GainArrow : « DOUBLE Cash! », comme la v8.6.
	local plain = card.model ~= nil and not (card.offer.pass ~= nil and guiObject(frame, "GainArrow") ~= nil)
	setText(frame, "TitleMult", if gain == 2 and not max and not plain then TIER_V86.DOUBLE else `×{math.floor(gain)}`)
	setText(frame, "Title", if not plain then TIER_V86.TITLE[ladder] elseif ladder == "PassLuck" then "Luck" else ladder) -- v38 : « ×2 CASH », sans « ! »
	setText(frame, "Gain", times(gain))
	setText(frame, "GainFrom", times(from))
	-- Dernier palier possédé : « MAX », bouton voilé et sans achat. Server Luck au plus haut en cours : pas de « 8x → 8x ».
	local hideFrom = max or from >= gain
	setVisible(guiObject(frame, "GainFrom"), not hideFrom)
	setVisible(guiObject(frame, "GainArrow"), not hideFrom)
	setVisible(guiObject(frame, "RobuxIcon"), not max)
	setVisible(guiObject(frame, "DisabledVeil"), max)
	local maxGain = guiObject(frame, "MaxGain")
	if maxGain then -- L-1035 : au MAX, « 64x » centré à la place de « 32x → 64x »
		setText(frame, "MaxGain", times(gain))
		setVisible(maxGain, max)
		setVisible(guiObject(frame, "Gain"), not max)
	end
	if max then
		setVisible(card.owned, false)
		setVisible(card.buy, true)
		setText(frame, "Price", MAX_TEXT)
	end
	local state = `{card.offer.key}{if max then ":max" else ""}`
	local before = TIER_V86.seen[ladder]
	TIER_V86.seen[ladder] = state
	if before ~= nil and before ~= state and not Motion.IsReduced() then
		Motion.Pop(frame, TIER_V86.POP_FROM, TweenInfo.new(TIER_V86.POP_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
	end
end

-- L-981 (Clément 23/12 ; Features.RobuxPriceCenter, lu à chaque rafraîchissement) : la carte d'une échelle change de prix avec le
-- palier (19 à 799), alors que l'icône Robux et le chiffre sont posés pour celui de la maquette. Tous deux sont centrés ensemble
-- dans leur cadre (Content, large comme le bouton), écart et hauteurs de Clément gardés, réduits du même facteur s'il manque de
-- la place. Tout en Scale : rien à refaire quand la taille de l'écran change ou que le bouton grossit au survol. Texte sans
-- chiffre (« Buy », « Soon », « MAX »…), icône cachée ou interrupteur coupé : les places de Clément.
RobuxShopController.PriceFit = {
	-- Marge de chaque côté, en largeurs du bouton : 6 px sur le plus petit (79 px, boutique v26 sur un écran de 667 de large).
	MARGIN = 0.076,
	SLACK = 0.25, -- place en plus dans le cadre du prix (en hauteurs de texte) : TextScaled ne réduit jamais le chiffre
	MEASURE = 100, -- taille de texte de la mesure
	RETRY = 30, -- s avant un nouvel essai si la mesure échoue
	ratios = {} :: { [string]: number }, -- largeur du texte / taille du texte
	asked = {} :: { [string]: boolean },
}

function RobuxShopController.PriceFit.parts(card: any): any
	if card.priceParts ~= nil then
		return card.priceParts
	end
	card.priceParts = false
	local price = if card.buy then Find.path(card.buy, "Price") else nil
	local content = if price then price.Parent else nil
	local icon = if content then content:FindFirstChild("RobuxIcon") else nil
	if price == nil or not price:IsA("TextLabel") or content == nil or not content:IsA("GuiObject") or icon == nil or not icon:IsA("GuiObject") then
		return false
	end
	local function part(object: GuiObject): any
		return { object = object, position = object.Position, size = object.Size }
	end
	local shadow = content:FindFirstChild(SHADOW_PREFIX .. price.Name)
	local stroke = price:FindFirstChildOfClass("UIStroke")
	-- Contour de l'icône (écran v26 : copies décalées dans RobuxIcon) : ce qui dépasse à sa gauche, en largeurs d'icône.
	local over = 0
	for _, child in icon:GetChildren() do
		if child:IsA("GuiObject") then
			over = math.max(over, -child.Position.X.Scale)
		end
	end
	card.priceParts = {
		content = content,
		price = part(price),
		icon = part(icon),
		shadow = if shadow and shadow:IsA("GuiObject") then part(shadow) else nil,
		stroke = if stroke then stroke.Thickness else 0, -- en tailles de texte (StrokeSizingMode ScaledSize, les deux écrans)
		over = over,
	}
	return card.priceParts
end

-- Largeur de `text` en tailles de texte, ou nil tant qu'elle n'est pas mesurée (en tâche de fond, une fois par texte ; les
-- cartes sont replacées à l'arrivée).
function RobuxShopController.PriceFit.ratio(font: Font, text: string): number?
	local fit: any = RobuxShopController.PriceFit
	local key = `{font.Family}|{font.Weight.Name}|{text}`
	if fit.ratios[key] == nil and not fit.asked[key] then
		fit.asked[key] = true
		task.spawn(function()
			local ok, bounds = pcall(function(): any
				local params = Instance.new("GetTextBoundsParams")
				params.Text = text
				params.Font = font
				params.Size = fit.MEASURE
				params.Width = fit.MEASURE * 100 -- jamais de retour à la ligne
				return game:GetService("TextService"):GetTextBoundsAsync(params)
			end)
			if not ok or bounds.X <= 0 then
				reportOnce(`width:{key}`, `[RobuxShop] largeur du prix {text} pas mesurée ({tostring(bounds)}) : pas centré`)
				task.delay(fit.RETRY, function()
					fit.asked[key] = nil
				end)
				return
			end
			fit.ratios[key] = bounds.X / fit.MEASURE
			local current = shop
			if current then
				for _, card in current.cards do
					fit.refresh(card)
				end
			end
		end)
	end
	return fit.ratios[key]
end

function RobuxShopController.PriceFit.refresh(card: any)
	local fit: any = RobuxShopController.PriceFit
	if TIER_V86.ladder(card.offer) == nil and card.model ~= "common" then -- L-1008 : Template porte le prix d'une autre offre
		return
	end
	local parts = fit.parts(card)
	if not parts then
		return
	end
	local price, icon, shadow = parts.price, parts.icon, parts.shadow
	local text: string = price.object.Text
	local ratio: number? = nil
	if LiveFeatures.On("RobuxPriceCenter") and string.match(text, "^%d+$") ~= nil and icon.object.Visible then
		ratio = fit.ratio(price.object.FontFace, text)
	end
	local area = parts.content.AbsoluteSize
	if ratio and (area.X <= 0 or area.Y <= 0) then
		-- Carte pas encore mise en page (tout juste clonée) : ses proportions à la première taille reçue.
		if not parts.waiting then
			parts.waiting = true
			parts.content:GetPropertyChangedSignal("AbsoluteSize"):Once(function()
				parts.waiting = false
				fit.refresh(card)
			end)
		end
		return
	end
	local wanted = if ratio then text else nil
	if card.priceFor == wanted then
		return
	end
	card.priceFor = wanted
	if ratio == nil then
		for _, part in { price, icon, shadow } :: { any } do
			part.object.Position, part.object.Size = part.position, part.size
		end
		return
	end
	-- Largeurs en parts de Content : bord de l'icône, icône, écart, chiffre, puis contour et ombre du chiffre.
	local textSize = price.size.Y.Scale * area.Y / area.X
	local iconWidth = icon.size.X.Scale
	local lead = parts.over * iconWidth
	local gap = price.position.X.Scale - icon.position.X.Scale - iconWidth
	local shift = if shadow then shadow.position.X.Scale - price.position.X.Scale else 0
	local total = lead + iconWidth + gap + ratio * textSize + parts.stroke * textSize + math.max(0, shift)
	local k = math.min(1, (1 - 2 * fit.MARGIN) / total)
	local left = (1 - total * k) / 2
	local priceX = left + (lead + iconWidth + gap) * k
	local priceWidth = (ratio + fit.SLACK) * textSize * k
	local function place(part: any, x: number, width: number)
		local height = part.size.Y.Scale
		part.object.Position = UDim2.fromScale(x, part.position.Y.Scale + height * (1 - k) / 2)
		part.object.Size = UDim2.fromScale(width, height * k)
	end
	place(icon, left + lead * k, iconWidth * k)
	place(price, priceX, priceWidth)
	if shadow then
		place(shadow, priceX + shift * k, priceWidth)
	end
end

-- Textes d'une carte de l'écran v38, à la place de ItemName et Effect de la Config. Modèle de l'offre : ceux de Clément, sauf le
-- montant d'un pack (« +$432K », celui que le serveur verse). Template : nom et effet de l'offre ; ce qui ne vaut que pour l'offre
-- de Clément (Title, BestValue) est caché. Palier d'une échelle avec TitleMult : TIER_V86.refresh ; sans TitleMult (petite carte
-- « ×2 LUCK » de GamepassesSection prise pour un autre palier) : son nom.
function RobuxShopController.Models.texts(card: any)
	local frame, offer = card.frame, card.offer
	local product = offer.product
	local common = card.model == "common"
	if card.model == "family" and Find.path(frame, "TitleMult") == nil then
		setText(frame, "ItemName", offer.displayName)
	end
	if common then
		setText(frame, "ItemName", (string.gsub(offer.displayName, " of %a+$", ""))) -- « 30 Minutes of Cash » : « 30 MINUTES », comme ses voisines
		setVisible(guiObject(frame, "Title"), false)
		setVisible(guiObject(frame, "BestValue"), false)
	end
	if product and (product.Minutes or product.SpeedMinutes) then
		local amount = packAmount(product)
		setText(frame, "Effect", if amount then `+{amount}` else offer.effect)
	elseif common then
		setText(frame, "Effect", effectOf(offer))
	end
end

local function refreshCard(card: Card)
	local offer = card.offer
	local id, isPass, configPrice = purchaseOf(offer)
	-- Vitrine : jamais de lecture chez Roblox, le prix de la Config.
	local fetched = if liveFor(offer) and id and id ~= 0 then robloxPrice(id, isPass) else nil
	local price = fetched or configPrice
	-- L-617 (Monetization.PriceStrict) : offre en vente dont le prix n'est pas lu chez Roblox : « Buy » (strictBuy), jamais
	-- le prix de la Config. Ouvrir maintenant sans colis (id nil) : le prix Roblox de son premier palier créé.
	local strictBuy = false
	if PRICE_STRICT and liveFor(offer) then
		local shownId = id
		local tiers = if id == nil and offer.product then (offer.product :: Product).Tiers else nil
		if tiers then
			for _, tier in tiers do
				if tier.Id ~= 0 then
					shownId = tier.Id
					break
				end
			end
		end
		if shownId and shownId ~= 0 then
			local known = if shownId == id then fetched else robloxPrice(shownId, false)
			if known then
				price = known
			else
				strictBuy = true
			end
		end
	end
	if card.model ~= nil then
		RobuxShopController.Models.texts(card)
	elseif offer.displayName ~= "" then
		setText(card.frame, "ItemName", offer.displayName)
	end
	if card.cloned and card.model == nil then
		-- Vague 73 (a253, L-243 b) : Effect de nouveau visible dans les cartes de la v2 (cartes clonées seulement :
		-- Featured et les boutons de la caisse gardent leurs textes).
		setText(card.frame, "Effect", effectOf(offer))
	end
	local soonUntil = card.soonUntil
	local unsold = notForSale(offer, id) -- vague 66 (a218) : « Soon » en permanence
	if PURCHASES_OFF then
		setText(card.frame, "Price", TEST_TEXT) -- a500 : jeu TEST, jamais de prix ni de « Soon »
	elseif purchasesOff() then
		setText(card.frame, "Price", TEST_TEXT) -- 07/12 : achats fermés (client du jeu DEV publié sans l'état du serveur)
	elseif unsold then
		setText(card.frame, "Price", SOON_TEXT)
	elseif soonUntil and os.clock() < soonUntil then
		setText(card.frame, "Price", card.soonText or SOON_TEXT)
	else
		card.soonUntil = nil
		card.soonText = nil
		setText(card.frame, "Price", if strictBuy then BUY_TEXT else tostring(math.floor(price)))
	end
	-- L-731 : palier de Server Luck manquant : « Needs ×N » à la place du prix et carte
	-- grisée ; rendue (prix, CardColor de l'offre) dès que le palier tourne. Jeu TEST ou achats fermés : leur texte reste. Chef code 10/12 soir : une offre pas encore en vente (Id à 0, « Soon ») garde « Soon » : on ne
	-- promet pas un achat qui n'existe pas (banc v1cand).
	-- L-890 (RobuxTierCards) : jamais de carte verrouillée ; la seule carte montrée est le palier suivant (l'achat passe
	-- toujours par le serveur, qui revérifie).
	local missing = if tierCardsOn() then nil else stairsMissing(offer)
	if missing and not unsold and not PURCHASES_OFF and not purchasesOff() then
		setText(card.frame, "Price", string.format(Monetization.ServerLuck.Stairs.LockedText, missing))
	end
	if card.cloned and (missing ~= nil) ~= (card.locked == true) then
		card.locked = missing ~= nil
		paintCard(card.frame, if missing then Monetization.ServerLuck.Stairs.LockedColor else offer.color)
	end
	if card.buy ~= card.frame then
		local owned = owns(offer)
		-- Vague 71 (a238, L-213 point 1b) : Ouvrir maintenant garde son bouton sans objet à ouvrir (premier palier).
		local tiered = offer.product ~= nil and (offer.product :: Product).Tiers ~= nil
		setVisible(card.owned, owned)
		setVisible(card.buy, not owned and (id ~= nil or unsold or tiered))
		local ownedBox = card.owned
		if owned and card.cloned and ownedBox and ladderTop(offer) then
			-- L-890 : le texte du cadre Owned de Clément (lui-même ou son premier TextLabel), sur cette copie seulement.
			-- L-1035 : OwnedLabel d'abord (petite carte ×2 LUCK de la v38 : son premier TextLabel est l'ombre du texte).
			setText(ownedBox, "OwnedLabel", MAX_TEXT)
			local holder = (if Find.path(ownedBox, "OwnedLabel") then nil else textHolder(ownedBox)) :: any
			if holder then
				local written = matchCase(holder.Text, MAX_TEXT)
				if holder.Text ~= written then
					holder.Text = written
				end
			end
		end
	end
	TIER_V86.refresh(card) -- 14/12 (L-890, RobuxTierCardsV86) : carte v8.6 d'une échelle ; sans TitleMult ou coupé : rien
	-- L-981 : prix d'une carte à paliers centré avec son icône (dernier texte de Price écrit). pcall : ce placement ne doit jamais
	-- empêcher la carte de se vendre.
	local placed, why = pcall(function(): any
		RobuxShopController.PriceFit.refresh(card)
		return nil
	end)
	if not placed then
		reportOnce("pricefit", `[RobuxShop] prix pas centré : {why}`)
	end
	refreshExtras(card, price)
	RobuxShopController.Gift.refresh(card) -- Cantin 18/12 : bouton cadeau montré seulement sur une offre offrable (coupé : caché)
end

local function clearCards(current: Shop)
	for _, card in current.cards do
		if card.cloned then
			card.frame:Destroy()
		end
	end
	table.clear(current.cards)
end

-- Pas d'achat possible (vitrine, Id à 0) : « Soon » à la place du prix, puis le prix de nouveau.
local function showSoon(card: Card, text: string?)
	card.soonUntil = os.clock() + SOON_DURATION
	card.soonText = text
	refreshCard(card)
	task.delay(SOON_DURATION, function()
		local current = shop
		if isOpen and current and table.find(current.cards, card) then
			refreshCard(card)
		end
	end)
end

-- Vague 63 (L-204 point 2) : lueur d'achat d'a209 (Controllers/UI/PurchaseGlow), si elle existe.
local function showPurchaseGlow()
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("PurchaseGlow") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return
	end
	local ok, glow = pcall(require :: any, module) -- module d'a209, peut-être absent : pas de require statique
	local show = if ok and type(glow) == "table" then (glow :: any).Show else nil
	if type(show) == "function" then
		local shown, err = pcall(show)
		if not shown and IS_STUDIO then
			warn(`[RobuxShop] PurchaseGlow.Show : {err}`)
		end
	end
end

-- 26/12 (Features.TeamTestPurchases, attribut posé par MonetizationService) : dans Studio, place du DEV, l'achat est demandé au serveur,
-- qui le livre sans Robux ; aucune fenêtre de Roblox. Vrai : demandé. Ailleurs : faux, l'appelant ouvre la fenêtre, comme avant.
function RobuxShopController.TestBuy(id: number, isPass: boolean): boolean
	if Workspace:GetAttribute("TestPurchases") ~= true then
		reportOnce("essai", "[RobuxShop] achats d'essai coupés sur ce serveur (Features.TeamTestPurchases, ou serveur pas vu dans Studio) : fenêtre de Roblox")
		return false
	end
	local ok, err = pcall(function()
		(require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any).Client.TestPurchase:Fire(id, isPass)
	end)
	if not ok then
		warn(`[RobuxShop] TestPurchase ({id}) : {err}`)
	end
	return true
end

local function buy(card: Card)
	local offer = card.offer
	if PURCHASES_OFF then
		reportOnce("test", `[RobuxShop] jeu TEST (Config/ProductIds.PurchasesDisabled) : pas d'achat, « {TEST_TEXT} »`)
		return
	end
	if purchasesOff() then
		return -- 07/12 : jeu DEV publié, état du serveur pas reçu ou profil reçu en retard (dit une fois, purchasesOff)
	end
	if Monetization.ServerOfferHidden(offer.key) then
		return -- L-984 : offre de serveur retirée à chaud, carte pas encore refaite (au plus REFRESH_INTERVAL s)
	end
	local id, isPass = purchaseOf(offer)
	local product = offer.product
	if id == nil and product and product.Tiers and not notForSale(offer, id) then
		-- Vague 71 (a238, L-213 point 1b) : Ouvrir maintenant sans palier à acheter : on dit pourquoi, rien de vendu.
		showSoon(card, if openNowRemaining() then OPEN_NOW_TEXT.AlmostReadyPrice else OPEN_NOW_TEXT.NoItemPrice)
		return
	end
	if id == nil or owns(offer) then
		return -- rien à acheter (Ouvrir maintenant sans colis, gamepass possédé) : bouton caché, clic tardif ignoré
	end
	if not liveFor(offer) then
		reportOnce("preview", `[RobuxShop] vitrine (Features.RobuxShop = false, RobuxShopPreview = true) : pas d'achat, « {SOON_TEXT} » à la place du prix`)
		showSoon(card)
		return
	end
	if notReady(offer) then
		reportOnce(`ready:{offer.key}`, `[RobuxShop] {offer.key} : effet pas encore codé côté serveur (Ready = false) : pas d'achat`)
		showSoon(card)
		return
	end
	-- L-731 (Features.ServerLuckStairs) : ×4 et ×8 Server Luck : la fenêtre d'achat est ouverte par le serveur (remote
	-- PromptServerLuck), qui la refuse et le dit tant que le palier ne tourne pas ; carte verrouillée : demande quand même
	-- (le serveur décide et répond par son message), ni lueur ni fenêtre ici.
	local viaStairs = stairsNeed(offer) ~= nil
	if viaStairs and stairsMissing(offer) ~= nil then
		local ok, err = pcall(function()
			local Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
			Net.Client.PromptServerLuck:Fire(offer.key)
		end)
		if not ok and IS_STUDIO then
			warn(`[RobuxShop] PromptServerLuck ({offer.key}) : {err}`)
		end
		return
	end
	if id == 0 then
		reportOnce(`id0:{offer.key}`, `[RobuxShop] {offer.key} : Id à 0 dans Config/Monetization (pas encore créé sur le Creator Hub) : pas d'achat`)
		showSoon(card)
		return
	end
	-- 01/12 (L-583) : chance du serveur et dose Luck3 (elles changent les chances d'objets au hasard) : fenêtre d'achat
	-- seulement si le SERVEUR a lu la règle Roblox du compte et qu'elle les permet (attribut PaidRandomItems de
	-- MonetizationService ; absent : pas encore lue, on réessaie au clic suivant).
	-- L-950, L-1035 : de même les gamepasses de Luck permanente (ils changent les chances d'objets au hasard).
	if (product and (product.Luck ~= nil or offer.key == "Luck3")) or Monetization.IsLuckPass(offer.key) then
		local policy = localPlayer:GetAttribute("PaidRandomItems")
		if policy ~= "allowed" then
			reportOnce(`policy:{offer.key}:{tostring(policy)}`, `[RobuxShop] {offer.key} : règle des objets payants au hasard « {tostring(policy)} » (serveur) : pas d'achat`)
			showSoon(card, if policy == "restricted" then POLICY_TEXT.Restricted else POLICY_TEXT.Retry)
			return
		end
	end
	-- 25/12 (relecture des achats) : un palier de Luck ne se vend qu'une fois la réponse de Roblox reçue pour toute l'échelle : qui a
	-- payé la ×2 199 R$ a la ×8, et son profil ne le dit pas encore dans ses premières secondes. Joueur local de Studio (UserId
	-- négatif) : jamais lu, il achète quand même.
	if localPlayer.UserId > 0 and Monetization.IsLuckTier(offer.key) then
		for _, step in Monetization.LuckTiers.Ladder do
			if Monetization.PassByKey[step.Key].Id ~= 0 and localPlayer:GetAttribute("PassKnown" .. step.Key) ~= true then
				reportOnce(`connu:{offer.key}`, `[RobuxShop] {offer.key} : possession de {step.Key} pas encore dite par Roblox : pas d'achat`)
				showSoon(card, POLICY_TEXT.Retry)
				return
			end
		end
	end
	-- a485 (L-351, Cantin le 25/11) : +4 Displays avec Monetization.ExtraStands.Gate, fenêtre d'achat ouverte par le
	-- serveur, qui la refuse tant que l'étage de la boutique n'est pas acheté (MonetizationService, remote
	-- PromptExtraStands) ; lueur seulement si le serveur a dit oui à la carte (attribut), sinon elle resterait Timeout s.
	local viaServer = isPass and offer.key == "ExtraStands" and Monetization.ExtraStands.Gate
	if not viaServer and not viaStairs and RobuxShopController.TestBuy(id, isPass) then
		return
	end
	local testing = Workspace:GetAttribute("TestPurchases") == true -- 26/12 : le serveur livre sans fenêtre : rien à attendre
	if not testing and (not viaServer or localPlayer:GetAttribute(Monetization.ExtraStands.Attribute) == true) then
		showPurchaseGlow()
	end
	if SpendFx ~= nil and not testing then
		SpendFx.Ask(`Robux:{id}`, card.buy) -- lot D (F-063) : bouton retenu pour la gerbe, rien sans l'interrupteur
	end
	local ok, err = pcall(function()
		if viaServer then
			local Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
			Net.Client.PromptExtraStands:Fire()
		elseif viaStairs then
			local Net = require(Shared:WaitForChild("Net"):WaitForChild("Net")) :: any
			Net.Client.PromptServerLuck:Fire(offer.key) -- L-731 : le serveur revérifie le palier, puis ouvre la fenêtre
		elseif isPass then
			MarketplaceService:PromptGamePassPurchase(localPlayer, id)
		else
			MarketplaceService:PromptProductPurchase(localPlayer, id)
		end
	end)
	if not ok and IS_STUDIO then
		warn(`[RobuxShop] fenêtre d'achat de {offer.key} ({id}) : {err}`)
	end
end

-- L-617 : achat d'un palier depuis la vue de tous les paliers, par le même chemin qu'une carte de gamepass (jeu TEST,
-- vitrine, Id 0 ou déjà possédé : rien ; la ligne montre déjà pourquoi), puis la fenêtre d'achat de Roblox.
local function buyTier(key: string)
	if PURCHASES_OFF then
		reportOnce("test", `[RobuxShop] jeu TEST (Config/ProductIds.PurchasesDisabled) : pas d'achat, « {TEST_TEXT} »`)
		return
	end
	if purchasesOff() then
		return -- 07/12 : jeu DEV publié, état du serveur pas reçu ou profil reçu en retard (dit une fois, purchasesOff)
	end
	local pass = Monetization.PassByKey[key]
	if pass == nil or not Monetization.IsTrainingTier(key) or passOwned(key) then
		return
	end
	if not LIVE then
		reportOnce("preview", `[RobuxShop] vitrine (Features.RobuxShop = false, RobuxShopPreview = true) : pas d'achat, « {SOON_TEXT} » à la place du prix`)
		return
	end
	if pass.Id == 0 then
		reportOnce(`id0:{key}`, `[RobuxShop] {key} : Id à 0 dans Config/Monetization (pas encore créé sur le Creator Hub) : pas d'achat`)
		return
	end
	if RobuxShopController.TestBuy(pass.Id, true) then
		return
	end
	showPurchaseGlow()
	local ok, err = pcall(function()
		MarketplaceService:PromptGamePassPurchase(localPlayer, pass.Id)
	end)
	if not ok and IS_STUDIO then
		warn(`[RobuxShop] fenêtre d'achat de {key} ({pass.Id}) : {err}`)
	end
end

local TIERS_API: TiersApi = {
	owned = passOwned,
	price = function(id: number): number?
		return if LIVE and not purchasesOff() then robloxPrice(id, true) else nil
	end,
	buy = buyTier,
	unavailable = function(): string?
		if purchasesOff() then
			return TEST_TEXT
		end
		return if LIVE then nil else SOON_TEXT
	end,
	displayOrder = nil,
}

-- L-617 : ouvre la vue de tous les paliers (au-dessus de l'écran de la boutique pour la version grise du code).
local function openTiers()
	local tiers = trainingTiersView()
	local current = shop
	if tiers == nil or not isOpen or current == nil then
		return
	end
	TIERS_API.displayOrder = current.gui.DisplayOrder
	tiers.Open(TIERS_API)
end

local function refreshTiers()
	local tiers = if TRAINING_PICKER then tiersView else nil
	if tiers and tiers.IsOpen() then
		tiers.Refresh()
	end
end

local function closeTiers()
	local tiers = tiersView
	if tiers then
		tiers.Close()
	end
end

-- L-583 : zone des chances montrées d'abord : celle où se trouve le joueur (ZoneGateController, frère lu au Start avec
-- l'interrupteur), sinon la dernière traversée pendant la session ; nil : la vue part de la zone 1.
local zoneSource: any = nil
local lastZone: number? = nil
local function playerZone(): number?
	local zones = zoneSource
	if zones ~= nil and type(zones.GetZone) == "function" then
		local ok, value = pcall(zones.GetZone)
		if ok and type(value) == "number" and value >= 1 then
			lastZone = value
		end
	end
	return lastZone
end

local CHANCE_API: ChanceApi = {
	zone = playerZone,
	displayOrder = nil,
	scroller = function(): ScrollingFrame?
		return if shop then shop.list else nil -- L-1050 point 9 : ne défile plus derrière la vue
	end,
}

-- L-583 : ouvre la vue des chances de l'offre `key` (au-dessus de l'écran de la boutique pour la version grise du code).
local function openChances(key: string)
	local chances = chanceDetailsView()
	local current = shop
	if chances == nil or not isOpen or current == nil then
		return
	end
	CHANCE_API.displayOrder = current.gui.DisplayOrder
	chances.Open(key, CHANCE_API)
end

local function refreshChances()
	local chances = if CHANCE_VIEW then chanceView else nil
	if chances and chances.IsOpen() then
		chances.Refresh()
	end
end

local function closeChances()
	local chances = chanceView
	if chances then
		chances.Close()
	end
end

-- L-583 : ChancesButton (Clément) montré sur les offres au hasard seulement (RobuxShop/ChanceView.Concerns), caché ailleurs
-- et interrupteur coupé ; absent : un bouton gris du code (Scale, au moins 44 px de haut, attribut CodeFallback), en bas à
-- gauche d'une carte (la place de TiersButton, jamais sur la même carte) ou en haut à droite de Crate, au-dessus de tout
-- ce que le cadre contient (ZIndex : T-618). Renvoie la connexion du clic (à garder pour Crate, qui n'est pas cloné).
local function bindChancesButton(frame: GuiObject, key: string, onCrate: boolean): RBXScriptConnection?
	local chances = if CHANCE_VIEW then chanceDetailsView() else nil
	local button = guiObject(frame, CHANCES_BUTTON)
	local product = Monetization.ProductByKey[key]
	local luckOffer = key == "Luck3" or Monetization.IsLuckPass(key) or (product ~= nil and type(product.Luck) == "number")
	if chances == nil or not chances.Concerns(key) or (LUCK_ODDS_HIDDEN and luckOffer and not onCrate) then
		setVisible(button, false)
		return nil
	end
	if button == nil then
		local made = Instance.new("TextButton")
		made.Name = CHANCES_BUTTON
		if onCrate then
			made.AnchorPoint = Vector2.new(1, 0)
			made.Position = UDim2.fromScale(0.98, 0.02)
			made.Size = UDim2.fromScale(0.2, 0.1)
		else
			-- Cantin 14/12 : petit, en bas à gauche, sur le bas de l'icône, sans cacher le texte d'effet (qui commence
			-- à 20 % de la largeur de la carte) ; avant : 45 % × 12 %, il couvrait « Rarer boxes… ».
			made.AnchorPoint = Vector2.new(0, 1)
			made.Position = UDim2.fromScale(0.02, 0.97)
			made.Size = UDim2.fromScale(0.12, 0.2)
		end
		local top = 10
		for _, d in frame:GetDescendants() do
			local z = if d:IsA("GuiObject") then (d :: any).ZIndex else nil
			if type(z) == "number" and z > top then
				top = z
			end
		end
		made.ZIndex = top + 1
		made.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
		made.TextColor3 = Color3.fromRGB(255, 255, 255)
		made.TextScaled = true
		made.Font = Enum.Font.GothamBold
		made.Text = CHANCES_BUTTON_TEXT
		made:SetAttribute(CODE_FALLBACK_ATTRIBUTE, true)
		local minSize = Instance.new("UISizeConstraint")
		minSize.MinSize = Vector2.new(if Monetization.ChanceDrop == true then 44 else 0, 44) -- L-885 : pastille, tap de 44 px
		minSize.Parent = made
		made.Parent = frame
		button = made
	else
		setText(frame, CHANCES_BUTTON, CHANCES_BUTTON_TEXT)
	end
	setVisible(button, true)
	return onClick(button, function()
		openChances(key)
	end)
end

-- L-617 : TiersButton de la carte (Clément) montré sur la carte Training seulement ; absent du Template : un bouton gris
-- du code en bas à gauche de la carte Training (Scale, au moins 44 px de haut, attribut CodeFallback).
local function bindTiersButton(frame: GuiObject, offer: Offer)
	local isTraining = TRAINING_PICKER and offer.pass ~= nil and Monetization.IsTrainingTier(offer.key)
	local button = guiObject(frame, TIERS_BUTTON)
	if not isTraining then
		setVisible(button, false)
		return
	end
	if button == nil then
		local made = Instance.new("TextButton")
		made.Name = TIERS_BUTTON
		made.AnchorPoint = Vector2.new(0, 1)
		made.Position = UDim2.fromScale(0.04, 0.97)
		made.Size = UDim2.fromScale(0.45, 0.12) -- 0,5 mordait sur BuyButton (Cantin 08/12, T-618)
		-- Cantin 08/12 (T-618 : « pas de vue Speed tiers ») : à ZIndex 10, le bouton passait sous Studs, Clip et Outline de
		-- la carte de Clément (107 à 127) et ne se voyait pas : il passe au-dessus de tout ce que la carte contient.
		local top = 10
		for _, d in frame:GetDescendants() do
			local z = if d:IsA("GuiObject") then (d :: any).ZIndex else nil
			if type(z) == "number" and z > top then
				top = z
			end
		end
		made.ZIndex = top + 1
		made.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
		made.TextColor3 = Color3.fromRGB(255, 255, 255)
		made.TextScaled = true
		made.Font = Enum.Font.GothamBold
		made.Text = TIERS_BUTTON_TEXT
		made:SetAttribute(CODE_FALLBACK_ATTRIBUTE, true)
		local minSize = Instance.new("UISizeConstraint")
		minSize.MinSize = Vector2.new(0, 44)
		minSize.Parent = made
		made.Parent = frame
		button = made
	else
		setText(frame, TIERS_BUTTON, TIERS_BUTTON_TEXT)
	end
	setVisible(button, true)
	onClick(button, openTiers)
end

-- Carte clonée depuis `template`, posée dans le parent du Template.
-- L-950 : `parent` = grille qui reçoit la copie d'un modèle hors de l'écran (carte « foreign » : image, couleurs et
-- composition du modèle gardées, GiftButton caché) ; nil : le parent du modèle, comme avant.
-- L-1008 : `model` = Card.model (écran v38) ; nil : écran d'avant, ou `parent`.
local function cloneCard(current: Shop, template: GuiObject, offer: Offer, parent: Instance?, model: string?): Card
	local frame = template:Clone()
	local foreign = parent ~= nil
	frame.Name = CARD_PREFIX .. offer.key
	frame.LayoutOrder = offer.order
	frame.Visible = true
	if not foreign and (model == nil or model == "common") then
		paintCard(frame, offer.color)
	end
	local image = if foreign then nil else decalTexture(offer.icon) or current.icons[offer.icon]
	local icon = Find.path(frame, "Icon")
	if foreign then
		-- le visuel du modèle de Clément reste (Icon, ImageStack, filigrane)
	elseif model == "own" or model == "family" then
		-- L-1008 : de même, l'image du modèle de l'offre (ou de son échelle)
	elseif model ~= nil and image == nil then
		setVisible(guiObject(frame, "Icon"), false) -- L-1008 : jamais l'image d'une autre offre
		reportOnce(`icon:{offer.icon}`, `[RobuxShop] {offer.key} : aucun Decal {offer.icon} dans ReplicatedStorage/Assets : carte sans image`)
	elseif image and icon and (icon:IsA("ImageLabel") or icon:IsA("ImageButton")) then
		(icon :: any).Image = image
	elseif image == nil then
		-- L-929 (×4 Speed à la mauvaise icône) : l'image du modèle reste ; dit une fois en Studio.
		reportOnce(`icon:{offer.icon}`, `[RobuxShop] {offer.key} : aucun Decal {offer.icon} dans ReplicatedStorage/Assets : la carte garde l'icône du modèle`)
	end
	-- Vague 71 (a238, L-213 point 1c) : le filigrane reprend l'image de l'Icon de l'offre (pas celle du Template).
	local watermark = Find.path(frame, "Clip.Watermark")
	if not foreign and icon and watermark and (icon:IsA("ImageLabel") or icon:IsA("ImageButton")) and (watermark:IsA("ImageLabel") or watermark:IsA("ImageButton")) then
		(watermark :: any).Image = (icon :: any).Image
	end
	-- L-915 (boutique v26) : Server Luck n'a pas de cadeau ; carte sans GiftButton (coupé, ancien écran) : comme avant.
	-- L-950 : de même toute copie d'un modèle hors de l'écran (aucun don de ces offres), avec l'ombre du bouton.
	if string.find(offer.key, "^ServerLuck") or foreign then
		local gift = Find.path(frame, "GiftButton")
		if gift and gift:IsA("GuiObject") then
			gift.Visible = false
			local shadow = if foreign and gift.Parent then gift.Parent:FindFirstChild(SHADOW_PREFIX .. gift.Name) else nil
			if shadow and shadow:IsA("GuiObject") then
				shadow.Visible = false
			end
		end
	end
	local card: Card = { offer = offer, frame = frame, buy = guiObject(frame, "BuyButton"), owned = guiObject(frame, "Owned"), soonUntil = nil, cloned = true, foreign = if foreign then true else nil, model = model }
	onClick(card.buy, function()
		buy(card)
	end)
	RobuxShopController.Gift.bind(card) -- Cantin 18/12 : bouton cadeau (connexion détruite avec la carte)
	if TRAINING_PICKER or Find.path(frame, TIERS_BUTTON) ~= nil then
		bindTiersButton(frame, offer) -- L-617 ; interrupteur coupé : TiersButton de Clément caché, rien d'autre
	end
	if CHANCE_VIEW or Find.path(frame, CHANCES_BUTTON) ~= nil then
		bindChancesButton(frame, offer.key, false) -- L-583 ; interrupteur coupé : ChancesButton de Clément caché, rien d'autre
	end
	table.insert(current.cards, card)
	refreshCard(card)
	frame.Parent = parent or template.Parent
	return card
end

-- v2 : hauteurs ---------------------------------------------------------------------------------

-- La Grid d'une section prend la hauteur de `count` cartes (rangées de `columns`), la section et ses enfants
-- gardent leurs hauteurs en pixels (seuls les Scale en Y et le rapport de la section changent).
local function fitGrid(fit: GridFit, count: number)
	local rows = math.max(1, math.ceil(count / fit.columns))
	local gridHeight = rows * fit.cell + (rows - 1) * fit.gap
	local height = fit.height - fit.gridHeight + gridHeight
	local k = fit.height / height
	for child, scale in fit.scales do
		local position, size = child.Position, child.Size
		child.Position = UDim2.new(position.X.Scale, position.X.Offset, scale.position * k, position.Y.Offset)
		child.Size = UDim2.new(size.X.Scale, size.X.Offset, scale.size * k, size.Y.Offset)
	end
	local gridSize = fit.grid.Size
	fit.grid.Size = UDim2.new(gridSize.X.Scale, gridSize.X.Offset, gridHeight / height, gridSize.Y.Offset)
	local cellSize, cellPadding = fit.layout.CellSize, fit.layout.CellPadding
	fit.layout.CellSize = UDim2.new(cellSize.X.Scale, cellSize.X.Offset, fit.cell / gridHeight, cellSize.Y.Offset)
	fit.layout.CellPadding = UDim2.new(cellPadding.X.Scale, cellPadding.X.Offset, fit.gap / gridHeight, cellPadding.Y.Offset)
	fit.ratio.AspectRatio = 1 / height
end

-- Hauteurs d'une section lues telles que Clément les a construites, ou nil (pas de rapport ou de UIGridLayout).
local function readGridFit(section: GuiObject, grid: GuiObject?): GridFit?
	local ratio = section:FindFirstChildOfClass("UIAspectRatioConstraint")
	local layout = if grid then grid:FindFirstChildOfClass("UIGridLayout") else nil
	if ratio == nil or layout == nil or grid == nil or ratio.AspectRatio <= 0 then
		return nil
	end
	local height = 1 / ratio.AspectRatio
	local gridHeight = grid.Size.Y.Scale * height
	local cell = layout.CellSize.Y.Scale * gridHeight
	if gridHeight <= 0 or cell <= 0 then
		return nil
	end
	local attribute = grid:GetAttribute(COLUMNS_ATTRIBUTE)
	local columns = if type(attribute) == "number" and attribute >= 1
		then math.floor(attribute)
		elseif layout.FillDirectionMaxCells > 0 then layout.FillDirectionMaxCells
		else math.max(1, math.floor(1 / math.max(layout.CellSize.X.Scale, 0.01)))
	local scales: { [GuiObject]: { position: number, size: number } } = {}
	for _, child in section:GetChildren() do
		if child:IsA("GuiObject") then
			local object = child :: GuiObject
			scales[object] = { position = object.Position.Y.Scale, size = object.Size.Y.Scale }
		end
	end
	return {
		ratio = ratio,
		grid = grid,
		layout = layout,
		height = height,
		gridHeight = gridHeight,
		cell = cell,
		gap = layout.CellPadding.Y.Scale * gridHeight,
		columns = columns,
		scales = scales,
	}
end

-- Blocs de List.Content (enfants qui gardent un rapport largeur / hauteur) et leur hauteur en largeurs.
local function blockHeights(content: Instance, visibleOnly: boolean): (number, number)
	local total, count = 0, 0
	for _, child in content:GetChildren() do
		if child:IsA("GuiObject") and (not visibleOnly or (child :: GuiObject).Visible) then
			local ratio = child:FindFirstChildOfClass("UIAspectRatioConstraint")
			if ratio and ratio.AspectRatio > 0 then
				total += (child :: GuiObject).Size.X.Scale / ratio.AspectRatio
				count += 1
			end
		end
	end
	return total, count
end

local function readContentFit(content: Instance?): ContentFit?
	if content == nil then
		return nil
	end
	local ratio = content:FindFirstChildOfClass("UIAspectRatioConstraint")
	local layout = content:FindFirstChildOfClass("UIListLayout")
	if ratio == nil or layout == nil or ratio.AspectRatio <= 0 then
		return nil
	end
	local total = 1 / ratio.AspectRatio
	local gap = layout.Padding.Scale * total
	local heights, count = blockHeights(content, true)
	return { ratio = ratio, layout = layout, gap = gap, extra = math.max(0, total - heights - gap * math.max(0, count - 1)) }
end

-- Vague 71 (a238, L-213 point 1a) : la hauteur à défiler de List suit celle de List.Content (plus le UIPadding de
-- List, en px) ; AutomaticCanvasSize ne suivait pas les hauteurs changées par fitGrid et fitContent. Seulement quand
-- Content garde son rapport largeur / hauteur (current.content) : sa hauteur ne dépend alors pas du canvas.
local function fitCanvas(current: Shop)
	local list = current.list
	local content = if list then list:FindFirstChild("Content") else nil
	if current.content == nil or list == nil or content == nil or not content:IsA("GuiObject") then
		return
	end
	local padding = list:FindFirstChildOfClass("UIPadding")
	local pad = if padding then padding.PaddingTop.Offset + padding.PaddingBottom.Offset else 0
	local height = math.ceil((content :: GuiObject).AbsoluteSize.Y + pad)
	if list.AutomaticCanvasSize ~= Enum.AutomaticSize.None then
		list.AutomaticCanvasSize = Enum.AutomaticSize.None
	end
	local canvas = list.CanvasSize
	local wanted = UDim2.new(canvas.X.Scale, canvas.X.Offset, 0, height)
	if canvas ~= wanted then
		list.CanvasSize = wanted
	end
end

-- List.Content reprend la hauteur de ses blocs visibles (sections cachées ou agrandies).
local function fitContent(current: Shop)
	local fit = current.content
	local list = current.list
	local content = if list then list:FindFirstChild("Content") else nil
	if fit == nil or content == nil then
		return
	end
	local heights, count = blockHeights(content, true)
	local total = heights + fit.gap * math.max(0, count - 1) + fit.extra
	if total > 0 then
		fit.ratio.AspectRatio = 1 / total
		fit.layout.Padding = UDim.new(fit.gap / total, 0)
	end
	fitCanvas(current)
end

-- v2 : défilement ----------------------------------------------------------------------------------

local function scrollTo(current: Shop, target: GuiObject?)
	local list = current.list
	if list == nil or target == nil then
		return
	end
	local y = target.AbsolutePosition.Y - list.AbsolutePosition.Y + list.CanvasPosition.Y
	local bottom = math.max(0, list.AbsoluteCanvasSize.Y - list.AbsoluteWindowSize.Y)
	local goal = Vector2.new(list.CanvasPosition.X, math.clamp(y, 0, bottom))
	local previous = scrollTween
	if previous then
		previous:Cancel()
		scrollTween = nil
	end
	local time = Monetization.Shop.ScrollTime
	if time <= 0 then
		list.CanvasPosition = goal
		return
	end
	local tween = game:GetService("TweenService"):Create(list, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CanvasPosition = goal })
	scrollTween = tween
	tween:Play()
end

-- Section d'un onglet de la v2 (OffersTab : la caisse, sinon le pack de départ, sinon les gamepasses).
local function sectionOf(current: Shop, chosen: Tab): GuiObject?
	if chosen == "Offers" then
		for _, candidate in { current.crate, current.featured } do
			if candidate and candidate.Visible then
				return candidate
			end
		end
		chosen = "Gamepasses"
	end
	for _, section in current.sections do
		if section.tab == chosen and section.frame.Visible then
			return section.frame
		end
	end
	return nil
end

-- Cartes ---------------------------------------------------------------------------------------

local function v2State(): string
	-- a485 : carte +4 Displays montrée ou non (extraStandsShown) : les cartes sont refaites quand elle change.
	local extra = "-"
	for _, offer in offers do
		if offer.key == "ExtraStands" and extraStandsShown(offer) then
			extra = "E"
		end
	end
	-- L-547 : la carte Training montrée (palier suivant) : les cartes sont refaites quand elle change (achat d'un palier).
	local hidden = ""
	for _, offer in offers do
		if stairsHidden(offer) or Monetization.ServerOfferHidden(offer.key) then -- L-984 : offres de serveur retirées, à chaud
			hidden ..= offer.key -- Cantin 11/12 : cartes refaites quand un palier de Server Luck apparaît ou disparaît
		end
	end
	-- L-807 : la carte Cash montrée (palier suivant) aussi : cartes refaites à l'achat d'un palier.
	-- L-890 : la carte Server Luck montrée (palier suivant) aussi : cartes refaites quand le facteur en cours change.
	-- L-929 / L-935 (RobuxShopFixes1612) : VIP en haut ou dans la grille : cartes refaites quand l'interrupteur change.
	-- L-950 : les cartes Server Cash et Server Speed montrées (palier suivant) aussi.
	return (if starterOffered() then "S" else "-") .. (if crateShown() then "C" else "-") .. extra .. (trainingCard() or "") .. (cashCard() or "") .. hidden .. (luckCard() or "") .. (if vipOnTop() then "V" else "-") .. L950.state()
end

-- v2 : toutes les sections à la fois, le pack de départ et la caisse.
-- Cantin 18/12 (Features.CrateLuck) : textes des cases de la caisse à la chance actuelle du joueur
-- (Shared/ChanceDetails.CrateTexts, les nombres du tirage) ; nil : coupé ou module absent, Crate.Odds comme avant.
local function crateLuckTexts(): { string }?
	local ok, texts = pcall(function(): any
		local details: any = (require :: any)(Shared:WaitForChild("ChanceDetails"))
		return details.CrateTexts(details.PartsOf(localPlayer))
	end)
	return if ok and type(texts) == "table" then texts else nil
end

local function buildV2(current: Shop)
	clearCards(current)
	for _, section in current.sections do
		local list = offersOf(section.tab)
		local template = section.template
		local extras = section.extras
		if template or section.kinds then
			local gridIcons: { { [string]: boolean } } = {}
			if extras then
				for _, extra in extras do
					table.insert(gridIcons, extra.icons)
				end
			end
			for _, offer in list do
				-- L-900 point 1 : la grille dont une carte d'exemple porte l'icône de l'offre, sinon Grid (comme avant).
				local target: GuiObject? = template
				local routed = if section.routes then section.routes[offer.key] else nil
				if routed then
					target = routed -- L-890 : écran v26, le modèle de l'offre
				elseif extras then
					local index = uiMatch.GridIndex(offer.icon, gridIcons)
					local other = if index > 0 then extras[index].template else nil
					if other then
						target = other
					end
				end
				-- L-950 : écran v26, modèle de Clément hors de l'écran (×2 Luck, Server Luck / Cash / Speed) copié dans la Grid
				-- de la section ; absent ou interrupteur coupé : le modèle choisi ci-dessus.
				-- L-1008 : écran v38, le modèle de l'offre d'abord.
				local kind = if section.kinds then section.kinds[offer.key] or "common" else nil
				local outside = if kind ~= "own" and kind ~= "family" and section.routes and section.grid then L950.template(section.tab, offer) else nil
				if outside then
					cloneCard(current, outside, offer, section.grid)
				elseif target then
					cloneCard(current, target, offer, nil, kind)
				end
			end
		end
		setVisible(section.frame, #list > 0 and (template ~= nil or section.kinds ~= nil))
		if section.fit and extras == nil then -- L-900 point 1 : avec GridLarge ou GridWide, les hauteurs de Clément restent
			fitGrid(section.fit, #list)
		end
	end
	local featuredCard = current.featuredCard
	local showFeatured = featuredCard ~= nil and starterOffered()
	setVisible(current.featured, showFeatured)
	if featuredCard and showFeatured then
		table.insert(current.cards, featuredCard)
		refreshCard(featuredCard)
	end
	-- L-929 / L-935 (RobuxShopFixes1612) : la carte VIP du haut reçoit prix et état (Owned : BuyButton caché) comme une carte.
	local vipCard = current.vipCard
	if vipCard and vipOnTop() then
		table.insert(current.cards, vipCard)
		refreshCard(vipCard)
	end
	local showCrate = crateShown() and #current.crateCards > 0
	setVisible(current.crate, showCrate)
	if showCrate and current.crate then
		local odds = Monetization.Crate.Odds
		local lucky = crateLuckTexts() -- 18/12 (CrateLuck) : à la chance actuelle du joueur ; nil : coupé, Crate.Odds
		for index, chance in odds do
			local text = if chance == math.floor(chance) then string.format("%d%%", chance) else string.format("%.1f%%", chance)
			setText(current.crate, `Odd_{index}.Chance`, if lucky and lucky[index] then lucky[index] else text)
		end
		-- 14/12 (test de la caisse dans le DEV, Cantin) : chaque case reçoit aussi le nom et le revenu de son objet
		-- (Monetization.Crate.Items, dans l'ordre d'Odds ; Config/Items.Exclusives) ; avant, seules les chances étaient
		-- posées et les cases gardaient « ITEM NAME » et « +$0/s ». Les icônes des cases restent celles de Clément.
		local okFill, fillErr = pcall(function()
			local Items: any = (require :: any)(Config:WaitForChild("Items"))
			local Formulas: any = (require :: any)(Config:WaitForChild("Formulas"))
			for index, itemId in Monetization.Crate.Items do
				local def = Items.ById[itemId]
				local odd = current.crate and Find.path(current.crate, `Odd_{index}`)
				if def and odd then
					setText(odd, "ItemName", def.DisplayName)
					local okIncome, income = pcall(Formulas.ItemIncome, itemId, nil)
					if okIncome and type(income) == "number" and income == income then
						setText(odd, "Income", `+{Format.money(income)}/s`)
					end
				end
			end
		end)
		if not okFill then
			warn(`[RobuxShop] cases de la caisse : {fillErr}`)
		end
		for _, card in current.crateCards do
			table.insert(current.cards, card)
			refreshCard(card)
		end
	end
	current.state = v2State()
	fitContent(current)
end

-- Met à jour les cartes ; refait la liste si les offres de l'onglet ont changé (pack de départ).
refreshCards = function()
	local current = shop
	if current == nil or not isOpen then
		return
	end
	if current.state ~= v2State() then
		buildV2(current)
	else
		for _, card in current.cards do
			refreshCard(card)
		end
		-- 18/12 (CrateLuck) : les chances des cases suivent la chance du joueur (boost commencé ou fini), chaque seconde.
		local lucky = if current.crate and current.crate.Visible then crateLuckTexts() else nil
		if lucky and current.crate then
			for index, text in lucky do
				setText(current.crate, `Odd_{index}.Chance`, text)
			end
		end
	end
	refreshTiers() -- L-617 : la vue de tous les paliers suit (chaque seconde, attributs Pass<Clé>, prix lus)
	refreshChances() -- L-583 : la vue des chances suit (bonus qui commencent ou finissent, file de la Server Luck)
end

-- Vague 73 (a253, L-242 point 3, L-243, L-247 point 1) : rayons et caisse 3D -------------------------------------

-- Réglage « animations réduites » d'Appear (Controllers/UI/Appear), lu sans require statique (absent : non).
local function reducedMotion(): boolean
	local ui = script.Parent:FindFirstChild("UI")
	local module = if ui then ui:FindFirstChild("Appear") else nil
	if module == nil or not module:IsA("ModuleScript") then
		return false
	end
	local ok, appear = pcall(require :: any, module)
	local reduced = if ok and type(appear) == "table" then (appear :: any).Reduced else nil
	if type(reduced) ~= "function" then
		return false
	end
	local ran, value = pcall(reduced)
	return ran and value == true
end

-- Tout revient à la valeur de Clément : Rotation des rayons et de leur Fade, CFrame de la caméra de la caisse.
local function restoreMotion()
	for _, spin in spins do
		spin.object.Rotation = spin.rotation
		local fade = spin.fade
		if fade then
			fade.Rotation = spin.fadeRotation
		end
	end
	local current = sway
	if current then
		current.camera.CFrame = current.base
	end
end

-- `inst` est dans un Template (jamais tourné : ses copies prendraient la rotation du moment).
local function inTemplate(inst: Instance, gui: Instance): boolean
	local node: Instance? = inst
	while node ~= nil and node ~= gui do
		if node.Name == TEMPLATE_NAME then
			return true
		end
		node = node.Parent
	end
	return false
end

-- Chantier de fidélité, lot D (F-040, Features.RobuxShopRaysOwner / …Dev, lu à chaque ouverture) : un Rays qui porte
-- FigmaSpin (même règle que UI/FramewispFx : ni absent, ni false, ni 0) est tourné par FramewispFx seul, à la vitesse
-- SpinSpeed de Clément ; sans FramewispFx (Features.FramewispFx ou UiAttrFx coupé), le code le tourne comme avant.
local function figmaSpun(object: Instance): boolean
	local value = object:GetAttribute("FigmaSpin")
	return value ~= nil and value ~= false and value ~= 0
		and Features.FramewispFx == true and Features.UiAttrFx == true
		and LiveFeatures.On("RobuxShopRaysOwner")
end

-- Rayons à faire tourner : tout Rays de l'écran, hors Template et hors Crate.Backdrop (CrateLoop).
local function collectSpins(current: Shop)
	restoreMotion()
	table.clear(spins)
	local crate = current.crate
	local backdrop = if crate then crate:FindFirstChild(BACKDROP_NAME) else nil
	for _, found in current.gui:GetDescendants() do
		local rotation = if found.Name == RAYS_NAME and found:IsA("GuiObject") then (found :: any).Rotation else nil
		if type(rotation) == "number" and not (backdrop and found:IsDescendantOf(backdrop)) and not inTemplate(found, current.gui)
			and not figmaSpun(found) then
			local fade = found:FindFirstChild(FADE_NAME)
			local gradient = if fade and fade:IsA("UIGradient") and type((fade :: any).Rotation) == "number" then fade :: UIGradient else nil
			table.insert(spins, {
				object = found :: GuiObject,
				rotation = rotation,
				fade = gradient,
				fadeRotation = if gradient then gradient.Rotation else 0,
			})
		end
	end
end

local function stopMotion()
	local loop = motionLoop
	if loop then
		loop:Disconnect()
		motionLoop = nil
	end
	restoreMotion()
end

local function stepMotion()
	local current = shop
	if current == nil or current.gui.Parent == nil or not current.gui.Enabled then
		stopMotion() -- écran fermé (fin de l'animation de fermeture) ou retiré
		return
	end
	local now = os.clock()
	if now - reducedAt >= REDUCED_CHECK then
		reducedAt = now
		local was = reducedNow
		reducedNow = reducedMotion()
		if reducedNow and not was then
			restoreMotion()
		end
	end
	if reducedNow then
		return
	end
	local spec = Monetization.Shop
	local t = now - motionStart
	-- L-337 (Features.SmallScreens2212) : en continu ; coupé : retour à 0 toutes les RaysPeriod s, comme avant.
	local turn = if LiveFeatures.On("SmallScreens2212")
		then (spec.RaysTurn * t / spec.RaysPeriod) % 360
		else spec.RaysTurn * (t % spec.RaysPeriod) / spec.RaysPeriod
	local stale = false
	for _, spin in spins do
		if spin.object.Parent ~= nil then
			spin.object.Rotation = spin.rotation + turn
			local fade = spin.fade
			if fade then
				fade.Rotation = spin.fadeRotation - turn -- le fondu ne tourne pas avec les rayons (L-203 a)
			end
		else
			stale = true -- cartes refaites écran ouvert (buildV2) : rayons relus à l'image suivante
		end
	end
	if stale then
		collectSpins(current)
	end
	local swing = sway
	if swing then
		local angle = math.rad(spec.PreviewSway) * math.sin(2 * math.pi * t / spec.PreviewSwayPeriod)
		-- a278 (L-272, IconHover = Spring) : au survol de Crate, la caisse se tourne vers le pointeur (la caméra tourne
		-- autour d'elle dans l'autre sens) à la place du balancement, mélangés par le poids du ressort.
		local x, y, weight = 0, 0, 0
		local crate = current.crate
		if crate then
			x, y, weight = springOf(crate)
		end
		if weight ~= 0 then
			local yaw = angle + weight * (math.rad(-x) - angle)
			local pitch = weight * math.rad(y)
			swing.camera.CFrame = CFrame.new(swing.focus) * CFrame.Angles(0, yaw, 0)
				* CFrame.fromAxisAngle(swing.base.RightVector, pitch) * CFrame.new(-swing.focus) * swing.base
		else
			swing.camera.CFrame = CFrame.new(swing.focus) * CFrame.Angles(0, angle, 0) * CFrame.new(-swing.focus) * swing.base
		end
	end
end

-- Écran ouvert : rayons relus (cartes refaites) et boucle lancée si elle ne tourne pas.
local function startMotion(current: Shop)
	collectSpins(current)
	if motionLoop ~= nil then
		return
	end
	local heartbeat = (RunService :: any).Heartbeat
	if heartbeat == nil then
		return -- faux Roblox des bancs
	end
	motionStart = os.clock()
	reducedAt = -math.huge
	reducedNow = false
	motionLoop = heartbeat:Connect(stepMotion)
end

-- L-247 a : le lien CurrentCamera de chaque ViewportFrame Preview est perdu à la copie dans le PlayerGui ; on le remet
-- sur sa Camera. Celle de la caisse (Crate.Icon.Preview) se balance autour du pivot de son modèle (L-247 b).
-- a285 (21/11) : la caisse 3D sans Camera (L-252, L-260 d : pas encore livrée par Clément) : une Camera créée ici dans
-- la copie du joueur, face avant de la caisse (−Z, L-252), à une distance qui la montre en entier ; une ligne en Studio.
local function fallbackCamera(viewport: ViewportFrame, model: Model): Camera
	local center, size = model:GetBoundingBox()
	local camera = Instance.new("Camera")
	camera.Name = "PreviewCamera"
	camera.FieldOfView = 40 -- V0 proposé le 2026-11-21 (a285), absent du doc
	local radius = size.Magnitude / 2
	local distance = radius / math.tan(math.rad(camera.FieldOfView / 2)) * 1.1
	local focus = center.Position
	-- LookVector = −Z du cadre de la caisse : sa face avant, la caméra se met devant et la regarde.
	local eye = focus + center.LookVector * distance + Vector3.new(0, size.Y * 0.15, 0)
	camera.CFrame = CFrame.lookAt(eye, focus)
	camera.Parent = viewport
	reportOnce("previewCamera", `[RobuxShop] {viewport:GetFullName()} sans Camera (L-260 d) : caméra de repli face à la caisse`)
	return camera
end

local function bindPreviews(current: Shop)
	sway = nil
	crateModel = nil
	for _, found in current.gui:GetDescendants() do
		if found.Name == PREVIEW_NAME and found:IsA("ViewportFrame") then
			local viewport = found :: ViewportFrame
			local camera = viewport:FindFirstChildOfClass("Camera")
			local crate = current.crate
			local inCrate = crate ~= nil and viewport:IsDescendantOf(crate)
			local crateBox = if inCrate then viewport:FindFirstChildWhichIsA("Model", true) else nil
			if crateBox and crateModel == nil then
				crateModel = crateBox
			end
			if camera == nil and crateBox then
				camera = fallbackCamera(viewport, crateBox)
			end
			if camera then
				if viewport.CurrentCamera ~= camera then
					viewport.CurrentCamera = camera
				end
				if sway == nil and crateBox then
					sway = { camera = camera, base = camera.CFrame, focus = crateBox:GetPivot().Position }
				end
			end
		end
	end
end

-- a285 (L-247 c) : arc-en-ciel du Tint de la caisse 3D tant que la boutique est ouverte et la caisse montrée.
local function setCrateRainbow(on: boolean)
	local model = crateModel
	if model == nil or model.Parent == nil then
		return
	end
	pcall(function() -- pcall : faux CollectionService des bancs
		local tagged = CollectionService:HasTag(model, CRATE_RAINBOW_TAG)
		if on and not tagged then
			CollectionService:AddTag(model, CRATE_RAINBOW_TAG)
		elseif not on and tagged then
			CollectionService:RemoveTag(model, CRATE_RAINBOW_TAG)
		end
	end)
end

local function closeShop()
	isOpen = false
	closeTiers() -- L-617 : la vue de tous les paliers se ferme avec la boutique
	closeChances() -- L-583 : la vue des chances aussi
	RobuxShopController.Gift.close() -- Cantin 18/12 : le choix du joueur d'un cadeau aussi
	setCrateRainbow(false)
	local current = shop
	if current then
		-- Vague 65 (a216) : cartes gardées écran fermé (avant : retirées puis toutes reclonées à chaque ouverture) ;
		-- l'ouverture les met à jour, ou les refait si les offres ont changé (refreshCards).
		Motion.Close(current.gui)
	end
end

local function setTab(chosen: Tab)
	local current = shop
	if current and isOpen then
		scrollTo(current, sectionOf(current, chosen))
	end
end

-- Images des Icon de la maquette (Template et cartes Preview_*), par leur attribut IconAsset.
local function readIcons(list: Instance): { [string]: string }
	local icons: { [string]: string } = {}
	for _, descendant in list:GetDescendants() do
		if descendant.Name == "Icon" and (descendant:IsA("ImageLabel") or descendant:IsA("ImageButton")) then
			local asset = descendant:GetAttribute(ICON_ASSET_ATTRIBUTE)
			local image = (descendant :: any).Image
			if type(asset) == "string" and type(image) == "string" and image ~= "" and icons[asset] == nil then
				icons[asset] = image
			end
		end
	end
	return icons
end

-- Cartes d'exemple de la maquette de Clément (Preview_*, à côté du Template) : retirées de la copie du
-- joueur, seules les cartes du code restent (comme L-041).
local function removePreviews(parent: Instance)
	for _, sibling in parent:GetChildren() do
		if string.sub(sibling.Name, 1, 8) == "Preview_" then
			sibling:Destroy()
		end
	end
end

-- L-807 (Features.SpeedPacks) : SpeedSection absente de l'écran de Clément : une copie de CashSection (copie du joueur
-- seulement), nommée SpeedSection, juste sous elle dans List.Content (LayoutOrder suivant, les blocs d'après décalés d'un
-- cran) ; « CASH » devient « SPEED » dans ses textes hors Grid (titre « BUY SPEED »). Faite avant toute retouche des
-- hauteurs (fitGrid), cartes d'exemple déjà retirées. nil sans CashSection.
local function speedSectionFallback(gui: ScreenGui): GuiObject?
	local cash = guiObject(gui, CASH_SECTION)
	if cash == nil or cash.Parent == nil then
		return nil
	end
	local copy = cash:Clone()
	copy.Name = SPEED_SECTION
	local grid = copy:FindFirstChild("Grid")
	for _, child in (if grid then grid:GetChildren() else {}) :: { Instance } do
		if child:IsA("GuiObject") and child.Name ~= TEMPLATE_NAME then
			child:Destroy() -- cartes déjà clonées dans CashSection (aucune à la 1re liaison) : jamais en double
		end
	end
	for _, item in copy:GetDescendants() do
		if (item:IsA("TextLabel") or item:IsA("TextButton")) and (grid == nil or not item:IsDescendantOf(grid)) then
			local label = item :: TextLabel
			label.Text = (string.gsub(string.gsub(label.Text, "CASH", "SPEED"), "Cash", "Speed"))
		end
	end
	local parent = cash.Parent :: Instance
	local order = cash.LayoutOrder
	if type(order) == "number" then
		for _, sibling in parent:GetChildren() do
			local other = if sibling:IsA("GuiObject") and sibling ~= cash then (sibling :: GuiObject).LayoutOrder else nil
			if type(other) == "number" and other > order then
				(sibling :: GuiObject).LayoutOrder = other + 1
			end
		end
		copy.LayoutOrder = order + 1
	end
	copy:SetAttribute(CODE_FALLBACK_ATTRIBUTE, true)
	copy.Parent = parent
	reportOnce("v2:speedFallback", `[RobuxShop] {SCREEN}.{SPEED_SECTION} absente : copie de {CASH_SECTION} faite par le code (L-807)`)
	return copy
end

-- v2 (L-200) : sections, pack de départ et caisse.
local function bindV2(current: Shop, keep: (RBXScriptConnection?) -> ())
	local gui = current.gui
	local list = Find.path(gui, "List")
	current.list = if list and list:IsA("ScrollingFrame") then list :: ScrollingFrame else nil
	if current.list == nil then
		reportOnce("v2list", `[RobuxShop] {SCREEN}.List introuvable ou pas un ScrollingFrame : pas de défilement`)
	end
	local v26 = uiMatch ~= nil and uiMatch.On() and gui:FindFirstChild("Template_Cash", true) ~= nil
	current.perOffer = not v26 and RobuxShopController.Models.screen(gui) -- L-1008
	for _, entry in SECTIONS do
		local frame = guiObject(gui, entry.Name)
		if frame == nil and entry.Name == SPEED_SECTION then
			-- L-807 : sans packs de Speed dans ce jeu, rien (pas de copie, ni ligne dans la sortie) : comme avant.
			if not Monetization.SpeedPacks.Live then
				continue
			end
			-- pcall : une copie ratée ne doit jamais empêcher la boutique de s'ouvrir (section absente, comme avant).
			local copied, made = pcall(speedSectionFallback, gui)
			if not copied then
				reportOnce("v2:speedFallbackError", `[RobuxShop] copie de {CASH_SECTION} en {SPEED_SECTION} impossible : {made}`)
			end
			frame = if copied then made else nil
		end
		if frame == nil and (entry.Tab == RobuxShopController.Models.SHIELD or entry.Tab == RobuxShopController.Models.DEALS) then
			continue -- L-981, L-1008 : écran d'avant la v38 : ces offres restent dans BoostsSection et GamepassesSection
		end
		if frame == nil then
			reportOnce(`v2:{entry.Name}`, `[RobuxShop] {SCREEN}.{entry.Name} introuvable : ses offres ne sont pas montrées`)
		else
			local grid = guiObject(frame, "Grid")
			local template = if grid then guiObject(grid, "Template") else nil
			if grid then
				removePreviews(grid)
			end
			-- L-900 point 1 (UiMatchMockups, lu à la liaison) : GridLarge et GridWide de la boutique v8 traitées comme Grid
			-- (cartes d'exemple retirées) ; leurs icônes d'exemple disent quelles offres y vont (buildV2).
			local extras: { ExtraGrid }? = nil
			if uiMatch ~= nil and grid ~= nil and uiMatch.On() then
				for _, name in uiMatch.ExtraGrids do
					local other = guiObject(frame, name)
					if other then
						local icons = uiMatch.GridIcons(other)
						removePreviews(other)
						local list: { ExtraGrid } = extras or {}
						table.insert(list, { grid = other, template = guiObject(other, "Template"), icons = icons })
						extras = list
					end
				end
			end
			-- L-890 : écran v26 (un modèle Template_Cash, Template_Speed ou Template_OpenNow quelque part) : modèles et grilles
			-- par offre (V26_*). Les grilles en plus ci-dessus n'ont alors aucune carte d'exemple : les icônes ne disent rien.
			local routes: { [string]: GuiObject }? = nil
			if v26 and grid ~= nil then
				local found: { [string]: GuiObject } = {}
				for key, name in V26_BOOST_TEMPLATES do
					local model = guiObject(grid, name)
					if model then
						found[key] = model
					end
				end
				for key, gridName in V26_PACK_GRIDS do
					if extras then
						for _, extra in extras do
							if extra.grid.Name == gridName and extra.template then
								found[key] = extra.template
							end
						end
					end
				end
				routes = found
			end
			local kinds: { [string]: string }? = nil
			if grid and (current.perOffer or entry.Tab == RobuxShopController.Models.SHIELD) then
				routes, kinds = RobuxShopController.Models.routes(entry.Tab, grid) -- L-981, L-1008 : un modèle par offre
			end
			local fit = readGridFit(frame, grid)
			table.insert(current.sections, { tab = entry.Tab, frame = frame, grid = grid, template = template, fit = fit, extras = extras, routes = routes, kinds = kinds })
		end
	end
	local featured = guiObject(gui, "Featured")
	current.featured = featured
	local starter = starterOffer()
	if featured and starter then
		local button = guiObject(featured, "BuyButton")
		local card: Card = { offer = starter, frame = featured, buy = button, owned = nil, soonUntil = nil, cloned = false }
		current.featuredCard = card
		keep(onClick(button, function()
			buy(card)
		end))
	end
	-- L-929 / L-935 (RobuxShopFixes1612, lu au clic) : carte VIP du haut de la v26, achetée par son BuyButton comme la carte de
	-- la grille (offre copiée sans nom : ItemName de Clément gardé). Coupé : le clic ne fait rien, comme avant.
	local vipFeatured = guiObject(gui, VIP_FEATURED)
	local vipOffer: Offer? = nil
	for _, offer in offers do
		if offer.key == VIP_KEY and offer.pass ~= nil then
			vipOffer = offer
		end
	end
	if vipFeatured and vipOffer then
		local topOffer = table.clone(vipOffer)
		topOffer.displayName = ""
		local card: Card = { offer = topOffer, frame = vipFeatured, buy = guiObject(vipFeatured, "BuyButton"), owned = guiObject(vipFeatured, "Owned"), soonUntil = nil, cloned = false }
		current.vipCard = card
		keep(onClick(card.buy, function()
			if fixesOn() then
				buy(card)
			end
		end))
		keep(RobuxShopController.Gift.bind(card)) -- Cantin 18/12 : bouton cadeau de la carte VIP du haut
	end
	local crate = guiObject(gui, "Crate")
	current.crate = crate
	if crate then
		for index, offer in crateOffers do
			local button = guiObject(crate, `BuyButton{index}`)
			if button then
				local card: Card = { offer = offer, frame = button, buy = button, owned = nil, soonUntil = nil, cloned = false }
				table.insert(current.crateCards, card)
				keep(onClick(button, function()
					buy(card)
				end))
			end
		end
		if CHANCE_VIEW or Find.path(crate, CHANCES_BUTTON) ~= nil then
			keep(bindChancesButton(crate, Monetization.Crate.KeyPrefix, true)) -- L-583 : chances de la caisse (« Crate »)
		end
	end
	-- Hauteur de List.Content lue avec tous les blocs de la maquette visibles, puis caisse et pack de départ
	-- cachés jusqu'à l'ouverture (buildV2).
	local content = if current.list then (current.list :: ScrollingFrame):FindFirstChild("Content") else nil
	current.content = readContentFit(content)
	if content and content:IsA("GuiObject") then
		-- Vague 71 (a238, L-213 point 1a) : le canvas suit Content (fitContent, largeur de l'écran, barre de défilement).
		keep((content :: GuiObject):GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if shop == current then
				fitCanvas(current)
			end
		end))
	end
	setVisible(crate, false)
	setVisible(featured, false)
	bindPreviews(current) -- vague 73 (a253, L-247 a et b)
end

local function bind(gui: ScreenGui)
	local old = shop
	stopMotion() -- vague 73 : rayons et caméra de l'ancien écran remis en place
	table.clear(spins)
	sway = nil
	if old then
		for _, connection in old.connections do
			connection:Disconnect()
		end
		clearCards(old)
	end
	isOpen = false
	decalTextures = nil -- vague 65 (a216) : images relues pour ce nouvel écran
	gui.Enabled = false -- fermé jusqu'au bouton du HUD ou à l'invite
	Motion.SetCloser(gui, closeShop) -- un autre écran du groupe ScreenGroup s'ouvre (L-089)

	local current: Shop = {
		gui = gui,
		icons = readIcons(gui),
		connections = {},
		cards = {},
		list = nil,
		content = nil,
		sections = {},
		featured = nil,
		featuredCard = nil,
		crate = nil,
		crateCards = {},
		crateCells = false,
		vipCard = nil,
		perOffer = false,
		state = nil,
	}
	shop = current
	local function keep(connection: RBXScriptConnection?)
		if connection then
			table.insert(current.connections, connection)
		end
	end
	bindV2(current, keep)
	keep(onClick(Find.path(gui, "CloseButton"), closeShop))
	for _, entry in TABS do
		local chosen = entry.Tab
		keep(onClick(Find.path(gui, entry.Path), function()
			setTab(chosen)
		end))
	end
end

-- Écran à brancher dans PlayerGui : UI_RobuxShop_v2 (a438 : le seul).
local function findScreen(playerGui: Instance): ScreenGui?
	local gui = playerGui:FindFirstChild(SCREEN)
	return if gui and gui:IsA("ScreenGui") then gui :: ScreenGui else nil
end

-- Écran branché encore présent, ou celui de PlayerGui
-- (branché au passage), ou nil.
local function currentShop(): Shop?
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	local wanted = if playerGui then findScreen(playerGui) else nil
	local current = shop
	if current and current.gui.Parent ~= nil and (wanted == nil or current.gui == wanted) then
		return current
	end
	if wanted then
		bind(wanted)
		return shop
	end
	return nil
end

local function openShop()
	local current = currentShop()
	if current == nil then
		reportOnce("screen", `[RobuxShop] écran {SCREEN} absent de PlayerGui : la boutique ne s'ouvre pas`)
		return
	end
	isOpen = true
	refreshCards() -- vague 65 (a216) : cartes gardées mises à jour ; refaites seulement si les offres ont changé
	local list = current.list
	if list then
		local previous = scrollTween
		if previous then
			previous:Cancel()
			scrollTween = nil
		end
		list.CanvasPosition = Vector2.new(0, 0) -- la liste s'ouvre en haut (caisse ou pack de départ)
	end
	Motion.Open(current.gui)
	startMotion(current) -- vague 73 (a253) : rayons qui tournent, caméra de la caisse 3D
	setCrateRainbow(crateShown()) -- a285 (L-247 c)
end

local function toggleShop()
	if isOpen then
		closeShop()
	else
		openShop()
	end
end

function RobuxShopController.Open(_anchor: Instance?)
	if started and not isOpen then
		openShop()
	end
end

-- L-935 point 14 (RobuxShopFixes1612) : bouton « + » du HUD : la boutique s'ouvre (ou reste ouverte) et défile jusqu'à la
-- section de l'onglet, une fois la fenêtre ouverte (Motion), au plus OPEN_WAIT s plus tard.
-- Cantin 24/12 (CashShortController) : `key` = une offre à montrer : le défilement s'arrête sur sa carte si elle est à l'écran,
-- sinon sur la section, comme avant.
local function openOn(chosen: Tab, key: string?)
	if not started then
		return
	end
	if not isOpen then
		openShop()
	end
	local current = shop
	if current == nil or not isOpen then
		return
	end
	task.spawn(function()
		local waited = 0
		while waited < OPEN_WAIT and Motion.GetState(current.gui) == "Opening" do
			waited += task.wait()
		end
		if shop == current and isOpen then
			if key ~= nil then
				for _, card in current.cards do
					if card.offer.key == key and card.frame.Visible and card.frame.Parent ~= nil then
						scrollTo(current, card.frame)
						return
					end
				end
			end
			setTab(chosen)
		end
	end)
end

-- Cantin 17/12, L-935 point 33 (ExclusiveShowcaseController, Features.ShowcaseOpensShop) : le même chemin que les « + »,
-- pour un autre contrôleur ; vrai si la boutique est ouverte après l'appel. « Offers » : la caisse, si elle est montrée.
function RobuxShopController.OpenOn(chosen: Tab): boolean
	openOn(chosen)
	return started and isOpen
end

-- Cantin 24/12 (Features.CashShortOffer, CashShortController) : un achat en argent du jeu refusé faute d'argent.
--   CashPacks() : les packs d'argent que ce joueur peut acheter maintenant (clé, montant affiché sur leur carte, prix en Robux lu
--                 chez Roblox ; L-617, RobuxPriceStrict : nil tant qu'il n'est pas lu, jamais celui de la Config) ;
--                 nil : boutique pas prête, en vitrine, ou achats fermés (jeu TEST, état du serveur pas reçu ou profil qui
--                 coupe les achats). Pas de garde de compte restreint : un pack d'argent n'est pas un objet payant au hasard ;
--   SpeedPacks() : pareil pour les packs de Speed, montant en Speed affichée (L-977 point 7, 25/12 : HelpInviteController) ;
--                 un pack dont le gain n'est pas encore reçu du serveur n'y est pas ;
--   OpenOnOffer(tab, key?) : comme OpenOn, le défilement s'arrête sur la carte de `key` si elle est à l'écran ;
--   BuyOffer(key, button?) : l'achat de la carte de cette offre (mêmes gardes : buy), fenêtre d'achat de Roblox comprise.
local function packsOnSale(minutes: "Minutes" | "SpeedMinutes"): { { Key: string, Amount: number, Price: number? } }?
	if not started or not LIVE or purchasesOff() then
		return nil
	end
	local packs = {}
	for _, offer in offers do
		local product = offer.product
		local amount = if product and (product :: any)[minutes] then RobuxShopController.PackValue(product) else nil
		if product and amount then
			local id = purchaseOf(offer)
			-- L-1008 : un pack sans carte sur l'écran v38 n'est pas proposé.
			if id ~= nil and not notForSale(offer, id) and not Monetization.OfferHidden(offer.key) and RobuxShopController.Models.tab(offer) ~= nil then
				table.insert(packs, {
					Key = offer.key,
					Amount = amount,
					Price = robloxPrice(id, false) or (if PRICE_STRICT then nil else product.Price),
				})
			end
		end
	end
	return packs
end

function RobuxShopController.CashPacks(): { { Key: string, Amount: number, Price: number? } }?
	return packsOnSale("Minutes")
end

function RobuxShopController.SpeedPacks(): { { Key: string, Amount: number, Price: number? } }?
	return packsOnSale("SpeedMinutes")
end

function RobuxShopController.OpenOnOffer(chosen: Tab, key: string?): boolean
	openOn(chosen, key)
	return started and isOpen
end

function RobuxShopController.BuyOffer(key: string, button: GuiObject?): boolean
	if not started then
		return false
	end
	local current = shop
	for _, card in (if current then current.cards else {}) :: { Card } do
		if card.offer.key == key then
			buy(card)
			return true
		end
	end
	for _, offer in offers do
		if offer.key == key and button ~= nil then
			buy({ offer = offer, frame = button, buy = button, cloned = false })
			return true
		end
	end
	return false
end

-- Vague 66 (a223, L-210 point 7) : le joueur sort de la plaque ShopPad du comptoir : l'écran se ferme s'il est ouvert.
function RobuxShopController.Leave(_anchor: Instance?)
	if isOpen then
		closeShop()
	end
end

-- 11/12 (Features.TreadmillTierButton, TreadmillTierButtonController) : prix et achat d'un palier Speed par le même chemin
-- que la vue des paliers (TIERS_API : prix lu chez Roblox, buyTier) ; nil tant que la boutique n'est pas branchée.
function RobuxShopController.TiersApi(): TiersApi?
	return if started then TIERS_API else nil
end

-- Règle Roblox de la caisse (vague 63) -------------------------------------------------------------

-- PolicyService : objets payants au hasard permis pour ce joueur ? Lu une fois, seulement avec la caisse
-- allumée ; une erreur la garde cachée.
local function readCratePolicy()
	if not CRATE_FEATURE then
		return
	end
	task.spawn(function()
		local ok, info = pcall(function(): any
			return game:GetService("PolicyService"):GetPolicyInfoForPlayerAsync(localPlayer)
		end)
		if ok and type(info) == "table" and type(info.ArePaidRandomItemsRestricted) == "boolean" then
			cratePolicy = if info.ArePaidRandomItemsRestricted then "restricted" else "allowed"
		else
			cratePolicy = "restricted"
			reportOnce("policy", `[RobuxShop] PolicyService pas lu ({if ok then "réponse inattendue" else tostring(info)}) : caisse cachée`)
		end
		refreshCards()
	end)
end

-- Bouton du HUD --------------------------------------------------------------------------------

local hudBound: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function bindHud(gui: Instance)
	if hudBound[gui] then
		return
	end
	-- Chaque exemplaire du bouton (L-099 point 1 : UI_HUD.LeftRail sur PC et UI_HUD.LeftRailTouch sur
	-- téléphone ont les mêmes boutons) ouvre et ferme la boutique.
	local bound = 0
	for _, found in Find.all(gui, HUD_BUTTON) do
		if found:IsA("GuiButton") then
			Motion.Activated(found :: GuiButton):Connect(toggleShop)
			bound += 1
		end
	end
	if bound == 0 then
		reportOnce("hud", `[RobuxShop] {HUD}.{HUD_BUTTON} introuvable ou pas un bouton : la boutique ne s'ouvre que par le comptoir`)
		return
	end
	hudBound[gui] = true
	-- L-935 point 14 (RobuxShopFixes1612, lu au clic) : chaque « + » (CashPlusButton, SpeedPlusButton, partout dans UI_HUD ;
	-- sinon un bouton de CashRow ou SpeedRow dont le nom contient « Plus ») ouvre la boutique sur sa section. Coupé : rien.
	-- Branchés une seule fois par écran, comme RobuxShopButton (après hudBound).
	for _, entry in PLUS_BUTTONS do
		local buttons: { GuiButton } = {}
		for _, found in Find.all(gui, entry.Name) do
			if found:IsA("GuiButton") then
				table.insert(buttons, found :: GuiButton)
			end
		end
		if #buttons == 0 then
			for _, row in Find.all(gui, entry.Row) do
				for _, found in row:GetDescendants() do
					if found:IsA("GuiButton") and string.find(found.Name, "Plus", 1, true) ~= nil then
						table.insert(buttons, found :: GuiButton)
					end
				end
			end
		end
		local chosen = entry.Tab
		for _, button in buttons do
			Motion.Activated(button):Connect(function()
				if fixesOn() then
					openOn(chosen)
				end
			end)
		end
		if #buttons == 0 and fixesOn() then
			reportOnce(`plus:{entry.Name}`, `[RobuxShop] {HUD}.{entry.Name} introuvable : le « + » n'ouvre pas la boutique sur {chosen}`)
		end
	end
end

-- Comptoir -------------------------------------------------------------------------------------

local function promptPart(counter: Instance): BasePart?
	if counter:IsA("BasePart") then
		return counter :: BasePart
	end
	if counter:IsA("Model") then
		local primary = (counter :: Model).PrimaryPart
		if primary and primary:IsDescendantOf(counter) then
			return primary
		end
	end
	return counter:FindFirstChildWhichIsA("BasePart", true)
end

-- Pose l'invite si elle manque (comptoir tout juste chargé, ou pièce de l'invite sortie du streaming).
local function ensurePrompt(counter: Instance)
	local existing = prompts[counter]
	if existing then
		if existing:IsDescendantOf(counter) then
			return
		end
		existing:Destroy()
		prompts[counter] = nil
	end
	local part = promptPart(counter)
	if part == nil then
		return -- pas encore chargé : DescendantAdded rappellera
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = PROMPT_NAME
	prompt.ActionText = ACTION_TEXT
	prompt.ObjectText = OBJECT_TEXT
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = PROMPT_DISTANCE
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(openShop)
	prompt.Parent = part
	prompts[counter] = prompt
end

local function addCounter(counter: Instance)
	if shopConnections[counter] or not counter:IsDescendantOf(Workspace) then
		return
	end
	shopConnections[counter] = {
		counter.DescendantAdded:Connect(function(descendant: Instance)
			if descendant:IsA("BasePart") then
				ensurePrompt(counter)
			end
		end),
		counter.DescendantRemoving:Connect(function(descendant: Instance)
			local prompt = prompts[counter]
			if prompt and prompt.Parent == descendant then
				task.defer(ensurePrompt, counter)
			end
		end),
	}
	ensurePrompt(counter)
end

local function removeCounter(counter: Instance)
	local connections = shopConnections[counter]
	if connections then
		for _, connection in connections do
			connection:Disconnect()
		end
		shopConnections[counter] = nil
	end
	local prompt = prompts[counter]
	if prompt then
		prompt:Destroy()
		prompts[counter] = nil
	end
end

function RobuxShopController.Start()
	if not ACTIVE then
		return -- ni boutique (MAJ 1) ni vitrine : rien n'est branché, l'écran reste fermé
	end
	started = true
	buildOffers()
	readCratePolicy()
	if LIVE or CRATE_FEATURE then -- a294 : aussi pour un lot de la caisse allumée, boutique coupée
		-- Vague 72 (a247) : Shop_Buy à la fin d'un achat fait (pcall : signaux absents d'un faux Roblox de banc).
		pcall(function()
			MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId: number, productId: number, isPurchased: boolean)
				if isPurchased and userId == localPlayer.UserId then
					Motion.PlaySound(BUY_SOUND)
				end
				if SpendFx ~= nil and userId == localPlayer.UserId then
					-- Lot D (F-063) : gerbe RobuxBit seulement sur un achat fait ; sinon le bouton est oublié.
					if isPurchased then
						SpendFx.Confirm(`Robux:{productId}`, true)
					else
						SpendFx.Forget(`Robux:{productId}`)
					end
				end
			end)
			MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player: Player, passId: number, wasPurchased: boolean)
				if wasPurchased and player == localPlayer then
					Motion.PlaySound(BUY_SOUND)
				end
				if SpendFx ~= nil and player == localPlayer then
					if wasPurchased then
						SpendFx.Confirm(`Robux:{passId}`, true)
					else
						SpendFx.Forget(`Robux:{passId}`)
					end
				end
			end)
		end)
	end

	local watched = { INCOME_ATTRIBUTE, STARTER_ATTRIBUTE, OPEN_NOW_ATTRIBUTE, Monetization.ExtraStands.Attribute, "PaidRandomItems", Monetization.RewardIncomeAttribute } -- a485 ; 01/12 (L-583) : règle du serveur ; décision n° 4 (13/12)
	for _, pass in Monetization.Passes do
		table.insert(watched, PASS_ATTRIBUTE_PREFIX .. pass.Key)
		table.insert(watched, PASS_TRIAL_PREFIX .. pass.Key)
	end
	for _, attribute in watched do
		localPlayer:GetAttributeChangedSignal(attribute):Connect(function()
			refreshCards()
		end)
	end
	-- L-890 (RobuxTierCards, Cantin 14/12) : la carte Server Luck suit le facteur qui tourne sur le serveur (×2 puis ×4
	-- puis ×8, retour à ×2 quand plus rien ne tourne) : la boutique ouverte change de carte dès que l'attribut change.
	Workspace:GetAttributeChangedSignal(Monetization.ServerLuck.Attribute):Connect(function()
		if tierCardsOn() then
			refreshCards()
		end
	end)

	local playerGui = localPlayer:WaitForChild("PlayerGui")
	playerGui.ChildAdded:Connect(function(child: Instance)
		if not child:IsA("ScreenGui") then
			return
		end
		if child.Name == SCREEN then
			bind(child :: ScreenGui)
		elseif child.Name == RETIRED_SCREEN then
			(child :: ScreenGui).Enabled = false -- a438 : l'ancien écran reste éteint
		elseif child.Name == TIERS_SCREEN and TRAINING_PICKER then
			(child :: ScreenGui).Enabled = false -- L-617 : la vue des paliers s'ouvre par « View all tiers » seulement
		elseif child.Name == CHANCE_SCREEN and CHANCE_VIEW and child:GetAttribute(CODE_FALLBACK_ATTRIBUTE) ~= true then
			-- L-583 : l'écran de Clément s'ouvre par « Odds » seulement ; la version grise du code naît éteinte (avec des
			-- signaux différés, l'éteindre ici refermerait la vue qui vient de s'ouvrir).
			(child :: ScreenGui).Enabled = false
		elseif child.Name == HUD then
			bindHud(child)
		end
	end)
	local existing = findScreen(playerGui)
	if existing then
		bind(existing)
	end
	local tiersScreen = if TRAINING_PICKER then playerGui:FindFirstChild(TIERS_SCREEN) else nil
	if tiersScreen and tiersScreen:IsA("ScreenGui") then
		(tiersScreen :: ScreenGui).Enabled = false -- L-617
	end
	if CHANCE_VIEW then
		local chanceScreen = playerGui:FindFirstChild(CHANCE_SCREEN)
		if chanceScreen and chanceScreen:IsA("ScreenGui") then
			(chanceScreen :: ScreenGui).Enabled = false -- L-583
		end
		-- L-583 : zone où se trouve le joueur (sans require statique ; absent : zone 1), retenue à chaque passage d'arche.
		local module = script.Parent:FindFirstChild("ZoneGateController")
		if module and module:IsA("ModuleScript") then
			local ok, loaded = pcall(require, module)
			if ok and type(loaded) == "table" then
				zoneSource = loaded
				local zones: any = loaded
				pcall(function()
					zones.OnZoneChanged(function(zone: number)
						if type(zone) == "number" and zone >= 1 then
							lastZone = zone
						end
					end)
				end)
			end
		end
	end
	local retired = playerGui:FindFirstChild(RETIRED_SCREEN)
	if retired and retired:IsA("ScreenGui") then
		(retired :: ScreenGui).Enabled = false -- a438 : l'ancien écran reste éteint
	end
	local hud = playerGui:FindFirstChild(HUD)
	if hud and hud:IsA("ScreenGui") then
		bindHud(hud)
	end

	CollectionService:GetInstanceAddedSignal(SHOP_TAG):Connect(addCounter)
	CollectionService:GetInstanceRemovedSignal(SHOP_TAG):Connect(removeCounter)
	for _, counter in CollectionService:GetTagged(SHOP_TAG) do
		addCounter(counter)
	end

	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if elapsed < REFRESH_INTERVAL then
			return
		end
		elapsed = 0
		if isOpen then
			local current = shop
			if current == nil or current.gui.Parent == nil then
				closeShop()
			else
				refreshCards()
			end
		end
	end)
end

return RobuxShopController
