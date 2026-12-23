# Réserve : ce qui est codé mais pas en jeu, et ce qui reste à faire

**Règle de Cantin (11/12)** : le DEV est le jeu définitif, exactement ce qui part en PROD. Ce que Cantin dit de ne pas sortir maintenant est **éteint dans le DEV comme en PROD**, sans être effacé, et noté ici. Quand il demande « quoi faire pour la prochaine mise à jour », le chef code lui ressort cette liste.

**Rallumer une fonction**
1. Dans `src/shared/Config/Features.luau` : `X = true`, et `XDev = true` s'il existe. Si la PROD contient déjà le code : clé Configs `Feature_X` au Creator Hub, sans republier, prise au prochain serveur. La caisse à 5 objets : par le fichier seulement.
2. Faire ce que dit la colonne « Ce qui manque », puis relancer ses bancs.
3. Argent, achats, sauvegardes, première minute : test humain avant la PROD.
4. Publier, avec l'oui de Cantin.

**Tenir à jour** : une ligne par sujet. Cantin retire quelque chose : une ligne en C. C'est fait et allumé : la ligne passe en H1, puis en H2 une fois publiée. Elle ne sort de H2 qu'avec plus rien dans « Ce qui manque ».

**États**, lus dans `Features.luau` le 23/12 : *allumé* = DEV et PROD (dès la publication) ; *DEV seul* ; *éteint* = partout ; *rien* = pas de code. L'ancienne version, plus longue : `git show a1ec9d4d:docs/claude/RESERVE-prochaines-MAJ.md`.

## A. Codé, attend un visuel de Clément

| Quoi | Interrupteur et état | Décision | Ce qui manque | L- / tests |
|---|---|---|---|---|
| **Caisse exclusive à 5 objets** : Disco Ball 60 %, Golden Gramophone 25 % (Légendaire ×25), Crystal Skull 10 %, Neon Jukebox 4 %, Golden Planet 1 % ; plus de Golden Rocket | `ExclusiveCrateFive` : éteint | Cantin 22/12 : « On passe à 5 objets comme Clément le propose » ; Gramophones déjà possédés : « Oui, eux aussi » | Écran v33 et `BB_ExclusiveShowcase` à 5 cases, `Odd_6` **supprimée**, pas cachée (sinon plus de vente). **Le jour même** : contrôler à la main icône, rareté et ordre des 5 cases ; fermer les anciens serveurs ; ne plus éteindre ensuite. **Retour arrière** : `Feature_RobuxCrate = false`, à garder court | L-985 · T-907 · `agents-rapport/caisse5-2212.md` |
| **Mini-jeu du verrou** : grand compteur, textes de fuite, HUD allégé pendant le mini-jeu seulement ; aucune UI retirée en dehors | `LockChase` : DEV seul (23/12), textes et compteur du code en attendant · `OwnerWindowExit` : allumé | Cantin 21/12 : masquer les UI inutiles pendant le mini-jeu, sauf une offre Robux du type « voler instantanément » ou « ramener à la base » (à préciser) | Essai à deux : l'un casse la porte de l'autre et entre, le propriétaire verrouille ; `UI_LockTrap` (Clément) ; animation du home run (section D) ; **Cantin** : quelle offre Robux garder visible | L-983 · banc `lockchase` |
| **« WANTED »** : les joueurs présents dans notre base, croix rouge façon « contrat signé » quand ils en sortent | `WantedList` : DEV seul (23/12) | Cantin 21/12 ; 22/12 : « tu peux lancer » | Essai à deux, puis l'accord pour la PROD. `UI_Wanted` est posé, mais ses cartes couvrent le milieu de `UI_TheftAlert` (à descendre, Clément), et le code ne remplit pas encore l'icône et le revenu de l'objet pris (`Holding.ItemIcon`, `ItemRate`) | L-994 |
| **Aura des séries de vols** à 3, 5 et 10 vols sans être frappé ni attrapé | `StealStreakAura` : DEV seul (23/12), étincelles du code en attendant · `StealStreak` : allumé | Cantin 18/12 : « mettre un peu une aura pour les séries de vols qu'une personne fait sans se faire choper, sans se faire taper une seule fois » | Essai seul : 3 vols de magasin sans être touché ; `FX_StealStreak_1` à `_3` ; Cantin confirme les seuils 3, 5, 10 | L-983 · bancs `streakdef`, `streakdefmut` |
| **Mutations Disco et Meteor** sur les objets ouverts pendant ces événements | `EventMutations` : éteint | Cantin 21/12 | `FX_Mutation_Disco`, `FX_Mutation_Meteor`, `MutationStyles/Disco` et `Meteor` : absents au 23/12, Clément les prépare et écrira en L-1023 quand allumer (sans eux : un objet d'aspect normal, étiqueté « DISCO ») ; Cantin confirme les V0 : Disco 5 %, ×3 ; Meteor 4 %, ×4 | L-983, L-1023 · banc `coteobjet` |
| **Équipements**, en argent du jeu : vitesse ×1,5, ressorts, gifle, piège, taser, menottes, lasso, invisibilité. Pas de grappin | `Gear` : éteint | Cantin 21/12 : cette liste est la base ; 22/12 : « pas assez cher, il faudrait que ça aille jusqu'à des Qa au bout » (refait : 50K à 50Qa, à juger en jeu) ; 22/12 au soir : ni gifle ni taser en zone safe, même pour défendre sa boutique ; pas de soda avec un objet volé, à un joueur ou à un magasin ; piège, menottes et lasso **permis** sur un joueur que le vigile poursuit (codé) | Modèles, icônes et écran ; relecture profonde (achat, profil) ; achat et sauvegarde joués par Cantin | L-983 · banc `equipements` |
| **Cadeau Robux** : offrir une offre à un joueur du serveur (14 consommables, VIP, Auto Collect, Long Lock, +4 Displays) | `RobuxGift`, `RobuxGiftPasses`, `RobuxGiftTiers` : éteint | Cantin 18/12 : « on le met en réserve finalement, on le met pas en prod » | Écran de choix du joueur (le repli gris est « dégueulasse ») ; règle des paliers (recommandé : le suivant de qui reçoit) ; remettre en vente les 18 produits PROD ; compter ces Robux dans TOP ROBUX WEEK (`MonetizationService.WeeklyRobux` dans GiftService, une fois par PurchaseId) ; achat réel par Cantin | L-972 · bancs `cadeau`, `cadeaumut` |
| **Invisible 2 min** (boost Robux, 79 R$) : invisible aux joueurs et aux vigiles, visible dès qu'on tient un objet ; aucun bouton à l'écran. Rien à voir avec l'invisibilité des équipements | `InvisibleBoost` : éteint | Cantin 14/12 : « pour cette tâche-là, on va pas la sortir maintenant en prod. Tu la mets en réserve aux prochaines mises à jour » | Icône `UI_Icon_Invisible` ; créer les produits DEV et PROD au nom du groupe, hors vente (Id à 0 aujourd'hui) ; essai à deux (vu ou pas vu, vigiles, objet pris) | L-832 |
| **Sifflotement du vigile**, le son | `GuardWhistleSound` : éteint | — | Rien à entendre au 23/12 : ni `Guard_Hum_1` à `_3`, ni les animations de L-987 dans la place ; l'oui de Clément après l'écoute des trois phrases | — |
| **Pièges des magasins, zones 7 à 12** : caméra, rayon, dalle | `StoreHazards` : éteint | Cantin 18/12 | Dossiers `Hazards` de Clément (absents des 12 magasins au 23/12). Zone 7 : `NoisePlate_01` dans `STORE_Z7_ShogunsArmory`, `SlowPlate_01` dans `STORE_Z7_NineTailsShrine`, un Model avec `Pad` ; accord sur la répartition et les V0 | banc `pieges-magasins` |
| **Vitre sur les présentoirs**, 5 niveaux dans Upgrades | `DisplayGlass` : éteint | Cantin 21/12 | Branchée, relue ; valeurs et prix à valider ; `WIN_Plot_DisplayGlass` et icône de Clément ; essai. **Pour l'allumer, au DEV puis en PROD** : 1. publier le lot éteint ; 2. attendre la fermeture de tous les anciens serveurs ; 3. allumer par la clé Configs `Feature_DisplayGlass` (au DEV aussi). Un ancien serveur efface le niveau acheté | banc `vitrepresentoir` |
| **Plus gros objets**, du serveur et de tous les serveurs | `TopItems` : éteint | Cantin 21/12 | `UI_TopItems` et son bouton ; modèle d'effacement `User_{UserId}` au Creator Hub ; valeurs à valider | banc `topitems2212` |
| **Onglet des mises à jour** | `UpdateLogTab` : éteint | Cantin 21/12 | `UI_UpdateLog` et son bouton ; textes à relire par Cantin | banc `topitems2212` |
| **Racheter une copie d'un objet volé** (GET IT BACK), et l'écran du voleur qui réussit | `Revenge`, `StealWin` : **DEV seul** (23/12, écrans branchés, achat « COMING SOON ») | Cantin 22/12 : une seule copie par jour entre les deux mêmes joueurs, aucune copie d'un objet vendu en Robux, éteint en PROD jusqu'à son test | créer les 3 produits à 19, 49 et 99 R$ en PROD et DEV, avec l'accord de Cantin, puis leurs Ids et `REVENGE_READY` ; essai à deux comptes (`agents-rapport/revenge-serveur-2212.md`) ; **choix** : une copie achetée puis volée peut-elle être rachetée (oui aujourd'hui) ; au plus 3 achats par vol subi (V0) ; limite connue : deux complices sur deux serveurs peuvent avoir 2 copies le même jour, chacune payée ; vente hors du jeu à laisser coupée dans le Creator Hub | L-1002 · banc `revenge2212` |

## B. Codé, attend un essai ou un choix de Cantin

| Quoi | Interrupteur et état | Décision | Ce qui manque | L- / tests |
|---|---|---|---|---|
| **Zone 7** et ses 12 objets | `Zone7` : **DEV seul** (Clément et Cantin, 23/12 ; L-1019) | Cantin 15/12 : contenu de Clément d'abord ; 22/12 : vitrines cassables seul dès la zone 7 ; pas de bonus ×3 de Speed, seulement la prime fixe par rareté, et des tapis neufs jusqu'à la zone 12 | Deux petits choix (4 et 5), ci-dessous, puis la suite de la liste | L-785, L-867, L-978, L-993 · T-757 · banc `zone7prep` |
| **Zones 8 à 12** : Pet Shop, Viking, Ancient Egypt, Knights, Atlantis ; objets, colis, panneaux, tapis, primes, Index | `Zone8` : **DEV seul** (Cantin, 23/12 ; L-1026) · `Zone9` à `Zone12` : éteint | Cantin 22/12 : seulement la prime fixe par nouvelle rareté ; les heures de jeu ne changent pas ; vitrines cassables seul | Par zone, de Clément : map (`ServerStorage/_ZonesAVenir`), 12 modèles, colis, tapis, trail, icône ; modèles et icônes des cinq armes (L-993 ; code et sons prêts le 23/12, animations publiées, commande de pose dans `agents-rapport/armes-8-12-2312.md`) ; retirer `MapEnd_Z8` quand la zone 9 s'ouvre (L-1015). **Zone 8** : manquent `PLOT_Treadmill_PetShop`, `FX_Trail_Paws` et son icône, `Guard_Z8` (replis en place) ; un essai de 4 min. L'entonnoir de mesures s'arrête à la zone 6 (sans effet en jeu). **Choix** : le Trident (Divin) ne sort que du colis Divin (conseil : garder) | L-978, L-993, L-1009, L-1011 · banc `zones8a12` · `agents-rapport/zones8a12-2212.md`, `agents-rapport/zone8dev-2312.md` |
| **Tuto à 8 consignes** : 8 textes au lieu d'une vingtaine, main tout de suite sur la case, texte du saut en secours après 2 s | `TutorialShort` : éteint | Cantin 22/12 : « Oui, fusionne » | À allumer dans la mise à jour **d'après** celle du cadeau tôt, sinon on ne sait pas lequel a changé les chiffres (mesures « V4Short »). Textes validés, `SubLabel` posé (DEV v2836). Compte neuf au téléphone avant la PROD : touche-t-on sa case à PLACE IT ON THE FLOOR, descend-on du tapis ? | L-995, L-997 · `agents-rapport/tutocourt-2212.md` |
| **Poids porté** : vitesse et saut réduits selon le poids, objet volé à un joueur compris | `CarryWeightPhysics` : DEV seul | Cantin 21/12 : un objet de 50 000 kg ne doit pas aller aussi vite ni sauter aussi haut qu'un de 5 kg ; 22/12 : valeurs gardées, à juger en jeu | Jouer au DEV, puis l'accord pour la PROD | banc `portes` |
| **Batte jugée sur ce que voit le frappeur** | `BatServerRewind` : DEV seul (23/12) | Cantin 21/12 (coups imprécis) ; 22/12 : plus tard | Essai à deux au DEV. Favorise le frappeur, mais la victime le voit parfois loin | banc `batrewind` |
| **RESET et RESTORE d'un profil en PROD** | `ProdProfileReset` : DEV seul | Cantin 21/12 : « qu'en prod, on puisse reset le profil » ; 22/12 : décision sur les packs gardée pour plus tard | T-905 et T-906, puis l'accord explicite de Cantin ; **choix** : garder l'argent et la vitesse achetés en Robux ? (aujourd'hui perdus, la fenêtre le dit) ; déclarer `ProfileBackup_{UserId}` au Creator Hub | T-905, T-906 · banc `prodreset` |
| **Bouton E dynamique** | `PromptDynamic` : DEV seul | Cantin 22/12 | T-903, puis l'accord pour la PROD | L-996 · T-903 |
| **×2 hors ligne** : CLAIM attend la fin d'un achat resté ouvert plus de 60 s | `OfflineDoubleFix` : DEV seul | Vague du 22/12 (achat) | T-910 | T-910 |
| **Arrivée** : à la première visite, l'avatar casse l'écran de chargement ; ensuite, demi-tour de caméra | `LoadingBreak` : DEV seul | Cantin 22/12 : « Oui, au DEV » | T-911, puis l'accord pour la PROD ; rendu et sons de Clément | L-1004 · T-911 |
| **Écran du cadeau du tuto** (OK, ou 8 s) et **carte d'achat d'un pack d'argent** avec son montant | `TutoRewardScreen`, `PurchasedCard` : DEV seul | Cantin 22/12 | Première minute et achat : un essai chacun, puis l'accord pour la PROD | L-1003, L-999 |
| **Fin de semaine, receleur, cadeaux** : les dernières valeurs de la semaine comptent, un seul classement, aucune récompense perdue ni donnée deux fois ; « tout vendre » vérifie ce qui a été montré ; un cadeau en erreur ne bloque plus les autres | `MoneyFixes2212` : DEV seul | Chasse aux bugs du 22/12 | T-914, puis l'accord pour la PROD. **Ne jamais publier un dimanche soir avec cette ligne allumée** : tous les serveurs doivent être remplacés avant lundi 0 h UTC | T-914 · bancs `correctifsargent`, `correctifsargentmut` · `agents-rapport/correctifs-argent-2212.md` |
| **Objet convoité** : un objet volé 3, 5 puis 10 fois gagne une aura et « STOLEN xN » | `CovetedItems` : DEV seul | Clément 22/12 ; Cantin : « Oui, tout » | Texte `StolenLabel` et `FX_Coveted_1` à `_3` (Clément) ; essai à deux, puis l'accord pour la PROD | L-1007 · banc `convoite` |
| **Dix premières minutes** : une consigne à la fois après le tuto, alerte avant la nuit, magasin vide jamais visé, Starter Pack après le Hoverboard exposé | `TutoAfterGuide`, `TutoFixes2212`, `StarterPackAfterGift` : DEV seul | Cantin 22/12 (Starter Pack) ; le reste, vague du 22/12 | Essai sur un compte neuf (8 min), puis l'accord pour la PROD ; **choix** : garder un seul des deux messages « reviens demain » | banc `dixminutes` · `agents-rapport/dix-minutes-2212.md` |
| **Anti-triche plus juste** : les déplacements faits par le jeu n'excusent plus que leur propre distance ; un réseau qui coupe n'est plus pris pour un téléport | `AntiCheat2212` : DEV seul | Audit de sécurité du 22/12 (S1, S2, S5) | T-912, puis l'accord pour la PROD ; ce jour-là, a36 (M4b, M4c) à mettre à jour, tolérance voulue | T-912 · banc `antitriche2212` · `agents-rapport/antitriche-2212.md` |
| **Le jardin balance au vent** : arbres, buissons et fleurs du hub, sur PC seulement | `WindSway` : DEV seul | Clément, L-322 | Regarder au DEV si le jeu reste fluide au milieu du jardin et si le mouvement plaît | L-322 · banc `petitsmonde` |
| **Force de la Luck sur la meilleure caisse** : +9 à +12 points de rareté avec ×3 Luck (elle agit depuis le 18/12 au soir ; avant, seulement sur le poids) ; la caisse exclusive ne plafonne plus | `LuckP3` : allumé | Cantin 18/12 : « on va revoir ça avec l'autre IA, avec ton document » | Rien d'obligatoire : document prêt (`docs/claude/chances/2026-12-23_chances-pour-l-autre-ia.md`) ; conseil : garder. L'ancien document du 18/12 décrit la règle d'avant, ne pas l'envoyer | banc `luckp3` |
| **Liseré au bord de l'écran** tant que le vigile nous voit | `SeenEdgeSignal` : DEV seul (23/12) | Cantin 07/12 : « pour le signal au bord de mon écran, prépare une version activable pour l'essai […] je veux essayer d'abord avec le vigile et sa lampe seuls, puis activer le signal » | Essai seul : entrer dans la lampe d'un vigile. Gênant : `/feature SeenEdgeSignalDev off`, tout de suite. Forme grise du code, à habiller par Clément s'il est gardé | — |
| **Roi de la colline** : une zone et un drapeau, on éjecte les autres à la batte ; le plus longtemps seul dedans gagne un objet | `HillEvent` : DEV seul (23/12), zone provisoire du code | Cantin 21/12 | Essai à deux (panneau Admin, « KING OF THE HILL », 3 min), puis l'accord pour la PROD ; zone de Clément (tag `HillZone`, pièce `Bounds`) et écran `UI_Hill` | banc `colline` · `agents-rapport/colline-2212.md` |
| **Magasin vedette** : à l'aube, un magasin PNJ a un ou deux colis garantis d'une rareté au-dessus | `FeaturedStore` : DEV seul (23/12) | Cantin 23/12 : « tu allumes tout en dev » | Essai seul, à une aube (8 min au plus) ; **choix** : zone 3, +72 % de revenu au plus. Argent : test joué avant la PROD | banc `vedette` |
| **Compte à rebours de fête** : décompte, feux d'artifice, pluie d'objets, titre gardé | `CelebrationCountdown` : DEV seul (23/12) | Cantin 23/12 : « tu allumes tout en dev » | Essai seul (panneau Admin, « NEW YEAR COUNTDOWN », 1 min) ; avant le 31 : oui sur le nom et le titre, `true` en PROD, heures dans la clé `Countdown_UnixTimes` ; ne plus éteindre ensuite | banc `decompte` |
| **Quêtes élargies** : 16 quêtes, bonus quand les 3 sont réclamées | `QuestsPlus` : DEV seul (23/12), **invisible** | Cantin 23/12 : « tu allumes tout en dev » | `UI_Quests` et `UI_HUD.QuestsButton`, absents de la place (L-268, L-923) : sans eux, aucune quête ne se voit ni ne se réclame ; argent et sauvegarde : test joué avant la PROD | banc `quetesplus` |
| **Prime sur le voleur en série**, à 5 vols d'affilée | `ThiefBounty` : DEV seul (23/12) | Cantin 23/12 : « tu allumes tout en dev » | Essai à deux ; argent : test joué avant la PROD | banc `prime` |
| **Offres Robux selon l'endroit** : porte cassée d'un coup (19 R$), vitrine d'un coup, vol sans rester appuyé. Lock 30 min abandonné (Cantin, 23/12 : le bouclier d'1 h coûte pareil) | `ContextOffers`, `ContextDoorSmash`, `ContextWindowSmash`, `ContextQuickGrab` : DEV seul (23/12), **invisibles** · `ContextShopLock30` : éteint | Cantin et Clément 14/12 | Produits à créer hors vente au nom du groupe ; prix de la vitrine et du vol, nombre de vols par achat (Cantin) ; carte `UI_ContextOffer` (Clément) et son contrôleur ; achats du DEV publié (`DevPublishedPurchases`) ; achat réel joué avant la PROD | L-817, L-905 · banc `offresuncoup` |

**Zone 7, les choix de Cantin avant d'allumer** (chiffres : `docs/claude/notes/2026-12-22_zone7-cinq-choix.md`)
1. **Réglé (Cantin, 22/12)** : pas de ×3 de Speed ; prime fixe seulement. Code retiré le 23/12.
2. **Réglé (Cantin, 22/12 au soir)** : le pack de Speed à 399 R$ peut faire passer le panneau, accepté.
3. **Réglé (Cantin, 22/12 au soir)** : finir l'Index de la zone 7 donne 6 Qa d'argent à la place de la traînée Void (le joueur l'a déjà achetée). Codé le 23/12 ; zones 8 à 12 : de l'argent aussi (900 Qa, 15 Qi, 150 Qi, 1,5 Sx, 20 Sx, V0).
4. **Cartes Speed de la boutique** : conseil, le gamepass seul (codé ainsi).
5. **Noms** Japan et Sakura : conseil, les garder.

**Zone 7, le reste**
- **Code** : fini le 22/12 ; à juger en jeu, la poursuite au panneau de la zone 7.
- **Clément** : map et modèles, tapis et objets, `PLOT_Treadmill_Japan`, `FX_Trail_Sakura`, `ICON_Trail_Sakura`, 3 couleurs d’Index (`UI_Icon_Zone7` est posée).
- **Le jour même** : fermer les anciens serveurs, ne pas éteindre ensuite (packs payés en attente).
- Rapport : `agents-rapport/zone7-2212.md` ; fiche d'origine de T-757 : `docs/claude/notes/2026-12-15_tests-retires-2.md`.

## C. Retiré exprès, rallumable

| Quoi | Interrupteur et état | Décision | Ce qui manque | L- / tests |
|---|---|---|---|---|
| **Pièges de la boutique** : colle, banane, portique ; un voleur, une fois par vol | `Traps`, `TrapsThiefOnly` : DEV seulement, à allumer ensemble | Cantin 22/12 : « on peut commencer à faire les défenses » | Son essai ; prix 1,8M / 56M / 31B gardés en attendant (Cantin 22/12 : « on verra pour plus tard ») | banc `defenses` |
| **Autres défenses** : caméras, radar, marquage, agent, garde, filet, trappe ; barre de PV de la vitre | `NewTraps`, `Cameras`, `CameraRadar`, `ShopDefenseMark`, `Bodyguards`, `DoorGuard`, `GlassHealthBar` : éteint | **Abandonnées pour l'instant** (Cantin, 22/12 au soir) | Rien ; à rouvrir seulement si Cantin le demande. La barre de PV : plus tard | T-570, T-571 |
| **Gardes de la boutique** : agent qui poursuit le voleur, garde à la porte | `Bodyguards`, `DoorGuard` : éteint | Retirés pour la V1, Cantin 27/11 | Avec la défense | L-163 |
| **Renaissance** : bouton, écran, avertissement, bonus permanent | `Rebirth`, `RebirthBT`, `RebirthKeepAll`, `RebirthCashWarning` : éteint | Cantin 10/12 | Décider ce qu'elle remet à zéro (seul l'argent ? L-545) | T-605, T-635 |
| **Potions** : au sol, onglet, tuiles PotionLuck et PotionTime, événement admin POTION RAIN | `Potions` : éteint · `WheelNoPotions` : allumé | Cantin 10/12 ; 17/12 : « je pense pas qu'on va remettre des potions » | Rien | L-738 · T-701 |
| **Cabine d'essayage** et sa tuile | `FittingRoom` : éteint | Cantin 10/12 | Rien de technique | T-686 |
| **Étiquette « BEST »** de l'écran Upgrades | `UpgradesBestTag` : éteint | Clément 22/12 : « y a pas de best » ; accord de Cantin | Retiré pour de bon : `BestTag` n'est plus au contrat | L-1001 |
| **« View all tiers »** : tous les paliers de Speed dans la boutique Robux | `TrainingTierPicker` : éteint | Cantin 11/12 : « pas beau » | UI de Clément | L-653 · T-618 |
| **Cartes à paliers v8.6** | `RobuxTierCardsV86` : éteint | Reste coupé comme le demande Clément (17/12) | Une demande de Clément | L-890 |
| **Vigiles de nuit** et leurs rondes | `NightGuards`, `NightRoutes` : éteint · `NightTeleportHome` : allumé | Cantin 11/12 : « en attendant de refaire les vigiles de nuit » ; à la place, chacun rentre à sa boutique | Les refaire ; points de ronde de Clément ; éteindre alors le retour à la boutique | L-679 · T-650 |
| **Offres de serveur Robux** : Server Luck, Cash et Speed ×2, ×4, ×8. Un achat déjà payé est toujours livré | `ServerOffersHidden` : allumé (= offres cachées) | Clément 22/12 : « on retire la luck du serveur pour le moment », accepté par Cantin | Décision de Cantin ; produits à remettre en vente s'ils ont été retirés | L-984 · banc `offres984` |
| **Boutique du bot** et ses étapes du tuto | `BotShop` : éteint | Cantin 10/12 : « juste tu le gardes de ton côté, mais refais le tuto comme s'il n'existait plus » | Décision de Cantin ; à vérifier avec le tuto actuel | — |
| **« Pick Lock »** : crocheter l'antivol d'un objet | `Lockpick` : éteint | Clément 03/12, Cantin 05/12 ; jamais sorti | Décision de Cantin | L-604 |
| **Objet lâché à une capture, sans limite de temps** | `GuardDropForever` : éteint | Clément 14/12 : « Laisser objet infiniment au sol quand attraper par guard » ; coupé par Cantin le 18/12 : 90 s au sol | Rien | — |
| **Bouton de vitesse qui bat** sur son tapis | `TreadmillSpeedOffer` : éteint | Cantin 15/12, coupé le 16/12 | Décision de Cantin | L-467 |
| **Silhouettes de la zone d'avant** à l'ouverture | `UnboxSilhouettesPrevZone` : éteint | Clément 02/12, Cantin 05/12 | Rien. **Remplacé**, vérifié dans le code le 22/12 : dans les magasins, par le défilement d'objets (`UnboxItemRoll`) et les films (`UnboxCinemaV22`, `UnboxV29`), tous allumés. Rallumé, il ne changerait plus que l'ancienne scène : tuto, camion, fourgon, Fortune Vault. Code gardé | L-600 |
| **Caméra dégagée** quand un rayon bouche l'ouverture | `UnboxAisleCamera` : éteint | Cantin 10/12 : « il y a une étagère juste derrière nous », puis « reviens comme avant […] mais tu caches l'étagère » | Rien. **Remplacé**, vérifié dans le code le 22/12, par le masquage des étagères (`UnboxHideShelves`), et `CinemaV22AisleFix` pour le film : allumés. Code gardé | — |
| **Marques en plus de la flèche** du tuto v4 | `TutorialV4Marks` : éteint | Clément 13/12 : « une seule flèche », « un seul rectangle » | Rien | L-893 |
| **Fourgon dans la bannière d'événement** | `ArmoredVanBanner` : éteint | Clément 02/12 | Rien | L-598 |

## D. Idées et demandes, rien de codé

| Quoi | Interrupteur et état | Décision | Ce qui manque | L- / tests |
|---|---|---|---|---|
| **VOL ET VIGILES** | | | | |
| **La nuit devient un moment de jeu** : voleur fantôme, marché noir, mutation MIDNIGHT, alarme en panne | rien | Idée de Clément, gardée par Cantin le 23/12 : « il n'y a plus de barrière et il n'y a plus de téléportation. Maintenant, la nuit, c'est une nouvelle mécanique de jeu ». Rue ouverte en cours de code (`NightStreetOpen`, DEV) | Règles et storyboard de Clément ; ordre conseillé : fantôme d'abord, alarme en dernier | L-1024 |
| **Home run, Smash** : le dernier voleur, ou un PNJ du dehors, frappé à la batte s'envole et finit en étoile (Team Rocket), son « Faaaah », puis le joueur est dans son magasin | rien, **aucun code avant l'animation** | Cantin 18/12 (PNJ) : « une modification purement esthétique, pour un côté drôle » ; 21/12, dernier mot : « tu vas rien coder du tout. Il y aura juste l'animation qui va se lancer, et après la personne va se retrouver dans son magasin. On voit une fois que Clément aura fait l'animation » | Animation de Clément, puis en reparler ; pour les PNJ : lesquels, et leur réapparition | L-982 |
| **Vols plus difficiles** dans les prochaines zones | en partie : pièges des magasins, section A | Cantin 18/12 : « dans les prochaines zones, on va rajouter des mécaniques encore plus difficiles pour pouvoir voler dans le magasin : caméras, éventuellement lasers, petits mini-jeux dans le magasin (attendre le bon moment, des choses qui se déclenchent), des pièges… juste des idées générales pour plus tard » | Conception, visuels, code. Pièges et caméras existent côté joueur (section C) | — |
| **Difficulté des vigiles selon la zone** | rien | Cantin 14/12 : « réduire la difficulté des vigiles en fonction des zones […] zone 1, 2 […] je vais mieux te dire par la suite […] on reprendra ça quand j'aurai les crédits » | Les détails de Cantin | — |
| **Ralentir un autre joueur** | rien | Cantin 18/12 : « on peut acheter un truc pour ralentir un joueur, genre sa vitesse ralentie, avec un prochain item ou gadget » | Forme, durée, parade, prix, règles PvP et zone safe ; voir le taser et le lasso des équipements | — |
| **Modèle du crochetage** à revoir | rien | Cantin 21/12 | Clément | — |
| **BOUTIQUE DU JOUEUR** | | | | |
| **Personnaliser le socle « best item »** dehors | rien (`ShopLikes` : allumé) | Cantin 14/12, pour une prochaine mise à jour | Tout ; les likes à côté sont faits | L-906 |
| **OFFRES ROBUX** | | | | |
| **Bouclier de base** 1 h, 24 h, 72 h, en heures réelles, et 10 min offertes après le premier vol subi | `BaseShield` : DEV seul · `BaseShieldShop` : éteint | Cantin 21 et 22/12 ; prix de Clément du 23/12, acceptés : 19, 59 et 119 R$. En vente, Lock 10 min sort seul de la boutique | Essai à deux ; dôme et cartes (Clément) ; **les trois** produits à créer ensemble à ces prix avec l'accord de Cantin, puis leurs Ids ; l'interrupteur se prend au prochain serveur ; **une fois tous les anciens serveurs fermés**, mettre hors vente chez Roblox Lock 10 min et son cadeau ; pour couper un jour la vente du bouclier, les remettre en vente **avant** ; avant la vente en PROD, l'ancien RESET efface encore les achats en attente (`ProdProfileReset` éteint) | L-981 · bancs `bouclierbase`, `bouclierachat` · `agents-rapport/bouclier-2212.md` |
| **Rare Box de la roue** : montée de zone comme le fourgon, en plus lent | rien | V0 du 07/12 : la laisser comme elle est | Décision de Cantin | — |
| **MAP ET ÉVÉNEMENTS** | | | | |
| **Jouer avec le décor**, par exemple un ballon à prendre en main | rien | Cantin 18/12 | Choix des objets (Clément), règles, code | — |
| **Taille des colis** qui grandit avec la rareté | rien | Cantin 21/12 : un Commun plus petit qu'un Légendaire | Clément | — |
| **ÉCRANS** | | | | |
| **Alerte de la victime** (`UI_TheftAlert`) à refaire : entrée du voleur, puis prise d'un objet | rien | Cantin 21/12 : « lorsqu'on se fait braquer, qu'on rentre dans la vitrine et qu'une personne prend un objet, il faut changer l'UI parce que l'UI est dégueulasse » | Écran (Clément), puis `TheftAlertController` ; à lier à « WANTED » | — |
| **Inventaire et barre du bas** plus simples | rien | Cantin 21/12 : pas assez intuitif | UI (Clément), code | — |
| **Annonces admin et boosts de serveur** spectaculaires, qui restent visibles et donnent envie | rien | Cantin 21/12 : un x10, un x50 lock… | Clément | — |
| **Mode lent** dans le HUD : marcher à la vitesse de la zone sûre, un second appui rend la vitesse | rien | Clément 13/12 : « à faire après cette mise à jour » | Bouton et icône (Clément) ; code, et la règle dans le couloir pendant une fuite | L-899 |
| **Icônes des 9 badges** | rien | — | Clément, puis pose au Creator Hub | L-763 |
| **OUTILS** | | | | |
| **Publication en un geste** : la PROD lit le profil et se nettoie seule au démarrage | rien | Proposé le 11/12 | À revoir : le profil V1 candidate est supprimé depuis le 14/12 | — |

## E. Chantiers

| Quoi | Interrupteur et état | Décision | Ce qui manque | L- / tests |
|---|---|---|---|---|
| **Performances et réseau**, tous appareils | `HudIdleLite`, `VanBarsLite`, `PlotDoorLite`, `NpcFarPace`, `RegisterAttributeOff`, `AnimTrackCache`, `CarryVisualOutside`, `ItemRainClientFall`, `MobilePerfLite`, `ClientScanQuery`, `ClientRepeatLite` : allumé · `PerfDiag` : DEV seul | Cantin 18/12 : « optimiser la version mobile » ; « voir pourquoi le jeu bug au niveau réseau, même nous sur ordinateur et sur téléphone, il y a des gens qui le voient » ; « il faut qu'on optimise les graphismes pour chaque device » ; « faire un truc un peu plus approfondi : régler le réseau et régler la performance téléphone et tablette » | **Mesurer d'abord**, sur un vrai téléphone et un serveur plein : images par seconde, mémoire, chauffe, trafic des remotes. **Puis** : réplication des PNJ et vigiles, `HudController.update`, serveur à 6 joueurs, objet porté sans soudure, réglages par appareil (particules, ombres, streaming, tablette), confort petit écran (44 px). Prévoir le budget de tokens | L-976 · `agents-rapport/perf-1812.md`, `perf-phase2.md` |
| **Répartition des assets** : sortir de ReplicatedStorage ce qui pèse au chargement | rien | Cantin 21/12 | Étude faite (`agents-rapport/reseau-2112.md`) ; déplacements par Clément, et répondre à sa question sur `Assets/Workers` | L-983 |
| **Consoles**, à finir en dernier. **À rappeler à Cantin dès que l'adaptation est finie** | `GamepadSupport` : allumé | Cantin 17/12 : « mets en réserve, pour se souvenir qu'il faut adapter le jeu pour console » ; 21/12 : « on fera ça à la fin, mais il faut bien penser à le noter ; d'abord on fait tout ce qui est adaptation console » | Étapes ci-dessous | L-980, L-934 · T-733 (historique) |

**Consoles, dans cet ordre**
- [x] Manette (18/12). [x] Chat caché et consigne du sac à la manette (21/12).
- [ ] Marges télé 96 / 54 px, et infobulles de la caisse du hub sans souris (Clément, L-980).
- [ ] Publié au DEV, puis essai de Cantin à la manette sur PC : 8 min, 5 gestes de `agents-rapport/console.md`, y compris l'écran console de Studio en « Fit to window ».
- [ ] PROD publiée avec ces adaptations. [ ] Classification d'âge vérifiée par Cantin au Creator Hub.
- [ ] Description : « Supports desktop, mobile, tablet and console » (Claude, sur accord). [ ] Cantin coche « Console » (`consoleEnabled = false` en PROD le 21/12).
- [ ] Surveiller les chiffres console les premiers jours, décocher si ça se passe mal.
- Impossible à vérifier sans console : fluidité réelle, lisibilité à 3 m.

## F. À demander à Clément (rappels pour Cantin)

Règle de Cantin (18/12) : « en réserve pour Clément » = une demande que **Cantin** fera lui-même à Clément. Le chef code la lui **rappelle** (quand il demande la Réserve, ou les demandes à Clément) ; il n'en fait **jamais** une ligne de liaison. Retirer la ligne quand Cantin dit l'avoir demandée.

| Quoi | Interrupteur et état | Décision | Ce qui manque | L- / tests |
|---|---|---|---|---|
| **Effet d'accomplissement au tapis** : quand la Speed atteint celle de la zone suivante (barre du tapis pleine), confettis ou effet d'UI | rien | Cantin 18/12 : rien d'exceptionnel ; aujourd'hui on passe de la zone 2 à la zone 3 sans aucun effet | Que Cantin le demande à Clément | — |

Déjà demandé : l'écran pour offrir à un autre joueur (18/12, L-972 ; section A, cadeau Robux).

## G. Outils et anciennes versions gardées

| Quoi | Interrupteur et état | Décision | Ce qui manque | L- / tests |
|---|---|---|---|---|
| **Prochain colis forcé** : commande admin `ForceNextUnbox`, pour les vidéos et les essais | `AdminForceUnbox` : DEV seul | Outil | Rien | — |
| **Outils et sons du DEV** : prochaine bulle du tapis (`/bubble`), replis du code dits dans la sortie, sons d'ouverture de Clément | `BubbleTrigger`, `FallbackSignal`, `UnboxAudio61` : DEV seul, jamais en PROD | Cantin 17/12 (bulles), 16/12 (replis) ; Clément (sons) | Rien | — |
| **Tuto sauté dans Studio** | `TutorialSkipInStudio` : éteint | Un Play de Studio a le tuto comme en PROD | Rien | — |
| **Anciennes ouvertures** ; ne servent pas de repli | `RevealOnCrate`, `UnboxChestV5`, `UnboxCinemaV2` : éteint | Réserve du 17/12 : remplacées par la v22b | Rien | banc `ref1712v22` |
| **Mise en scène d'ouverture** d'avant | `UnboxCamera` : éteint | Coupée en PROD le 13/12 par la clé Configs `Feature_UnboxCamera = false`, puis dans le fichier | Rien | L-768 |
| **Joueurs qui se bousculent** | `PlayerCollision` : éteint (voulu) | Cantin 23/11 : les joueurs se traversent, contre le « fling » (se faire projeter par un autre) | Rien | a400 |
| **×3 Luck mis en attente** : carte « Soon », pas de vente | `Luck3OnHold` : éteint (= en vente) | Cantin 07/12 : en attente de sa décision ; 13/12 : « oui » au déblocage | Rien ; à rallumer pour suspendre la vente | — |
| **Achats Robux dans le DEV publié** | `DevPublishedPurchases` : éteint | Cantin 11/12 : « dans le dev publié, on s'en fout, tu peux couper ». Sans effet en PROD ni dans Studio | Rien ; à rallumer le temps d'un achat réel au DEV | — |
| **Liste blanche stricte des commandes admin** en PROD (audit du 13/12, X3) | `AdminAllowedExact` : éteint | Éteint à sa création par la règle C2. **Raison de le laisser éteint depuis : introuvable** (`git log`, liaison) | Décision de Cantin. Rien ne changerait aujourd'hui : les 4 commandes visées sont déjà dans la liste | banc `adminjournal` |
| **Bouton « Odds » caché** sur les offres de Luck | `LuckOddsHidden` : éteint (= bouton montré) | Cantin 11/12 : caché ; 13/12 : remis, la règle Roblox veut les chances montrées avant l'achat | Rien ; ne pas rallumer | banc `chancesvraies` |
| **Enseigne des boutiques retirée** | `PlotSignRemoved` : éteint (= enseigne présente) | Clément 13/12 : retirée ; Cantin et Clément 18/12 : remise, pour reconnaître sa boutique de loin | Rien | L-858, L-969 |

## H. Fait

Tout se juge en jouant. « — » dans « Ce qui manque » : la ligne peut sortir une fois publiée.

### H1. Part avec la prochaine publication

| Quoi | Interrupteur et état | Décision | Ce qui manque | L- / tests |
|---|---|---|---|---|
| **Vigiles endormis** (Sleeping Guards) et vie des vigiles | `GuardLife` : allumé | Cantin 18/12 : « note en réserve : une réelle animation des gardes qui dorment quand on achète Guard Sleep » | Pose des animations par Clément, une fois le DEV publié | L-987 |
| **Objets portés** translucides, et gros objets ÷ 1,5 (1 à 10 kg inchangés) | `CarryFadeForAll` : allumé | Cantin 18/12 : « soit réduire la taille des items, soit faire qu'ils soient transparents, mais trouver une solution, parce que là ce n'est pas possible » ; « il faut mettre une petite invisibilité lorsqu'on tient un item volé, lorsqu'on a un item volé sur nous ; éventuellement, pensez à réduire la taille des objets » ; 22/12, réglage gardé : « pourquoi tu veux retirer Others' Trails des réglages ? » | — | `Config/Weight.HUGE_SIZE_CUT` |
| **Dézoom** qui suit la taille de l'objet | `CarryZoom` : allumé | Cantin 14/12 : « note pour une prochaine mise à jour : il faut qu'on puisse dézoomer encore plus, et plus l'item est gros, avec le poids, plus […] elle suive la grosseur de l'item ; il est tellement petit qu'on voit pas ce que c'est ; il faut que ça suive le poids proportionnellement » ; il parlait de **toute l'UI de l'objet** (nom, poids, revenu, rareté) | Vérifier que l'étiquette grandit aussi | — |
| **Vitrine PNJ** qui restait cassée, réparée en 10 s avec ses ouvriers, boutiques des joueurs comprises | `WindowGlassUnstick`, `NpcWindowRegen`, `WindowRepairWorkers` : allumé | Cantin 21/12 ; 22/12 : à chaque réparation, les ouvriers sont là | — | banc `ouvriers2212` |
| **Capture dans un magasin** : vitrine réparée tout de suite, plus de sorties en boucle | `NpcCatchRepair`, `NpcCatchWorkers` : allumé | Cantin 21/12 : « le vigile nous a attrapé, il faut attendre » | — | — |
| **Casse et crochetage plus directs** malgré le réseau | `LockpickSnap`, `WindowHitSmooth` : allumé | Cantin 21/12 : « énormément de bugs sur le crochetage » | — | — |
| **Débutant protégé** jusqu'à sa première porte de joueur cassée ou 15 min de jeu, **le premier des deux** | `BeginnerRobShield` : allumé | Cantin 21/12 : « ce joueur est débutant, vous ne pouvez pas le braquer » sur sa vitre ; critère tranché le 22/12 | — | T-902 |
| **Coups en zone safe**, sauf sur le tapis : un coup sur place, sans étourdir ni pousser | `SafeZoneBat`, `SafeHitInPlace` : allumé | Cantin 18/12 : « dans la safe zone, tout le monde peut se taper, peu importe la situation, à part si on est sur le treadmill » | Animations à poser par Clément, une fois le DEV publié | L-986, L-988 |
| **Verrou vu différemment** : c'était l'interdiction de revoler, montrée à part maintenant | `RobBanDistinct` : allumé | Cantin 18/12 : « quand quelqu'un a lock son magasin, parfois c'est lock pour un joueur, mais pas pour tous les joueurs. Il y a des joueurs qui peuvent quand même taper, alors que pour un autre joueur c'est lock. Il n'est pas censé avoir ces différences. » | — | — |
| **Éclat de la vitre de l'étage** quand le voleur saute | `UpperGlassBurst` : allumé | Cantin 18/12 : « il faut qu'il y ait l'éclat de la vitre aussi à l'étage : il y a le mini-jeu du vol et la personne saute de la vitre, il faut qu'il y ait l'éclat de la vitre aussi » | — | — |
| **Meilleur défenseur de la semaine** | `WeeklyDefenseBoard` : allumé | Cantin 18/12 : « peut-être ajouter un système de meilleur défenseur, une personne qui a le plus défendu sa base contre des voleurs » | Panneau de Clément (rien ne s'affiche avant) ; Cantin confirme la règle : 1 point par voleur toutes les 5 min, un ami complice peut donner 12 points par heure | L-983 |
| **« 1 IN N » du présentoir** égal à celui de l'ouverture, objets nouveaux seulement | `ItemKeepsOdds` : allumé | Cantin 18/12 : « les items sur le présentoir mettent une chance sur N, et ce N ne correspond pas à la chance sur N qu'on a eue quand on a eu l'item dans un colis » | — | — |
| **Vol entre joueurs** : appui de 1 s | `StealHoldLonger` : éteint (voulu) | Cantin 21/12 | — | — |
| **Valeurs du 21/12** : porte de boutique 30 à 40 PV ; marque rouge 10 s ; camion 4 colis (2 de la zone, 1 meilleur, 1 de la suivante) ; fourgon 2 + 2 | valeurs, sans interrupteur | Cantin 21/12 : camions « toujours trop forts » | Marque rouge : si un joueur reste rouge des minutes hors d'une boutique, chercher une autre cause | — |
| **Antivol par rareté**, 10 s à 24 min (objet du tuto : 5 s), et Open Now 19 / 39 / 59 / 99 R$ | valeurs, sans interrupteur | Cantin 21/12 | **Chez Roblox, à la publication** : « Open Now (15 min) » devient « Open Now (24 min) », texte « Open your box now (up to 24 min left) » (PROD 3735790374 et OpenNow4 du DEV) | — |

### H2. Déjà en PROD depuis la publication du 20/12

`Publish-2012`, publication confirmée par Cantin. États lus dans `47120c77`, le dernier commit de code avant ce fichier (les scripts du fichier n'ont pas été comparés).

| Quoi | Interrupteur et état | Décision | Ce qui manque | L- / tests |
|---|---|---|---|---|
| **Verrou au sol** : la dalle et la porte donnent le même verrou | `ShopLockFloorButton` : allumé | Cantin 18/12 : « que le bouton lock ne soit plus ce bouton… où on marche dessus pour activer le lock ; ou alors on le laisse comme ça, à voir » ; tranché le soir même : les deux restent | Contact réel à voir en jouant | L-906, L-973 |
| **Colis propres à chaque zone** | `BoxPerZone` : allumé | Cantin 11/12 | — | L-758 |
| **Lots de la roue** sans potions | `WheelNoPotions` : allumé | Cantin 17/12 : « 30 MIN CASH » | — | L-753 |
| **Boutique Robux v26** | `RobuxShopV26Fixes1612`, `RobuxShopRaysOwner` : allumé | Cantin 17/12, d'abord : « réserve temporaire, la correction de la v26 reste prévue pour une prochaine mise à jour » ; puis, le soir : « la boutique V26 est correcte maintenant » | — | L-950, L-960 |
| **Offres qui s'ouvrent seules** | `StarterPackAuto`, `AutoOfferQueue`, `FreeGiftAutoOpen` : allumé | Cantin 18/12 : « commencer à mettre en place les offres qui s'ouvrent toutes seules » ; 22/12 : le Starter Pack seulement après que le Hoverboard du tuto a été exposé (code en cours) | `UI_StarterPack` de Clément (sans lui, la boutique Robux s'ouvre) | L-467 |
| **Caisse exclusive** actuelle, à 6 objets | `RobuxCrate`, `CrateEachReveal`, `CrateHoverPlaced` : allumé | Cantin 18/12 : « tu réactives dans le dev et je teste l'achat réel » ; 22/12 : en vente dès le début, sans attendre une zone | **Avant chaque publication** : exactement `Odd_1` à `Odd_6` dans les deux écrans | L-985 |
| **Monétisation** : VIP +15 % et ×2 30 min, verrous, ×2 hors ligne, bulle ×7, +1 LEVEL et pub du tapis | `VipAndX2Boosts`, `ServerLuckLowPrices`, `LockOffersL901`, `LongLockFactor`, `OfflineX2`, `BubbleSevenPaid`, `TreadmillLevelRobux`, `TreadmillAd` : allumé | Cantin 17/12, d'abord : « je valide le report des nouvelles fonctionnalités de monétisation à une prochaine mise à jour dédiée » ; puis, le soir : « la mise à jour monétisation, on va la faire maintenant » | Carte de la pub à voir avec un vrai joueur | L-901, L-950, L-911 |
