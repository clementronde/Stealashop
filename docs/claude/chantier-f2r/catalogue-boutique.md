# Catalogue fonctionnel de la boutique Robux (généré)

Généré le 2026-12-17 par `tools/ironix/f2r/catalogue/catalogue_boutique.py` depuis `src/shared/Config/Monetization.luau` (commit `65199e36`), chargé tel quel par luau.exe dans deux profils : **PROD** (interrupteurs X) et **DEV** (X ou XDev). Ne pas modifier à la main : relancer.

**À quoi il sert** : la maquette de la boutique doit représenter ce catalogue. Chaque ligne « vendue » (colonne DEV ou PROD = oui) doit avoir une **variante dessinée** (composant) et **chacun de ses états** ; la clé (`Key`) est l'identifiant stable qui relie l'offre à sa variante (table offre → variante, à remplir par Clément dans la fiche de production).

Légende : **vendue** = carte construite (Ready) ; « Soon » si l'Id Roblox vaut 0. Prix = prix de secours de la Config (l'écran affiche celui de Roblox). Les noms et effets sont ceux que le code écrit sur la carte (en anglais).


## EXCLUSIVE CRATE

| Ordre | Clé (stable) | Vendue DEV | Vendue PROD | Prix | Nom affiché | Effet | Icône | Couleur de carte | Données dynamiques | États possibles | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | `Crate1` | oui | non | 99 | Buy x1 |  |  |  | prix (Roblox) ; Count | à vendre · caisse cachée (règle Roblox, interrupteur) · « Soon » | Count=1 |
| 2 | `Crate3` | oui | non | 249 | Buy x3 |  |  |  | prix (Roblox) ; Count | à vendre · caisse cachée (règle Roblox, interrupteur) · « Soon » | Count=3 |
| 3 | `Crate10` | oui | non | 799 | Buy x10 |  |  |  | prix (Roblox) ; Count | à vendre · caisse cachée (règle Roblox, interrupteur) · « Soon » | Count=10 |

## STARTER PACK (Featured)

| Ordre | Clé (stable) | Vendue DEV | Vendue PROD | Prix | Nom affiché | Effet | Icône | Couleur de carte | Données dynamiques | États possibles | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | `StarterPack` | oui | oui | 99 | Starter Pack | ×2 Cash 1h + Hammer + $2.6K | `UI_Icon_DP_StarterPack` |  | prix (Roblox) ; nom, effet (écrits par le code) ; Timer, Perk1-3 | proposé (compte à rebours) · caché (offre finie ou achetée) |  |

## GAMEPASSES

| Ordre | Clé (stable) | Vendue DEV | Vendue PROD | Prix | Nom affiché | Effet | Icône | Couleur de carte | Données dynamiques | États possibles | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | `DoubleCash` | oui | oui | 19 | ×2 Cash | Doubles all your income | `UI_Icon_GP_x2Cash` | #45d63a | prix (Roblox) ; nom, effet (écrits par le code) ; TitleMult, Title, GainFrom → Gain | palier suivant à vendre · MAX (dernier palier possédé) · « Soon » · achats fermés | Multiplier=2 échelle=Cash |
| 1 | `CashTier4` | oui | oui | 49 | ×4 Cash | ×4 all your income | `UI_Icon_GP_x4Cash` | #45d63a | prix (Roblox) ; nom, effet (écrits par le code) ; TitleMult, Title, GainFrom → Gain | palier suivant à vendre · MAX (dernier palier possédé) · « Soon » · achats fermés | Multiplier=4 échelle=Cash |
| 1 | `CashTier8` | oui | oui | 99 | ×8 Cash | ×8 all your income | `UI_Icon_GP_x8Cash` | #45d63a | prix (Roblox) ; nom, effet (écrits par le code) ; TitleMult, Title, GainFrom → Gain | palier suivant à vendre · MAX (dernier palier possédé) · « Soon » · achats fermés | Multiplier=8 échelle=Cash |
| 1 | `CashTier16` | oui | oui | 199 | ×16 Cash | ×16 all your income | `UI_Icon_GP_x16Cash` | #45d63a | prix (Roblox) ; nom, effet (écrits par le code) ; TitleMult, Title, GainFrom → Gain | palier suivant à vendre · MAX (dernier palier possédé) · « Soon » · achats fermés | Multiplier=16 échelle=Cash |
| 2 | `DoubleTraining` | oui | oui | 49 | ×4 Speed | ×4 speed on the treadmill | `UI_Icon_GP_x4Training` | #ff9a2e | prix (Roblox) ; nom, effet (écrits par le code) ; TitleMult, Title, GainFrom → Gain | palier suivant à vendre · MAX (dernier palier possédé) · « Soon » · achats fermés | Multiplier=4 échelle=Speed |
| 2 | `DoubleSpeed` | oui | oui | 19 | ×2 Speed | ×2 speed on the treadmill | `UI_Icon_GP_x2Training` | #ff9a2e | prix (Roblox) ; nom, effet (écrits par le code) ; TitleMult, Title, GainFrom → Gain | palier suivant à vendre · MAX (dernier palier possédé) · « Soon » · achats fermés | Multiplier=2 HudButton=SpeedBoostButton échelle=Speed |
| 2 | `TrainingTier8` | oui | oui | 99 | ×8 Speed | ×8 speed on the treadmill | `UI_Icon_GP_x8Training` | #ff9a2e | prix (Roblox) ; nom, effet (écrits par le code) ; TitleMult, Title, GainFrom → Gain | palier suivant à vendre · MAX (dernier palier possédé) · « Soon » · achats fermés | Multiplier=8 échelle=Speed |
| 2 | `TrainingTier16` | oui | oui | 199 | ×16 Speed | ×16 speed on the treadmill | `UI_Icon_GP_x16Training` | #ff9a2e | prix (Roblox) ; nom, effet (écrits par le code) ; TitleMult, Title, GainFrom → Gain | palier suivant à vendre · MAX (dernier palier possédé) · « Soon » · achats fermés | Multiplier=16 échelle=Speed |
| 2 | `TrainingTier32` | oui | oui | 399 | ×32 Speed | ×32 speed on the treadmill | `UI_Icon_GP_x32Training` | #ff9a2e | prix (Roblox) ; nom, effet (écrits par le code) ; TitleMult, Title, GainFrom → Gain | palier suivant à vendre · MAX (dernier palier possédé) · « Soon » · achats fermés | Multiplier=32 échelle=Speed |
| 2 | `TrainingTier64` | oui | oui | 799 | ×64 Speed | ×64 speed on the treadmill | `UI_Icon_GP_x64Training` | #ff9a2e | prix (Roblox) ; nom, effet (écrits par le code) ; TitleMult, Title, GainFrom → Gain | palier suivant à vendre · MAX (dernier palier possédé) · « Soon » · achats fermés | Multiplier=64 échelle=Speed |
| 4 | `VIP` | oui | oui | 249 | VIP | +15% income, +15% speed, VIP title, chat tag | `UI_Icon_GP_VIP` | #8a5cf0 | prix (Roblox) ; nom, effet (écrits par le code) | à vendre · possédé (Owned) · « Soon » si Id 0 · achats fermés |  |
| 5 | `AutoCollect` | oui | oui | 99 | Auto Collect | Cash collects itself, anywhere | `UI_Icon_GP_AutoCollect` | #ffc928 | prix (Roblox) ; nom, effet (écrits par le code) | à vendre · possédé (Owned) · « Soon » si Id 0 · achats fermés |  |
| 6 | `FastOpen` | oui | oui | 99 | Long Lock | Shop lock lasts 2× longer | `UI_Icon_GP_FastOpen` | #2fa8f0 | prix (Roblox) ; nom, effet (écrits par le code) | à vendre · possédé (Owned) · « Soon » si Id 0 · achats fermés | DelayFactor=0.5 |
| 7 | `ExtraStands` | oui | oui | 349 | +4 Displays | 4 extra displays · Unlocks with Floor 1 | `UI_Icon_GP_Displays` | #e05ad8 | prix (Roblox) ; nom, effet (écrits par le code) | à vendre · possédé (Owned) · « Soon » si Id 0 · achats fermés | Stands=4 |
| 8 | `HydraulicGloves` | non | non | 499 | Hydraulic Gloves | Exclusive tool: 1.5× your best tool, max Angle Grinder | `UI_Icon_GP_HydraulicGloves` |  | prix (Roblox) ; nom, effet (écrits par le code) | à vendre · possédé (Owned) · « Soon » si Id 0 · achats fermés | Id PROD = 0 : « Soon » en PROD (DEV : ID de Config/ProductIds) |

## BOOSTS

| Ordre | Clé (stable) | Vendue DEV | Vendue PROD | Prix | Nom affiché | Effet | Icône | Couleur de carte | Données dynamiques | États possibles | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2 | `SleepGuards` | oui | oui | 79 | Sleeping Guards 60s | Guards & police sleep 60s | `UI_Icon_Sleep` | #5b4be0 | prix (Roblox) ; nom, effet (écrits par le code) | à vendre · caché si le boost n'est pas prêt | boost du HUD |
| 3 | `OpenNow` | oui | oui | 19 | Open Now | Unlock now | `UI_Icon_DP_OpenNow` | #18b894 | prix (Roblox) ; nom, effet (écrits par le code) | prix du palier selon l'attente · « No item » / « Almost ready » au clic · « Soon » | paliers=19/39 |
| 4 | `Revenge` | non | non | 25 | Revenge | Teleport behind your thief | `UI_Icon_DP_Revenge` |  | prix (Roblox) ; nom, effet (écrits par le code) | à vendre · « Soon » si Id 0 ou pas codé · achats fermés | Id PROD = 0 : « Soon » en PROD (DEV : ID de Config/ProductIds) |
| 5 | `InstantShutter` | non | non | 29 | Instant Shutter | Close your shop right now | `UI_Icon_DP_InstantShutter` |  | prix (Roblox) ; nom, effet (écrits par le code) | à vendre · « Soon » si Id 0 ou pas codé · achats fermés | Id PROD = 0 : « Soon » en PROD (DEV : ID de Config/ProductIds) |
| 6 | `Luck3` | oui | oui | 79 | ×3 Luck | Rarer boxes for 30 min | `UI_Icon_DP_Luck3` |  | prix (Roblox) ; nom, effet (écrits par le code) | à vendre · « Soon » si Id 0 ou pas codé · achats fermés |  |
| 8 | `ServerLuck2` | oui | oui | 19 | ×2 Server Luck | Whole server · 30 min | `UI_Icon_DP_Luck3` | #3fc1ff | prix (Roblox) ; nom, effet (écrits par le code) ; TitleMult, Title, GainFrom → Gain | palier suivant (une carte) · au plus haut : rachat · [sans RobuxTierCards : « Needs ×N » grisé] · Odds · achats fermés | Luck=2 LuckMinutes=30 |
| 9 | `ServerLuck4` | oui | oui | 49 | ×4 Server Luck | Whole server · 30 min | `UI_Icon_DP_Luck3` | #b15cff | prix (Roblox) ; nom, effet (écrits par le code) ; TitleMult, Title, GainFrom → Gain | palier suivant (une carte) · au plus haut : rachat · [sans RobuxTierCards : « Needs ×N » grisé] · Odds · achats fermés | Luck=4 LuckMinutes=30 |
| 10 | `ServerLuck8` | oui | oui | 99 | ×8 Server Luck | Whole server · 30 min | `UI_Icon_DP_Luck3` | #ffb21a | prix (Roblox) ; nom, effet (écrits par le code) ; TitleMult, Title, GainFrom → Gain | palier suivant (une carte) · au plus haut : rachat · [sans RobuxTierCards : « Needs ×N » grisé] · Odds · achats fermés | Luck=8 LuckMinutes=30 |
| 11 | `CashX2` | oui | non | 19 | ×2 Cash | ×2 income · 30 min | `UI_Icon_GP_x2Cash` | #45d63a | prix (Roblox) ; nom, effet (écrits par le code) ; TitleMult, Title, GainFrom → Gain | à vendre · « Soon » si Id 0 ou pas codé · achats fermés | X2=Cash Id PROD = 0 : « Soon » en PROD (DEV : ID de Config/ProductIds) |
| 12 | `SpeedX2` | oui | non | 19 | ×2 Speed | ×2 treadmill speed · 30 min | `UI_Icon_SpeedBoost` | #f2553a | prix (Roblox) ; nom, effet (écrits par le code) ; TitleMult, Title, GainFrom → Gain | à vendre · « Soon » si Id 0 ou pas codé · achats fermés | X2=Speed Id PROD = 0 : « Soon » en PROD (DEV : ID de Config/ProductIds) |
| 13 | `Lock10` | oui | non | 30 | Lock 10 min | Your shop locked for 10 min | `UI_Icon_GP_FastOpen` | #2fa8f0 | prix (Roblox) ; nom, effet (écrits par le code) | à vendre · « Soon » si Id 0 ou pas codé · achats fermés | LockMinutes=10 Id PROD = 0 : « Soon » en PROD (DEV : ID de Config/ProductIds) |

## BUY CASH

| Ordre | Clé (stable) | Vendue DEV | Vendue PROD | Prix | Nom affiché | Effet | Icône | Couleur de carte | Données dynamiques | États possibles | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | `Cash10` | oui | oui | 29 | 10 Minutes of Cash | 10 min of income | `UI_Icon_DP_Cash_1` | #5bcb3a | prix (Roblox) ; nom, effet (écrits par le code) ; Gain = montant selon le revenu ou la vitesse du joueur | à vendre · « Soon » si Id 0 ou pas codé · achats fermés | Minutes=10 |
| 2 | `Cash30` | oui | oui | 69 | 30 Minutes of Cash | 30 min of income | `UI_Icon_DP_Cash_2` | #3eba4a | prix (Roblox) ; nom, effet (écrits par le code) ; Gain = montant selon le revenu ou la vitesse du joueur | à vendre · « Soon » si Id 0 ou pas codé · achats fermés | Minutes=30 |
| 3 | `Cash60` | oui | oui | 119 | 1 Hour of Cash | 1 hour of income | `UI_Icon_DP_Cash_3` | #22a85a | prix (Roblox) ; nom, effet (écrits par le code) ; Gain = montant selon le revenu ou la vitesse du joueur | à vendre · « Soon » si Id 0 ou pas codé · achats fermés | Minutes=60 |
| 4 | `Cash180` | oui | oui | 249 | 3 Hours of Cash | 3 hours of income | `UI_Icon_DP_Cash_4` | #85a739 | prix (Roblox) ; nom, effet (écrits par le code) ; Gain = montant selon le revenu ou la vitesse du joueur | à vendre · « Soon » si Id 0 ou pas codé · achats fermés | Minutes=180 |
| 5 | `Cash300` | oui | oui | 349 | 5 Hours of Cash | 5 hours of income | `UI_Icon_DP_Cash_5` | #e8a618 | prix (Roblox) ; nom, effet (écrits par le code) ; Gain = montant selon le revenu ou la vitesse du joueur | à vendre · « Soon » si Id 0 ou pas codé · achats fermés | Minutes=300 |
| 6 | `Cash720` | oui | oui | 699 | 12 Hours of Cash | 12 hours of income | `UI_Icon_DP_Cash_6` | #ffc21a | prix (Roblox) ; nom, effet (écrits par le code) ; Gain = montant selon le revenu ou la vitesse du joueur | à vendre · « Soon » si Id 0 ou pas codé · achats fermés | Minutes=720 |

## BUY SPEED

| Ordre | Clé (stable) | Vendue DEV | Vendue PROD | Prix | Nom affiché | Effet | Icône | Couleur de carte | Données dynamiques | États possibles | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | `Speed10` | oui | oui | 19 | 10 Minutes of Speed | 10 min of treadmill | `UI_Icon_DP_Speed_1` | #5bc8ff | prix (Roblox) ; nom, effet (écrits par le code) ; Gain = montant selon le revenu ou la vitesse du joueur | à vendre · « Soon » si Id 0 ou pas codé · achats fermés | SpeedMinutes=10 |
| 2 | `Speed30` | oui | oui | 49 | 30 Minutes of Speed | 30 min of treadmill | `UI_Icon_DP_Speed_2` | #3fb1f5 | prix (Roblox) ; nom, effet (écrits par le code) ; Gain = montant selon le revenu ou la vitesse du joueur | à vendre · « Soon » si Id 0 ou pas codé · achats fermés | SpeedMinutes=30 |
| 3 | `Speed60` | oui | oui | 79 | 1 Hour of Speed | 1 hour of treadmill | `UI_Icon_DP_Speed_3` | #2f95e8 | prix (Roblox) ; nom, effet (écrits par le code) ; Gain = montant selon le revenu ou la vitesse du joueur | à vendre · « Soon » si Id 0 ou pas codé · achats fermés | SpeedMinutes=60 |
| 4 | `Speed180` | oui | oui | 179 | 3 Hours of Speed | 3 hours of treadmill | `UI_Icon_DP_Speed_4` | #2a76d6 | prix (Roblox) ; nom, effet (écrits par le code) ; Gain = montant selon le revenu ou la vitesse du joueur | à vendre · « Soon » si Id 0 ou pas codé · achats fermés | SpeedMinutes=180 |
| 5 | `Speed480` | oui | oui | 399 | 8 Hours of Speed | 8 hours of treadmill | `UI_Icon_DP_Speed_5` | #2a57c2 | prix (Roblox) ; nom, effet (écrits par le code) ; Gain = montant selon le revenu ou la vitesse du joueur | à vendre · « Soon » si Id 0 ou pas codé · achats fermés | SpeedMinutes=480 |

Caisse : chances 30/30/25/10/4/1 (cases Odd_1 à Odd_6), objets Exclusive_DiscoBall, Exclusive_GoldenGramophone, Exclusive_GoldenRocket, Exclusive_CrystalSkull, Exclusive_NeonJukebox, Exclusive_GoldenPlanet.


## Règles d'affichage (RobuxShopController)

Résumées du code (`src/client/Controllers/RobuxShopController.luau`, numéros de ligne du 17/12). Elles disent **quelles cartes existent à un moment donné** : le nombre de cartes d'une section varie, donc la maquette doit prévoir des **listes qui se referment** (aucune hauteur figée pour N cartes).

- **Section** : Passes → GAMEPASSES ; Products → leur Tab (Offers = Starter Pack, Boosts, Cash, Speed) ; boosts du HUD (ShopBoosts) → BOOSTS ; lots de la caisse → Crate (`buildOffers`, :601).
- **Ordre** : Tab puis Order croissant (`TAB_RANK`, :601). Les cartes clonées reçoivent `LayoutOrder = Order` (`cloneCard`, :1747).
- **Starter Pack** : Carte `Featured` montrée seulement tant que l'attribut joueur de fin d'offre est dans le futur (`starterOffered`, :695), sinon cachée.
- **+4 Displays** : Avec `ExtraStands.Gate` : montrée seulement si les présentoirs bonus sont prêts ou si le pass est possédé (`extraStandsShown`, :805).
- **Échelle Speed (×2 → ×64)** : Une seule carte : le palier suivant le plus haut possédé ; au dernier possédé : la carte du dernier, état MAX (`trainingShown`, :822 ; `ladderTop`, :889).
- **Échelle Cash (×2 → ×16)** : Même règle (`cashShown`, :833).
- **Server Luck (×2, ×4, ×8)** : Avec `RobuxTierCards` : une seule carte, le plus petit facteur au-dessus de celui qui tourne sur le serveur ; au plus haut, le plus haut (rachat pour prolonger) (`luckCard`, :857). Sinon toutes, avec « Needs ×N » et carte grisée si le palier manque (`stairsMissing`, :789 ; `ServerLuckHideNext` les cache, :797).
- **Caisse exclusive** : Montrée si `Crate.Live`, chances décidées, et règle Roblox des objets payants au hasard permise pour le joueur (PolicyService + attribut serveur) (`crateShown`, :703). Chances, noms et revenus des 6 cases écrits par le code (:2033).
- **Possédé (gamepass)** : `BuyButton` caché, `Owned` montré s'il existe (sinon rien) ; dernier palier d'une échelle : « MAX » (`refreshCard`, :1386).
- **Pas en vente** : Id = 0, effet pas codé, ou Open Now sans palier créé : « Soon » à la place du prix, bouton visible, aucun achat (`notForSale`, :762).
- **Achats fermés** : Jeu TEST ou achats coupés : texte de test à la place du prix (`purchasesOff`, :583).
- **Prix** : Prix lu chez Roblox (Id) ; à défaut, prix de la Config ; avec `PriceStrict`, « Buy » si le prix Roblox n'est pas lu (`refreshCard`, :1319).
- **Open Now** : Prix du palier selon l'attente du colis qui attend le plus ; sans colis : premier palier, « No item » au clic (`purchaseOf`, :725).
- **Cadeau** : `GiftButton` sur les cartes qui l'ont ; caché pour Server Luck (:1767).
- **Section vide** : Une section sans offre est cachée en entier (`buildV2`, :2011).

## Nombre de cartes par section (ce qui fait varier la mise en page)

- EXCLUSIVE CRATE : 0 (cachée) ou 1 carte, 3 lots.
- STARTER PACK : 0 ou 1.
- GAMEPASSES : VIP (carte du haut `VipFeatured`) + 1 carte d'échelle Speed + 1 carte d'échelle Cash + les autres passes vendus (+4 Displays seulement si son portail est ouvert ou s'il est possédé) : de 3 à 5 cartes de grille selon le joueur et les interrupteurs.
- BOOSTS : boosts du HUD prêts + 1 carte Server Luck + produits Boosts vendus : de 0 à 7 environ.
- BUY CASH, BUY SPEED : nombre fixe de packs vendus (6 et 5 aujourd'hui en DEV).


## Interrupteurs lus (Features : X / XDev)

| Interrupteur | X (PROD) | XDev |
| --- | --- | --- |
| `RobuxShop` | true | nil |
| `RobuxTierCards` | true | true |
| `UiMatchMockups` | false | true |
| `RobuxShopFixes1612` | false | true |
| `RobuxShopV26Fixes1612` | false | true |
| `ServerLuckHideNext` | true | true |
| `ServerLuckStairs` | true | true |
| `ExtraStandsGate` | true | true |
| `ChanceDetailsView` | true | true |
| `LuckOddsHidden` | false | false |
| `RobuxCrate` | false | true |
| `SpeedPacks` | true | true |
| `CashTiers` | true | true |
| `TrainingTiers` | true | true |
| `VipAndX2Boosts` | false | true |
| `LockOffersL901` | false | true |
| `ServerLuck` | true | true |
| `VIPPass` | true | true |
