# Prochaine publication PROD : le dossier (23/12/2026)

Rien n'est publié. Cantin décide. De la PROD actuelle `47120c77` (20/12, 17 h 58) vers `59d6a98a` (23/12, déjà dans Studio).

Lu dans le code de `59d6a98a` et dans la place DEV en Edit, sans Play et sans rien écrire. **Aucune des nouveautés n'a été jouée.**

**26/12 : les essais à jouer et le tri des 88 réglages encore éteints en PROD sont dans `docs/claude/essais/2026-12-26_avant-publication.md`, qui passe avant les parties 1, 2 et 5.A de ce dossier.**

## Mise à jour du 24/12 au soir (à lire avant le reste)

- **Le mur** : samedi 2 janvier 2027, 16 h de Paris (Cantin). Dans le code (`NotBefore`) ; pour la PROD d'aujourd'hui, clé Configs `NextZone_UnixTime = 1798902000`, à poser par Cantin (l'outil n'a pas le droit d'écriture). La zone 7 ne s'ouvre donc plus le 26/12.
- **Le tuto a changé** : `TutorialGiftEarly` est éteint partout. À la place, `TutoHoverboardEnd` : Hoverboard et « TUTORIAL COMPLETE! » à la toute fin. **À allumer avec `EarlyPrices`**, sinon le cadeau redevient le Galaxy Projector et casse les prix du début. T-902 se joue avec ce réglage (celui du DEV).
- **Plus de consigne après le tuto** (`TutoAfterGuide` éteint) et **barre de zone sur le tapis seulement** : `NextZoneOffMatHidden` agit maintenant seul (il est déjà à `true` pour la PROD).
- **Partent ensemble ou pas du tout** : écran v38, panneau du hub à 5 cases et `ExclusiveCrateFive` ; modèle de barre v9 et `ZoneGoalV9` ; `SpeedOfferNextTier` et la carte Speed.
- **La chute des joueurs** (L-1049) est à publier sans attendre : elle ne marche plus sur les avatars que Roblox crée aujourd'hui.
- **Décidé par Cantin le 25/12** : `FrictionMeasures` part allumé ; un jour manqué ne fait plus reculer les récompenses du jour ; un objet capturé tombe toujours au sol ; home run même si l'intrus n'a rien volé ; coup à travers sa vitre même boutique verrouillée ; Long Lock sans effet pendant une panne d'alarme.
- **Luck par paliers, le jour où `LuckLadder` part**, dans cet ordre (relecture du 25/12) : (1) créer 5 passes neufs au nom du groupe : ×2 à 19 R$, ×4 (49), ×16 (199), ×32 (399), ×64 (799) ; (2) dans `Config/Monetization` : `DoubleLuck` prend l'Id du ×2 neuf, `LuckTier8` prend l'Id de l'ancien pass (2130518376), les autres leurs Ids ; `LuckLadder = true` ; (3) juste avant de publier : renommer l'ancien pass « ×8 Luck » et le passer de 199 à **99 R$, jamais à 19** (à 19, on ne saurait plus qui avait payé 199 : irréversible) ; (4) publier. Acheté à 99 R$ sur un vieux serveur : ×2, puis ×8 après la mise à jour. Déjà codé (25/12) : la carte Luck ne se vend pas tant que Roblox n’a pas dit ce que le joueur possède, pour qu’un ancien acheteur ne paie pas la ×4 pour rien.
- **Après la publication** : un vrai achat de gamepass en PROD (au DEV, un achat de test est donné sans confirmation, il ne prouve plus rien). Si la clé `NextZone_UnixTime` a été posée, la retirer.
- **Zone 7 : force 8M** (la zone 6 demande 4M). Seul, il faut une arme de la zone 7 (Giant Nigiri, Giant Chopsticks) ou la Fish Bone (zone 8) ; au Magma Hammer, à deux. Vérifier avant d'ouvrir la zone 7 en PROD qu'au moins une de ces armes y est en vente.
- **Essayé par Claude dans Studio, à deux joueurs, sans image** : tuto entier, vol, défense, duel, home run, police, achats. Ne remplace ni T-902, ni T-904, ni T-913.
- **Nuit du 25/12, en plus** : partent allumés, affichage seul : `RobbedOneDisplay`, `Screens2512`, `StoreInfoNear`, `EventDisplay`, `TreadmillNewLast`. Partent éteints, jusqu'à l'essai de Cantin : `UltraPerf` (écrit un réglage dans la sauvegarde), `BatSeenHit`, `HomeRunLastThief`, `EventZones`. `RepairWhenEmpty` et `Traps` : éteints partout (Cantin 25/12). Sans interrupteur : un objet attrapé tombe toujours au sol, zone 7 à 8M de force.
- **À vérifier dans la PROD** : Creator Hub > PROD > Settings > Security, l'accès aux images modifiables (« EditableImage », API Mesh / Image) comme dans le DEV. Sans lui, rien ne plante, mais le nuage de poussière des ouvriers reste sans image et la console affiche une ligne rouge.

## En bref

1. **73 fonctions s'allument**, plus des valeurs changées sans interrupteur. Une quinzaine touchent le début de partie, l'argent ou les achats : il faut T-902, T-904 et T-913 avant (33 min).
2. **T-902 au DEV ne montre pas le même jeu que la PROD.** Au DEV, 11 fonctions de plus tournent, dont 8 se voient dans les 30 premières minutes. Soit elles partent aussi, soit T-902 est à jouer avec elles coupées (partie 2).
3. **La copie se nettoie en 24 retraits, 504 456 objets.** Un seul piège : garder `ServerStorage/_ZonesAVenir/Zone_7`, malgré son nom en `_`.
4. **Le mur promet le 26/12 à 16 h.** Sans action, il affiche « SOON » une minute, puis repart pour 7 jours. La zone 7 peut s'ouvrir par une clé, sans republier, mais il faut **redémarrer tous les serveurs** (partie 4).
5. **À faire avant de figer le code** : les identifiants des deux notifications s'écrivent dans le code. Créés après, ils demanderaient une autre publication.

**Décisions attendues de Cantin**

| | Question | Conseil |
|---|---|---|
| **Décidé** | **Cantin, 23/12, « Oui, tout »** : D1 = chemin A, le groupe « première partie » part, chaque fonction dont l'essai est passé ; D2 = la zone 7 s'ouvre le 26/12 à 16 h si son essai au DEV passe, sinon « SOON » ; le correctif du gamepass (C43) part. Reste D3, le jour, et l'oui final | — |
| D1 | Le groupe « première partie » part-il avec cette publication ? | Oui, chaque fonction dont l'essai est passé |
| D2 | La zone 7 s'ouvre-t-elle le 26/12 ? | Seulement si elle a été jouée au DEV avant ; sinon repousser le mur |
| D3 | Quel jour publier ? | Dès les essais passés. Jamais un dimanche soir si `MoneyFixes2212` part |

---

## 1. Ce qui part : les 73 fonctions

« — » : ni argent, ni achat, ni sauvegarde, ni première minute. **Aucune fiche** : la fonction touche une de ces catégories et aucun essai ne la vise.

### Début de partie (17)

| Interrupteur | Pour le joueur | Essai |
|---|---|---|
| `TutorialGiftEarly` | Hoverboard offert dès le premier vol encaissé, verrouillé 3 min au lieu de 15 | **T-902** |
| `EarlyPrices` | Prix du début baissés (tapis 4 à 10, présentoirs, étage), Hammer à 250 M $ | **T-902** |
| `Zone2Sign` | Panneau de la zone 2 à 3 000 de Speed au lieu de 15 000 | **T-902** |
| `Zone3Sign` | Panneau de la zone 3 à 300 000 au lieu de 1,6 M | **T-902** |
| `Zone4Sign` | Panneau de la zone 4 à 60 M au lieu de 170 M | Aucune fiche ; à regarder en jouant |
| `RarityDiscoverySpeed` | Bonus de Speed à la première rareté de chaque zone, une fois à vie | **T-904**, T-902 |
| `TutoPadCash` | La flèche montre la dalle d'argent ; rester dessus suffit | **T-902** |
| `TomorrowGift` | « Tomorrow: Zone 3 item! », une seule fois | **T-902** |
| `NotificationAskAtGift` | La demande de notifications vient juste après le tuto | **T-902** |
| `ReturnNotifications` | Rappels « objet déverrouillé » et « cadeau prêt » ; **rien ne part sans les deux identifiants** | Aucune fiche |
| `OneOfferAtATime` | Une seule fenêtre du jeu à la fois | **T-902** |
| `BeginnerRobShield` | Débutant impossible à voler : 15 min de jeu, ou jusqu'à sa première porte cassée | **T-902** |
| `TutoGiftMeasures` | Rien de visible : mesure le Hoverboard repris et exposé | — |
| `NextZoneAlways` | But de vitesse, et annonce à l'arrivée dans une zone | **T-902** |
| `NextZoneOffMatHidden` | Sans effet en PROD tant que `TutoAfterGuide` est éteint (`e581ee22`) : le but reste aussi hors du tapis, en petit | **T-902** |
| `NextZoneBarV8` | Nouvelle barre : vitesse, tête du joueur, monument, « OPEN! » | **T-902** |
| `HubInviteGuard` | Plus de fenêtre d'invitation pendant le tuto ou objet en main | **T-902** |

### Offres et achats (8)

| Interrupteur | Pour le joueur | Essai |
|---|---|---|
| `StarterPackAfterCash` | Starter Pack 45 s après le premier encaissement, au lieu de 3 min après le tuto | **T-902**, achats ouverts |
| `SpeedOfferOnCatch` | Attrapé en zone 2 : offre ×2 Speed à vie, une fois par séance. Sans le bouton de Clément, **toute la boutique Robux s'ouvre** | **T-902**, achats ouverts |
| `PassTrials` | Un essai gratuit de gamepass s'arrête vraiment à la fin | **T-908**, après la PROD |
| `ServerOffersHidden` | Plus d'offres Server Luck, Cash et Speed ; ce qui est payé reste livré | Aucune fiche |
| `SuccessOnConfirm` | L'effet de réussite attend la réponse du serveur | — (affichage) |
| `UnlockCardsV5` | Cartes « Unlocked » refaites, valeur avant et après | — (affichage) |
| `UpgradesBoardLook` | Écran Upgrades selon la planche de Clément | — (affichage) |
| `SmallScreens2212` | Petits défauts d'écrans corrigés (Upgrades, Index, roue, alerte de vol) | — (affichage) |

### Voler, casser, porter (19)

| Interrupteur | Pour le joueur | Essai |
|---|---|---|
| `HeistFixes2212` | Un colis commencé avant le départ du camion se finit ; plus de portage perdu à mi-chemin | Aucune fiche : **objets donnés ou rendus** |
| `ItemKeepsOdds` | Le « 1 IN N » du présentoir est celui de l'ouverture | Aucune fiche : écrit dans la sauvegarde de l'objet |
| `WindowHitSmooth` | Un coup vu sur une vitrine compte, même avec un réseau lent | T-902 en passant |
| `LockpickSnap` | L'aiguille du crochetage s'arrête à l'appui | T-902 en passant |
| `NpcCatchRepair` | Attrapé dans un magasin : sorti, et la vitrine se refait tout de suite | — |
| `NpcCatchWorkers`, `WindowRepairWorkers` | Les ouvriers réparent, boutiques des joueurs comprises | — |
| `WindowGlassUnstick` | Une vitrine refaite ne reste plus invisible | — |
| `CarryInHands` | L'objet reste dans les mains en prenant et en posant | — |
| `CarryFadeForAll` | Gros objet porté translucide pour tous | — |
| `CarryZoom` | Plus l'objet est gros, plus la caméra recule | — |
| `SecuredBanner` | « ITEM SECURED » en bandeau de 2 s au lieu de la grande carte | — |
| `RobBanDistinct` | « You can't rob this shop » séparé du vrai verrou | — |
| `SafeZoneBat`, `SafeHitInPlace` | En zone sûre, un coup se voit mais ne pousse pas | — |
| `UpperGlassBurst` | La vitre de l'étage éclate aussi | — |
| `OwnerWindowExit` | Le propriétaire peut sortir par la vitre poursuivre un voleur | — |
| `StealStreak` | Vols d'affilée comptés, rien à l'écran | — |
| `WeeklyDefenseBoard` | Défenses de la semaine comptées ; invisible sans le panneau de Clément | Aucune fiche : écrit dans la sauvegarde |

### Armes et animations (7)

| Interrupteur | Pour le joueur |
|---|---|
| `FullBodyHits`, `WeaponOwnAnims` | Coups propres à chaque arme ; coups d'avant tant que Clément n'a pas posé ses animations |
| `WeaponHitFx` | Effet de coup propre à chaque arme (19 modèles présents) |
| `TreadmillNewModels` | Dix nouveaux tapis |
| `GuardLife` | Vigile qui sifflote, sursaute et dort ; rien tant que les animations manquent (absentes au 23/12) |
| `PasserbyLife2212` | Passants aux virages arrondis, avec des gestes |
| `DecorLoops` | Décors animés ; aucun dans la map des zones 1 à 6 aujourd'hui |

### Écrans, annonces et sons (11)

| Interrupteur | Pour le joueur |
|---|---|
| `BigAnnounceRarity` | « Bob GOT », fond à la couleur de la rareté |
| `BoxAnnounceCard` | Carte « LEGENDARY BOX, ZONE 6 » au lieu du bandeau |
| `ScreenFixes2212` | Une fenêtre fermée ne revient plus toute seule |
| `HudPerDevice` | Places du HUD selon l'appareil ; rien ne bouge avant la pose de Clément |
| `HidePlayerList` | Liste des joueurs de Roblox cachée |
| `DisplayHidesHotbar` | La barre du bas se cache sous la fenêtre Display |
| `OutlineOwnShopOff` | Moins de contours dans sa propre boutique |
| `OpeningHeistMusic` | La musique de braquage continue pendant l'ouverture |
| `SettingsScrollTick` | Petit son en faisant défiler les réglages |
| `ItemRainGround` | La pluie d'objets tombe dans les six zones. Donne des objets, aucune fiche ; événement lancé par un admin |
| `AdminPollsTab` | Sondages, lancés par un admin |

### Fluidité, rien à voir (11)

`HudIdleLite`, `VanBarsLite`, `PlotDoorLite`, `NpcFarPace`, `NpcFarFreeze`, `RegisterAttributeOff`, `ClientScanQuery`, `ClientRepeatLite`, `GuardRayThrift`, `GuardFarSweep`, `GuardGaitThrift`.

### Changé sans interrupteur, ou coupé

- **Open Now : 19 / 39 / 59 / 99 R$**, pour un antivol de 10 s à 24 min selon la rareté : **T-913**. Seul un retour de version annule ces valeurs.
- Porte d'une boutique 30 à 40 PV, marque rouge 10 s, camion à 4 colis, premier cadeau de temps de jeu à **1 min** (« 1 MIN » est bien écrit dans la place).
- Deux fonctions s'éteignent : `StealHoldLonger` (voler redevient 1 s) et `UpgradesBestTag`.

---

## 2. Ce qui reste au DEV : 43 fonctions

La passation parle de 22 : c'est l'ancien compte, avant l'allumage du 23/12.

### Le groupe « première partie » (11)

« 30 min » : un compte neuf le voit-il dans ses 30 premières minutes ?

| Interrupteur | 30 min | Ce qu'on voit | Risque | Essai |
|---|---|---|---|---|
| `LoadingBreak` | **Oui**, dès la 1re seconde | L'avatar casse l'écran de chargement | Fort : bloqué, le joueur ne joue pas | **T-911** (3 min) |
| `TutoFixes2212` | **Oui**, pendant le tuto | Jamais de magasin vide visé, alerte avant la nuit, second vol de 2 min | Moyen : tuto bloqué | T-902, T-917 |
| `TutoRewardScreen` | **Oui**, fin du tuto | Écran du Hoverboard, OK ou 8 s | Moyen : écran qui reste | T-902 |
| `TutoAfterGuide` | **Oui**, juste après | Une consigne et une flèche jusqu'à la zone 2 | Moyen : deux consignes qui alternent | T-917 (8 min) |
| `StarterPackAfterGift` | **Oui**, vers 4 à 6 min | Starter Pack après le Hoverboard exposé | Faible : l'offre vient plus tard | T-917, achats ouverts |
| `NewPlayerLuck` | **Oui**, 10 min, caché | Seul le score LUCK de l'ouverture monte (environ ×2,4) | Faible : +17 % de revenu à 15 min, au simulateur | T-902 |
| `PromptDynamic` | **Oui**, partout | Le bouton E suit l'objet et grandit | **Fort : sans bouton E, plus rien ne se vole** | **T-903** (5 min) |
| `NightStreetOpen` | **Oui**, à 8 min au plus | Ni mur ni téléportation ; caisses refaites à la nuit et à l'aube | Moyen : touche camion, fourgon et événements. Argent ×1,97 la première heure à six dans la même zone, ×1 seul (simulateur) | T-902, qui voit deux nuits ; pas de fiche à elle |
| `AntiCheat2212` | Non, sauf erreur | Rien, sauf un objet rendu à tort | Moyen : objet perdu par un joueur honnête | **T-912** (10 min) |
| `MoneyFixes2212` | Non (sauf « tout vendre ») | Receleur, cadeaux, fin de semaine | Moyen : argent et sauvegarde | **T-914** (3 min) |
| `OfflineDoubleFix` | Non | ×2 hors ligne après une longue fenêtre d'achat | Faible, mais c'est un achat | **T-910** (3 min) |

**T-902 seul ne valide que cinq d'entre elles** (`TutoFixes2212`, `TutoRewardScreen`, `NewPlayerLuck`, `NightStreetOpen`, et `TutoAfterGuide` si on suit les consignes jusqu'à la zone 2). Les autres ont leur essai.

**Deux chemins, pas de mélange**
- **A, conseillé** : jouer le parcours avec le groupe allumé, puis passer à `X = true` chaque fonction validée, dans un commit, **avant** de faire la copie. Les prérequis (`LuckP3`, `LoadingReal`, `TutorialGiftMessage`, `TutorialV5`) sont déjà allumés en PROD.
- **B** : publier les 73 seules. Alors T-902 se joue avec les 11 coupées au DEV. Sinon l'essai montre une nuit sans mur et un guide que les vrais joueurs n'auront pas.

Une fonction qui rate reste au DEV ; elle s'allumera plus tard par sa clé `Feature_<Nom>`. Seul ce qui dépend d'elle se rejoue.

### Ce qu'un compte neuf voit au DEV et pas en PROD, hors de ce groupe

| Différence au DEV | Effet sur T-902 | Que faire |
|---|---|---|
| **Achats coupés** (`DevPublishedPurchases`) | Ni Starter Pack, ni offre ×2 Speed : deux nouveautés invisibles | Clé `Feature_DevPublishedPurchases` = `true` ; vrais Robux |
| `CarryWeightPhysics` | Objet lourd = plus lent après le tuto : la fuite en zone 2 paraît plus dure | Couper |
| `FeaturedStore` | À chaque aube, colis garantis plus rares : début trop riche | Couper |
| `SeenEdgeSignal` | Bords de l'écran éclairés par la lampe du vigile | Couper |
| `StealStreakAura` | Étincelles après 3 vols | Couper |
| `Traps` | Une ligne « Traps » à acheter dans Upgrades | Couper |
| `UnboxAudio61` | Autres sons d'ouverture | Couper |
| `ThiefBounty` | Prime à 5 vols, après 15 min de jeu | Couper |
| `BaseShield` | 10 min de bouclier après un premier vol subi | Couper si l'essai se fait à plusieurs |
| `WindSway` | Arbres du hub qui bougent, sur PC | Sans gravité |
| Zones 7 et 8, aperçus 9 à 12 | Rue plus longue, deux onglets d'Index ; **environ 3 200 objets de décor en plus**, donc un téléphone plus chargé qu'en PROD | Ne pas juger la fluidité là-dessus |
| Compte admin | Bouton ADMIN | Compte secondaire, non admin |

**Clés pour T-902** : Creator Hub > le jeu **DEV** > Configs, type boolean, valeur `false` : `Feature_CarryWeightPhysicsDev`, `Feature_FeaturedStoreDev`, `Feature_SeenEdgeSignalDev`, `Feature_StealStreakAuraDev`, `Feature_TrapsDev`, `Feature_UnboxAudio61Dev`, `Feature_ThiefBountyDev`, `Feature_BaseShieldDev`. Puis un serveur neuf. Les retirer ensuite.

### Le reste (32)

- **À rallumer un jour, sans gêner cette sortie** : les fonctions du tableau ci-dessus (`TrapsThiefOnly` suit `Traps` ; `UnboxAudio61`, sons d'essai, ne part jamais), `BatServerRewind`, `CovetedItems` (T-916), `LockChase`, `WantedList`, `Revenge`, `StealWin`, `PurchasedCard` (T-909), `HillEvent`, `EventActions`, `ProdProfileReset` (T-905, T-906), `Zone7`, `Zone8`.
- **`CelebrationCountdown`** : à publier avant le 31/12, sinon il ne sert plus.
- **Sans effet aujourd'hui** (écran ou produit manquant) : `QuestsPlus`, `ContextOffers`, `ContextDoorSmash`, `ContextWindowSmash`, `ContextQuickGrab`.
- **Outils, jamais en PROD** : `AdminForceUnbox`, `BubbleTrigger`, `FallbackSignal`, `PerfDiag`.

---

## 3. La place : relevé réel du 23/12, en Edit

### À retirer de la copie : 24 retraits, 504 456 objets

| Où | Quoi | Objets |
|---|---|---|
| Workspace | `_PREVIEW_ZONES` (6 rues ; 1 486 pièces visibles, **601 solides**) | 3 445 |
| Workspace | `_INBOX_CLEMENT`, vide | 1 |
| ServerStorage | `MapBackups` | 451 591 |
| ServerStorage | `L976_DEV_HubZ1`, contient `_PROTO_VFX011_ASTRA` ; **nouveau, son nom ne commence pas par `_`** | 1 485 |
| ServerStorage | `_INBOX_CLEMENT_range_2026-12-15` | 117 |
| ServerStorage | `Previews` | 64 |
| ServerStorage/Assets | 7 dossiers `MapBackup_*` | 44 922 |
| ServerStorage/Assets | `_Sauvegarde_Lighting_2026-11-14` | 7 |
| ServerStorage/_ZonesAVenir | `Zone_8` à `Zone_12` (**pas `Zone_7`**) | 2 202 |
| ReplicatedStorage | `GuiAnimatorPlugin` (3 scripts) | 34 |
| ReplicatedStorage | `SAS61AudioDev` | 1 |
| ReplicatedStorage/Assets/Items | `_Catalogue_v2` | 565 |
| SoundService | `_ECOUTE_SON010_v2` | 21 |
| TestService | `LuauLSP_Settings` (1 script) | 1 |

**En plus, conseillé** : `StarterGui/UI_RobuxShop_v2_F2R`, la boutique v38 de Clément (2 118 objets). Éteinte et jamais lue par le code, elle serait copiée chez chaque joueur. Elle reviendra avec la caisse à 5 objets, qui demande de toute façon une publication.

`ServerStorage/RBX_ANIMSAVES` (65 438) et `AnimRigs` (925) : aucun code ne les lit. Les journaux des publications d'avant ne disent pas qu'on les retirait ; les laisser, ils ne vont pas chez les joueurs.

### Contrôles faits

| Contrôle | Résultat |
|---|---|
| Scripts contre `59d6a98a` | **Identiques** : même nombre, même taille, même somme de contrôle. 683 du dépôt, plus `Shared/StoreSmash/SurfacesZ4`, généré et hors dépôt : **à garder** (casse de la zone 4) |
| Scripts hors du code | 4, tous dans la liste à retirer |
| Attributs de test | Aucun, ni sur Workspace, ni sur ServerScriptService |
| Écrans contre interrupteurs | 20 contrôles, **0 incohérence** (`--env prod`) ; relevé repris à la main après une coupure de sortie, à refaire sur la copie |
| `Odd_1` à `Odd_6` | 6 dans `UI_RobuxShop_v2`, 6 dans `BB_ExclusiveShowcase` : la caisse actuelle se vend. La v38 en a 5 : ne pas la renommer |
| Magasins et arches | 12 magasins et 6 arches, tous dans Workspace |
| ContractChecker | **Pas lancé.** Le dernier de Clément (v2895) dit 23 / 231 / 18, « aucune ligne rouge neuve ». La règle est zéro ligne rouge : ces 23 sont à expliquer au Play de la copie |

### Posé par Clément pour des fonctions éteintes en PROD

| Objet | Sans la fonction | Gêne ? |
|---|---|---|
| `UI_Wanted`, `UI_Revenge`, `UI_StealWin`, `UI_TutoReward`, `UI_Obtained` | Écrans éteints, jamais allumés | Non |
| Boutique v38 | Éteinte, jamais lue | Poids seulement |
| `UI_Loading/Root/Shards` (vitre, 148 images) | Invisible, sortie de l'écran avant tout chargement | Non |
| `_PREVIEW_ZONES` | **Visible à travers le mur bleu (70 % transparent), solide, chargé chez les joueurs** | **Oui, à retirer** |
| `_ZonesAVenir` | Dans ServerStorage : ni visible, ni solide | Non |
| Objets, caisses et icônes des zones 7 à 12 dans ReplicatedStorage | Jamais montrés | Non ; un tricheur peut les voir, c'est un spoiler |
| Barre de zone v8, cartes Unlocked v5, carte « caisse rare », effets d'armes, tapis | Leurs fonctions **partent** en PROD | Sans objet |

`FX_Coveted_*`, `StolenLabel`, les mutations Disco et Lava, la boule disco et le météore ne sont pas dans la place.

### Garder `Zone_7` : ce que ça coûte

- **Poids** : 482 objets, 393 pièces, 111 maillages différents ; environ 1 % de la map. Mémoire du serveur pas mesurée, sans doute négligeable à côté des 65 438 objets d'animations déjà gardés.
- **Joueurs et tricheurs** : rien de ServerStorage n'est envoyé. La rue reste secrète ; les objets, icônes, noms et prix de la zone 7 sont déjà lisibles dans ReplicatedStorage.
- **Le chemin doit rester exact** : `ServerStorage/_ZonesAVenir/Zone_7`. Si le nettoyage l'enlève et qu'on allume la clé, les objets et les chances de la zone 7 existent mais la rue reste fermée.
- **La clé suffit-elle ?** Oui, d'après le code : `Zone7` est lu au chargement par la table vivante, qui attend les Configs jusqu'à 5 s. La rue se pose avant les autres services. La clé ne vaut que pour un **serveur neuf**.
- **Limite** : un serveur qui n'obtient pas les Configs en 5 s démarre à 6 zones. Les objets de la zone 7 y sont cachés, pas perdus, mais les exposés sont à reposer. Mettre `Zone7 = true` dans le fichier à la publication suivante.

---

## 4. Le mur « prochaine zone » et le samedi 26/12

**En PROD aujourd'hui, comme après la publication** : compte à rebours jusqu'au 26/12 à 16 h (Paris). À 16 h, « NEW ZONE / SOON » pendant une minute au plus, puis « 7d » jusqu'au 02/01. **Rien ne s'ouvre tout seul.**

**Pour repousser**, sans republier ni redémarrer : Creator Hub > PROD > Configs, clé `NextZone_UnixTime`, type number.
- `-1` : le mur dit « NEW ZONE / SOON ».
- `1798902000` : samedi 02/01/2027 à 16 h.

**Pour ouvrir vraiment la zone 7 ce jour-là**, il faut :
1. la publication de ce dossier, avec `Zone_7` gardée : la PROD actuelle n'a pas le code qui ouvre la rue ;
2. l'essai de la zone 7 au DEV publié (6 min, fiche de `agents-rapport/zone7dev-2312.md`), car elle touche à l'argent ;
3. deux petits choix de Cantin : cartes Speed (conseil : le gamepass seul) et noms Japan et Sakura (conseil : les garder) ;
4. le vigile : `Guard_Z7` manque, celui de la zone 6 le remplace ;
5. une répétition au DEV : `Feature_Zone7Dev` = `false`, serveur neuf, le mur de la zone 6 revient ; retirer la clé, serveur neuf, la rue s'ouvre.

**Le 26/12, dans l'ordre**
1. 15 h 50 : Creator Hub > PROD > Configs > **Create config** : `Feature_Zone7`, boolean, `true`. Ne pas publier encore.
2. 15 h 57 : **Publish now** (pas « Publish over 15 min »). Roblox annonce 15 s à 1 min.
3. 16 h : **Configurations > Server management** > la place > **Restart Servers**, en **décochant** « Restart only servers with outdated versions » : la version n'a pas changé, cochée elle ne redémarrerait rien.
4. Entrer dans un serveur neuf : plus de mur en zone 6, bandeau « Japan », mur au fond de la zone 7. Ce mur annoncera alors le 02/01.

Un joueur qui entre entre 15 h 57 et 16 h peut tomber sur un serveur neuf déjà ouvert : sans gravité.

**À savoir** : le panneau demande 120 T de Speed, un joueur moyen y arrive vers 23 h de jeu au simulateur. Le jour même, presque tous la verront sans pouvoir la braquer. Une fois ouverte, ne plus l'éteindre : objets et tapis de la zone seraient cachés jusqu'au retour.

---

## 5. Marche à suivre

### A. Avant

| | Qui | Quoi |
|---|---|---|
| 1 | Cantin | Creator Hub > **PROD** > Engagement > Notifications > **Create a Notification String** : `GiftUnlocked` (« Your {item} is unlocked! Come and put it in your shop. ») et `DailyReady` (« Your daily gift is ready: {gift}! »). « … » > **Copy Asset ID**, m'envoyer les deux. Sinon, les laisser pour une autre publication |
| 2 | Cantin | Creator Hub > **PROD** > Configs : m'envoyer la liste des clés. Une vieille clé `Feature_X` gagne sur le fichier. `Feature_UnboxCamera = false` y est attendue |
| 3 | — | **Pas de publication du DEV pour les essais (Cantin, 23/12)** : ils se jouent dans Studio, place DEV, qui a déjà le bon code |
| 4 | Cantin | Studio, onglet Test : serveur local à 1 joueur pour un compte neuf, 2 joueurs pour les essais à deux ; achats Robux gratuits. La clé `Feature_DevPublishedPurchases`, posée puis supprimée le 23/12, n'est pas utile. Les huit clés de la partie 2 sont facultatives (allégé le 23/12 : seules `CarryWeightPhysics` et `FeaturedStore` changent un peu le rythme, à garder en tête en lisant son avis) |
| 5 | Cantin | Essais. **Minimum : T-902, T-904, T-913 (33 min).** Avec le groupe : T-911, T-903 et T-917 (16 min). Pour les trois derniers : T-912, T-914, T-910 (16 min) |
| 6 | Cantin | Retirer ces clés du DEV |
| 7 | Claude | Corriger ce qui coince ; passer à `true` les fonctions validées ; écrire les identifiants des notifications ; bancs ciblés ; push. **Cette révision devient la référence** |
| 8 | Cantin | Dire « oui, publie la PROD » pour cette version |

Ne pas utiliser **File > Open Configs > Publish As** du DEV vers la PROD : cela écrase toutes les clés de la PROD.

### B. La copie

| | Qui | Quoi |
|---|---|---|
| 9 | Cantin | Studio, place DEV en Edit : enregistrer une copie locale, `C:\Users\ironi\Documents\Publish-<date>.rbxl`, et l'ouvrir |
| 10 | Claude | Vérifier qu'il agit dans la copie et pas dans le DEV ; faire les retraits de la partie 3 ; garder `Zone_7` et `SurfacesZ4` |
| 11 | Claude | Refaire les contrôles de la partie 3 sur la copie, scripts comparés à la nouvelle révision |
| 12 | Cantin | Play d'une minute de la copie. Claude lit la sortie : zéro ligne rouge, ou chacune expliquée |
| 13 | Cantin | PROD > Places > la place > **Version History** : noter le numéro actuel (retour arrière) |

### C. La publication

| | Qui | Quoi |
|---|---|---|
| 14 | Cantin | Dans la copie : **File > Publish to Roblox As…** > le jeu PROD > la place `121215476173365` |
| 15 | Cantin | **Tout de suite après** : PROD > **Configurations > Server management** > la place > **Restart Servers**, « Restart only servers with outdated versions » **coché**, sans délai |
| 16 | Cantin | Produit `3735790374` : nom « Open Now (24 min) », texte « Open your box now (up to 24 min left) » |
| 17 | Claude | Vérifier l'heure de mise à jour publique ; écrire la ligne dans `docs/claude/publications.md`, avec celle du 20/12 qui manque |
| 18 | Claude | Prévenir Clément dans la liaison (L-1020) |

**Pour les joueurs présents** : ils sont déconnectés un court moment, puis renvoyés ensemble sur un serveur neuf. Un vol en cours à ce moment-là peut être perdu (pas vérifié) ; la boutique et l'argent sont dans la sauvegarde. Sans redémarrage, les vieux serveurs resteraient ouverts, et Open Now à 39 R$ n'y retirerait que 3 min sur 16. Choisir une heure calme.

### D. Contrôles des 30 premières minutes

| Quand | Quoi |
|---|---|
| 0 à 5 min | Cantin entre : profil intact (argent, objets, tapis), mur bleu au bout de la zone 6, rien derrière |
| 5 min | Un colis volé, ramené, exposé ; panneaux à 3K, 300K et 60M |
| 10 min | Boutique Robux : caisse à 6 objets, prix affichés, pas de carte SERVER |
| 10 min | Compte neuf jusqu'au Hoverboard, au téléphone |
| 15 min | Journal d'erreurs du Creator Hub : une erreur neuve et répétée |
| 30 min | Joueurs en ligne et achats comparés à la même heure la veille |

**Ensuite**
- Monetization > Free Trials : ×2 Cash et ×2 Speed seulement, puis T-908.
- Quelques jours après : mettre hors vente les 9 produits de serveur.

### E. Retour arrière

| Problème | Geste | Effet |
|---|---|---|
| Une des 73 fonctions | PROD > Configs : `Feature_<Nom>` = `false`, **Publish now** | Certaines tout de suite, les autres au prochain serveur : redémarrer en **décochant** « outdated » |
| Prix du début | `Feature_EarlyPrices` = `false`, redémarrer | Les anciens prix ; les achats faits restent |
| Tout | Version History > restaurer le numéro noté, puis **Restart Servers** | La PROD du 20/12 |
| Prix d'Open Now, camion, porte | Pas de clé | Seulement en restaurant la version |

La version des sauvegardes ne change pas (8 avant et après) ; les champs neufs sont facultatifs. Revenir en arrière ne demande donc aucune conversion. La Speed et l'argent déjà gagnés restent.

**Perte de données, objet en double ou Robux mal livré : restaurer toute la version d'abord, chercher ensuite.**

---

## 6. Ce qui manque encore

**Cantin**
- [ ] Décisions D1, D2, D3, et son oui pour le correctif du gamepass acheté pendant une panne (C43, actif avec `PassTrials`)
- [ ] Publier le DEV, puis les essais
- [x] Clés Configs de la PROD, lues le 23/12 à 16 h 47 dans le Creator Hub : une seule, `Feature_UnboxCamera` = false (13/12), sans effet (déjà éteinte dans le fichier). « Dernier accès » y est vide : à vérifier qu'une clé est bien lue par un serveur neuf avant de compter sur les clés pour la zone 7 et le retour arrière
- [ ] Deux identifiants de notifications, et vérifier que le secret `OpenCloudNotifications` existe
- [ ] Le mur : repousser, ou essayer la zone 7 avant le 26/12
- [ ] L'oui explicite, puis publier et redémarrer

**Clément** (rien ne bloque cette publication)
- [ ] `SpeedButton` dans `UI_HelpInvite` : sans lui, l'offre ×2 Speed ouvre toute la boutique
- [ ] `Guard_Z7`, si la zone 7 ouvre le 26/12
- [ ] Animations d'armes et de vigiles, pose du HUD : après la publication du DEV
- [ ] Ne rien poser entre la copie et la publication, ou le dire : ce ne serait pas dans la copie

**Claude**
- [ ] Le commit des fonctions validées et des identifiants, avec ses bancs
- [ ] La copie nettoyée et ses contrôles
- [ ] Les 23 problèmes du ContractChecker : lancé en Edit, il en donnait déjà 26 le 14/12 (journal de Studio), et les Play des publications suivantes n'avaient aucune ligne rouge ; à confirmer au Play de la copie
- [ ] La ligne du 20/12 et celle-ci dans `publications.md`

**Déjà vérifié avant ce dossier** : les 89 produits et gamepasses de la PROD ont le prix du code et sont en vente, Open Now 3 et 4 compris.

**Pas vérifié** : les clés Configs et les notifications de la PROD (illisibles d'ici), le rendu en jeu, la mémoire du serveur, les noms exacts des menus sur l'écran de Cantin (repris de la doc Roblox du 18/12 et de nos anciennes publications).
