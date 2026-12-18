# Cadeau Robux (RobuxGift, Cantin 18/12) — rapport

Statut : **FAIT AVEC RÉSERVES** (codé, vérifié auto ; rien de vendable tant que les produits cadeau ne sont pas créés ; achat réel à jouer par Cantin ensuite ; relecture profonde à faire par le chef avant fusion).

- Base : `8000933f`. Commits : `5a35d502`, `0cfdf278`, `b47107a7`, `0612de04`, puis le commit du banc et de ce rapport (branche `worktree-agent-a4a61dfa07248009d`), rien poussé.
- Lancements des bancs : `/c/StealAShop/.lancements-bancs/20261218-104321-0612de04` (arbre `src` `e652b8f2` = commit `0612de04` : 16 SUCCES, `cadeaumut` rouge sur un mutant mal posé par le banc, corrigé sans toucher `src`) ; relance de `cadeau` et `cadeaumut` : voir la réponse au chef.
- Typecheck A/B : A 27 / 0, B 27 / 0, aucune différence, require inconnus 0.
- Mise à jour du 18/12 (décision de Cantin et relecture profonde) : gamepasses offrables, VIP compris (`RobuxGiftPasses = true` / `RobuxGiftPassesDev = true`) ; les 4 points de la relecture sont corrigés (section « Relecture profonde » plus bas).

## Ce qui est codé

| Fichier | Rôle |
| --- | --- |
| `src/server/Services/GiftService.luau` (neuf) | demande `GiftPrompt`, reçu du produit cadeau, DataStore des cadeaux, réception, messages |
| `src/client/Controllers/GiftController.luau` (neuf) | écran de choix `UI_GiftPicker` (celui de Clément s'il existe, sinon version grise aux mêmes noms) |
| `src/client/Controllers/RobuxShopController.luau` | `RobuxShopController.Gift` : boutons cadeau des cartes (rien touché aux chances ni à `ChanceView`) |
| `src/server/Services/MonetizationService.luau` | `Sale.gift`, aiguillage du reçu, `MonetizationService.Gift` (covered, problem, grant), `hasPass` lit `GiftedPasses` |
| `src/shared/Config/Monetization.luau` | `Gifts` (offres, textes, réglages), `GiftsOn()`, `GiftOfferFor()`, `GiftCovered()` |
| `src/shared/Config/ProductIds.luau`, `Features.luau`, `Net/Definitions.luau`, `Contract/UI.luau`, `Types/Profile.luau` | Ids DEV à 0, interrupteurs, remote `GiftPrompt(key, userId)`, écran `UI_GiftPicker`, champs facultatifs du profil |

`DataService` n'est pas touché. `Types/Profile` : seulement des champs facultatifs documentés dans `Monetization` (créés au premier besoin, pas de `TEMPLATE`, pas de version) — rangés là parce que la remise à zéro d'AdminService garde `Monetization` entier.

## Choix techniques

1. **Un produit développeur « cadeau » par offre** (pas le mécanisme d'intention sur le produit normal). Un reçu ne porte aucune note : avec le produit normal, un reçu rappelé plus tard (acheteur parti, autre serveur) ne se distingue pas d'un achat pour soi et l'effet irait au mauvais joueur. L'Id du produit cadeau dit seul « cadeau de telle offre » ; seul le destinataire vient d'une intention écrite dans le profil de l'acheteur avant la fenêtre d'achat, puis liée au `PurchaseId` dès que le reçu arrive.
2. **Durable avant d'accepter les Robux** : le reçu écrit d'abord le cadeau dans une DataStore propre (`GiftInbox`, clé `Player_<UserId du destinataire>`, `UpdateAsync`, une entrée par `PurchaseId`), puis seulement note le `PurchaseId` chez l'acheteur ; `PurchaseGranted` quand sa sauvegarde le contient. Écriture ratée : `NotProcessedYet`, rien noté.
3. **Une seule fois** : le destinataire range les cadeaux dans son profil (`GiftInbox`), les reçoit (`GiftDone[PurchaseId]`), et l'entrée n'est retirée de la DataStore qu'après la sauvegarde de son profil. Un `PurchaseId` de `GiftDone` n'est plus jamais donné, même si le reçu ou la DataStore le ramènent.
4. **Destinataire parti** : même chemin (le cadeau attend dans la DataStore) ; lu 5 s après le chargement de son profil, puis toutes les 300 s (cadeau payé sur un autre serveur).
5. **Sans produit créé** (état du dépôt, et jeu TEST) : ni DataStore ouverte, ni lecture, ni boucle, ni écriture de profil, boutons cachés.
6. **Gamepasses offrables, VIP compris** (Cantin 18/12 ; `RobuxGiftPasses = true` / `RobuxGiftPassesDev = true`, lus à chaque demande par `Monetization.GiftPassesOn`) : cadeau noté pour toujours dans `Monetization.GiftedPasses` du destinataire, lu par `hasPass` avant toute réponse de Roblox (donc attribut `Pass<Clé>`, accroches des revenus et du tapis, Auto Collect, présentoirs, cache). Refus « Already owned » avant la fenêtre d'achat : gamepass possédé, palier plus haut de la même échelle, même cadeau déjà dans son profil, dans sa DataStore (lue avant la fenêtre), en fenêtre chez un autre acheteur, ou payé sur ce serveur et pas encore donné. Recoupé : aucun gamepass proposé (bouton caché, demande ignorée), mais les offres restent connues : un cadeau de gamepass déjà payé est toujours reçu et livré.

## État final (Cantin 18/12, dernière décision)

- `RobuxGift = true`, `RobuxGiftPasses = true` (et `…Dev`) : cadeau allumé, gamepasses hors échelle offrables (VIP, Auto Collect, Long Lock, +4 Displays).
- `RobuxGiftTiers = false` / `RobuxGiftTiersDev = false` : **Réserve** — cartes à paliers (×2 à ×64 Cash, ×2 à ×64 Speed) pas offrables : bouton caché, demande refusée ; un cadeau d'échelle déjà payé reste reçu et livré. À décider avant de rallumer : la carte d'une échelle montre le palier suivant de l'acheteur, pas celui du destinataire.
- Ligne de Réserve à écrire par le chef dans `docs/claude/RESERVE-prochaines-MAJ.md` : « Cadeau des cartes à paliers — `RobuxGiftTiers`, `RobuxGiftTiersDev` — Cantin 18/12 : “pour les cartes à paliers ×2 ×4 ×8 Cash et Speed, ça on met en réserve” — manque : règle du palier proposé, 12 produits cadeau d'échelle à créer — banc `cadeau`, passe paliers ».

## Produits à créer par le chef (18)

Au nom du groupe, tarification régionale et gérée coupée, dans le DEV (`Config/ProductIds`, clé de gauche) et la PROD (`Config/Monetization`, table `GIFT_PROD_IDS`, clé sans « Gift »). Le prix du code vient de l'offre offerte : le prix Roblox doit être celui du tableau.

| Clé DEV | Nom Roblox | Prix (R$) |
| --- | --- | --- |
| GiftVIP | Gift: VIP | 249 |
| GiftAutoCollect | Gift: Auto Collect | 99 |
| GiftFastOpen | Gift: Long Lock | 99 |
| GiftExtraStands | Gift: +4 Displays | 349 |
| GiftCash10 | Gift: 10 Minutes of Cash | 29 |
| GiftCash30 | Gift: 30 Minutes of Cash | 69 |
| GiftCash60 | Gift: 1 Hour of Cash | 119 |
| GiftCash180 | Gift: 3 Hours of Cash | 249 |
| GiftCash300 | Gift: 5 Hours of Cash | 349 |
| GiftCash720 | Gift: 12 Hours of Cash | 699 |
| GiftSpeed10 | Gift: 10 Minutes of Speed | 19 |
| GiftSpeed30 | Gift: 30 Minutes of Speed | 49 |
| GiftSpeed60 | Gift: 1 Hour of Speed | 79 |
| GiftSpeed180 | Gift: 3 Hours of Speed | 179 |
| GiftSpeed480 | Gift: 8 Hours of Speed | 399 |
| GiftCashX2 | Gift: ×2 Cash (30 min) | 19 |
| GiftSpeedX2 | Gift: ×2 Speed (30 min) | 19 |
| GiftLock10 | Gift: Lock 10 min | 30 |

Vérifiés en littéraux par le banc : VIP 249, Auto Collect 99, +4 Displays 349, Cash10 29, Cash720 699, Speed10 19, Speed480 399, ×2 Cash 19, ×2 Speed 19, Lock 10 min 30. Les 8 autres prix (Long Lock 99, Cash30 à Cash300, Speed30 à Speed180) sont relus dans `Config/Monetization` : à recouper avec les produits normaux chez Roblox en créant.
À ne pas créer (Réserve) : les 12 produits des échelles (`GiftDoubleCash`, `GiftCashTier4` à `64`, `GiftDoubleSpeed`, `GiftDoubleTraining`, `GiftTrainingTier8` à `64`). Pas de produit pour ×2 Luck, ×3 Luck, Open Now, Starter Pack, Sleeping Guards, Invisible.

## V0 et écarts à trancher

1. **Pas offrables, en plus des boosts du serveur et de la caisse** (V0, confirmées par le chef le 18/12) : ×2 Luck et ×3 Luck (règle des objets payants au hasard du destinataire), Open Now (le palier et le prix dépendent de l'objet qui attend chez le destinataire), pack de départ, Sleeping Guards, Invisible ; bulles payantes et +1 Level n'ont ni carte ni bouton cadeau dans la boutique (ils se vendent au tapis).
1 bis. **Carte d'une échelle** (×N Cash, ×N Speed) : la boutique ne montre que le palier suivant de l'acheteur ; son bouton cadeau offre donc ce palier-là. Un acheteur au ×16 ne peut pas offrir le ×2. Le destinataire est refusé s'il a ce palier ou un plus haut.
2. **Boutons cadeau, interrupteur allumé** : montré seulement si l'offre peut être offerte maintenant (produit créé, achats permis). Deux effets visibles : (a) tant qu'aucun produit n'est créé, les boutons cadeau des cartes Gamepasses, Cash et Speed, aujourd'hui visibles et sans effet, sont cachés ; (b) dans `BoostsSection`, Clément a posé les `GiftButton` à `Visible = false` (relevé du DEV du 18/12) : le code les montre pour ×2 Cash, ×2 Speed et Lock 10 min une fois leurs produits créés. À faire valider par Clément. La carte du gamepass ×2 Luck (modèle hors écran) garde son bouton caché.
3. **Pack d'argent ou de Speed offert** : le montant est celui du destinataire (ses revenus, son tapis), pas celui affiché sur la carte de l'acheteur.
4. **Reçu sans destinataire connu** (serveur arrêté entre la fenêtre d'achat et toute sauvegarde) : `NotProcessedYet`, rien donné ni noté, acheteur prévenu ; il reste en attente chez Roblox.
5. **Limite connue** : signal de fin de fenêtre perdu + achat payé + reçu en retard de plus de 120 s + même offre offerte entre-temps à un autre joueur : le premier reçu va au second destinataire, le second attend. Rien n'est donné deux fois ni accepté sans don.
6. Deux messages chez le destinataire d'un produit (« +$500 added to your cash! » du don, puis « Ann gifted you … »).
7. L'entrée de la DataStore du destinataire contient l'UserId et le nom affiché de l'acheteur (à savoir pour une demande d'effacement de données).

## 2e relecture (corrections du 18/12)

- 3 mutants du relecteur ajoutés et rouges (`relecture`, `lecturepanne`, `envolgarde`) avec leurs vérifications en section 4 : deux demandes au même instant = une seule fenêtre ; DataStore illisible = aucune fenêtre pour un gamepass ; écriture ratée puis nouvelle demande acceptée.
- Mineurs : profil pas resauvegardé si la même intention est déjà dans la dernière sauvegarde ; « can't receive » avec le nom du joueur ; « already owns » nomme le palier réellement possédé ; `inFlight` vidé au départ du destinataire.
- Règle du palier proposé par une carte d'échelle : pas changée (Réserve).

## Relecture profonde (corrections du 18/12)

1. **Gamepass payé deux fois pour le même destinataire** : `inFlight[destinataire][clé]` posé dans `onReceipt` avant l'écriture de la DataStore, retiré si l'écriture échoue ou quand `deliver` a donné ; lu au refus « already owns » (`onTheWay`). En plus, pour un gamepass, la demande lit la DataStore du destinataire avant d'ouvrir la fenêtre (cadeau payé sur un autre serveur, pas encore relu), puis revérifie tout après ce yield. Reste possible : deux serveurs différents ne se voient pas (le destinataire n'est que sur l'un des deux, donc un seul peut ouvrir la fenêtre).
2. **Retour arrière** : les offres de gamepass sont toujours dans `Gifts.Offers` / `ByKey` et dans `buildSales` ; `RobuxGiftPasses` ne joue que dans `GiftOfferFor` et `onGiftPrompt`.
3. **Couverture** : une vérification par effet d'un gamepass offert (section 8 du banc) et un mutant sur un seul lecteur (`autocollect`).
4. **Mineurs** : intention sauvegardée à chaque fenêtre ouverte ; `Purchases` de l'acheteur élagué après un reçu de cadeau (`MonetizationService.Gift.prunePurchases`).

## Vérifié automatiquement

Banc `tools/ironix/bancs/cadeau-banc/` (ids `cadeau`, `cadeaumut`, inscrits au lanceur), vrais GiftService, MonetizationService, DataService, DisplayService, TrainingService, Net, RobuxShopController et GiftController. Passes serveur : on, sanspass, off, id0, test ; boutique : on, sanspass, off, id0.

- produit et gamepass offerts donnés au bon joueur une seule fois (reçu rappelé, DataStore rejouée, achat ordinaire inchangé) ;
- gamepass offert vu par `HasPass`, l'attribut et les revenus, après « pas possédé » de Roblox, départ et retour ;
- effets, lecteur par lecteur : Auto Collect (`DisplayService.HasAutoCollect`), +4 Displays (`GetExtraSlots` = 4), ×8 Speed (gains du tapis ×8), VIP (+15 % de revenus, gains du tapis ×1,15), gardés au retour ;
- refus avant la fenêtre : déjà possédé, palier plus haut, cadeau du même gamepass en cours d'écriture (2e acheteur pendant le yield) ou gardé dans la DataStore, fenêtre d'un autre acheteur, soi-même, offre interdite ou inconnue, joueur absent, arguments faux (arrêtés par Net) ;
- une fenêtre à la fois, abandon, fenêtre sans réponse oubliée après 120 s ;
- destinataire parti puis revenu : donné une fois, DataStore vidée ;
- DataStore en panne (rien accepté, rien perdu), don en erreur chez le destinataire (gardé, refait une fois) ;
- passes coupées : `sanspass` (aucun gamepass proposé ; reçu payé avant la coupure et cadeau gardé dans la DataStore livrés), `off` (aucune fenêtre, cadeaux déjà payés livrés), `id0` et `test` (rien lu, rien écrit) ;
- boutique : boutons montrés seulement sur une offre offrable, écran de choix, « Already owned » sur un joueur qui a le gamepass (ligne sans effet), `GiftPrompt("Cash10", 203)` envoyé une fois.

Mutants (`mutants.sh`, 12) : cadeau à l'acheteur, donné deux fois, Robux acceptés sans cadeau gardé, Roblox qui retire le gamepass offert, soi-même, déjà possédé, Server Cash offrable, fenêtre ouverte interrupteur coupé, intention gardée après le reçu, 2e acheteur accepté pendant l'écriture, Auto Collect qui ne voit plus le cadeau, offres de gamepass retirées quand l'interrupteur est recoupé.

Pas couvert par un effet mesuré : titre VIP (`PlayerTitleService`) et Quick / Long Lock (`SkillTreeService`, `UnboxService`) ne sont pas chargés dans ce harnais ; ils lisent `MonetizationService.HasPass`, vérifié pour VIP et FastOpen offerts.

Voisins verts sur le commit `0612de04` : catalogue950, achats1312, achatsdecisions, robuxbulles, boutique1412, boutique1612, offlinex2, opennowboutique, robuxcrate, rubanachats, p1boutique, pc1712achatst761, pc1712achatsl911, pc1712achatslonglock, pc1712achatsl467level.

- `boutique1412` : une attente changée exprès (V1b « GiftButton gardé » → caché sans cadeau possible), copie `tests.v26.boutique.luau.avant-cadeau`.
- Rouges déjà sur la base `8000933f` (relancés dessus, mêmes motifs, pas liés) : `l467level` (passe noid, Ids PROD posés le 17/12), `boutiquev26` (CashTier16), `pc1712donneesachats` (copie des tests impossible).
- `oddsfix` : absent de ce worktree (autre agent).
- `bancs.sh planifier cadeau cadeaumut` dit « script introuvable » tant que la branche n'est pas fusionnée (il lit `/c/StealAShop`).

## Pas vérifié

- Aucun achat réel, aucun Play, aucune vraie DataStore (fausse DataStore du banc).
- Le rendu de la version grise de `UI_GiftPicker` (jamais vue à l'écran, ni sur téléphone).
- Les corrections de la relecture profonde n'ont pas été relues par un relecteur indépendant (`0cfdf278..HEAD`).

## Ce que Cantin doit acheter pour vérifier (après création des produits et publication du DEV)

Fiche (catégorie achats) — deux comptes sur le même serveur DEV, 10 min.

- Préparer : compte A (acheteur), compte B qui n'a pas Auto Collect ; produits `GiftCash10`, `GiftCashX2` et `GiftAutoCollect` créés (Ids posés, DEV publié). Sur les cartes ×N Cash et ×N Speed, aucun bouton cadeau (Réserve).
- Faire : A ouvre la boutique, bouton cadeau de « 10 Minutes of Cash », choisit B, paie. Puis bouton cadeau de « ×2 Cash » 30 min, choisit B, B quitte le jeu avant que A paie, A paie, B revient. Puis bouton cadeau d'Auto Collect, choisit B, paie ; B quitte et revient.
- Observer : B reçoit l'argent et « A gifted you 10 Minutes of Cash! », annonce en haut ; A ne reçoit rien ; au retour de B, le ×2 Cash démarre une seule fois ; Auto Collect marche chez B, sa carte dit « Owned », encore après son retour ; A ne peut pas le lui offrir une 2e fois (B grisé « Already owned »).
- Problème si : A reçoit l'effet, B le reçoit deux fois ou jamais, Robux pris sans cadeau.
- Déjà vérifié auto : tout le reste (refus, reçu rappelé, pannes).

## À faire par le chef

1. Créer les 18 produits (DEV puis PROD) et poser les Ids.
2. Ligne de Réserve des cartes à paliers (texte dans « État final »).
3. Doc partagé : remote `GiftPrompt` (9.4), écran `UI_GiftPicker` (2.2), journal des décisions.
4. Demande à Clément (liaison), texte ci-dessous.

## Demande pour Clément (prête à coller dans la liaison)

> **L-NNN — Écran de choix du cadeau `UI_GiftPicker` (Cantin 18/12).** Dans la boutique Robux, le bouton cadeau d'une carte ouvre maintenant le choix du joueur à qui offrir l'offre. Tu n'as pas encore cet écran : le code pose une version grise en attendant, et prendra le tien dès qu'il est dans `StarterGui` avec ces noms (contrat dans `src/shared/Contract/UI.luau`) :
> - `UI_GiftPicker` (ScreenGui, `Enabled = false`) ;
> - `Root` ;
> - `Root.Title` (TextLabel : le code écrit « Gift ×2 Cash to… », ou « No other player on this server ») ;
> - `Root.CloseButton` (bouton) ;
> - `Root.List` (liste qui défile, jusqu'à 5 lignes) ;
> - `Root.List.Template` (une ligne, `Visible = false`, clonée par joueur ; toute la ligne se clique, au moins 44 px de haut sur téléphone), avec `Avatar` (ImageLabel, portrait du joueur), `PlayerName` (TextLabel) et `Owned` (« Already owned », caché par défaut ; montré pour un joueur qui a déjà le gamepass offert).
>
> Le code ne touche que `Enabled`, les textes, l'image d'`Avatar`, la visibilité d'`Owned` et les clones de `Template`. Téléphone d'abord.
> Deux points sur tes cartes : (1) les `GiftButton` de `BoostsSection` (Template, Template_Cash, Template_Speed, Template_OpenNow) sont à `Visible = false` dans le DEV : le code les montrera sur ×2 Cash, ×2 Speed et Lock 10 min quand ces cadeaux seront en vente — dis si leur place et leur taille te vont ; (2) un bouton cadeau n'est plus montré que sur une offre qu'on peut vraiment offrir (jamais sur un boost du serveur, la caisse, ×2 Luck, ×3 Luck ni Open Now).
> Où : place DEV, `StarterGui/UI_GiftPicker`. Comment le code le trouve : par son nom dans le PlayerGui (`GiftController`).
