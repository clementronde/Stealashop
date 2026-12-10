# Publication PROD : page du jeu, questionnaire de maturité, liste pas à pas (DEV-063, 2026-11-14 ; section 3 refaite le 2026-12-09)

**Tâche** : DEV-063, « Page du jeu, questionnaire de maturité, publication PROD ». **Fini quand** : jeu public à la
sortie avec icône et miniatures. **Dépend de** : MOD-043. Propriétaire : Ironix (Cantin) ; Clément fait l'icône
et les miniatures (Partie 1, section 2, tableau « Page du jeu »).

Règles Roblox relues le 2026-11-14 sur la doc officielle (liens en fin de note). Rien n'est encore fait sur le
Creator Hub : cette note prépare, Cantin exécute. Les textes du jeu et de la page sont en anglais.

Repères (liaison, section 3.4, L-001) : groupe **RoundStone Studio** (ID 207192094, propriétaire Clément).
DEV = « Steal a Shop [DEV] » (GameId 10774974820, place 131580149465482). PROD = « Steal a Shop »
(GameId 10774998269, place 121215476173365), privée, publiée uniquement par Ironix après un playtest.

---

## 1. Page du jeu

**Refaite le 2026-11-24 d'après le jeu d'aujourd'hui** (section 0 « Le jeu aujourd'hui » du doc partagé et
`Config/Features`, main 52944638). Le texte du 14/11 parlait encore du banc et de la Force, retirés depuis.

### Titre : 3 propositions

| # | Titre | Pour | Contre |
| --- | --- | --- | --- |
| 1 | **Steal a Shop** (recommandé, gardé) | Suit la convention du genre (« Steal a … »), se cherche bien, nom déjà donné à la place PROD | Recherche web du 24/11 : aucun jeu Roblox trouvé sous ce nom exact (seulement des noms proches : Steal a Thing, Steal a Buddy…). **Pas vérifié dans la recherche de Roblox elle-même** : Cantin tape le nom dans la recherche de Roblox avant la sortie |
| 2 | Steal a Shop: Heist Street | Dit le braquage et le couloir, se distingue d'un éventuel homonyme | Plus long, coupé sur les petites cartes de la page d'accueil |
| 3 | Steal a Shop [Heist] | Court, le mot « Heist » aide la recherche | Roblox demande peu de décorations ; jamais de mots répétés ni d'émojis en série (risque de rétrogradation) |

Garder le même titre dans la durée : Roblox prévient qu'un nom qui change souvent se retrouve moins bien. Pour les
samedis, annoncer la mise à jour dans la description et les miniatures plutôt que dans le titre.

### Description (anglais, à coller)

Règles de Roblox (relues le 24/11) : la première phrase résume le jeu ; des mots-clés utiles, sans répétition ni mot
sans rapport (sinon rétrogradation) ; le jeu doit respecter les Community Standards. Règles à nous : rien de trompeur,
aucune promesse de Robux gratuits, aucun prix, pas d'émojis en série.

**Texte de base**, vrai quelle que soit la liste des fonctions allumées à la sortie :

```text
Smash a window, grab rare loot and outrun the guard in this heist tycoon where you build the richest shop on the street!

HOW TO PLAY
- Run on the treadmill to gain Speed.
- Buy weapons and auras to hit harder.
- Smash the window of an NPC store before the witnesses call the police.
- Open a box right there in the store and watch its rarity climb, from Common up to Secret.
- Grab the item and outrun the guard back to your base.
- Display your loot to earn cash every second, then upgrade your base.
- Break into another player's shop to steal their best item, or defend yours with your bat.

6 zones along the street, each one harder and richer than the last.
When night falls, a wall closes the street, night guards patrol and the shelves refill.
```

**Lignes facultatives**, à coller sous « HOW TO PLAY » (une par ligne, dans cet ordre). Cantin enlève celles dont
l'interrupteur sera éteint en PROD à la sortie (décision C2 : seul ce qui a passé un test humain est allumé). Le texte
de base ne dépend d'aucune d'elles.

| Ligne (anglais) | Garder si… |
| --- | --- |
| `- Rebirth to earn more cash forever.` | `Features.Rebirth` allumé |
| `- Complete the index to unlock rewards.` | `Features.Index` allumé |
| `- Protect your shop with traps, guards and cameras.` | `Features.Traps` et au moins un de `Bodyguards`, `DoorGuard`, `CameraRadar` allumés (sinon : `- Protect your shop with traps.` avec `Traps` seul) |
| `- Sneak around in disguise from the fitting room.` | `Features.FittingRoom` allumé |
| `- Spin the wheel for a free prize every day.` | `Features.Wheel` allumé |
| `- Finish daily quests for extra rewards.` | `Features.Quests` allumé **et** l'écran `UI_Quests` livré par Clément |

Lignes d'événements, à coller sous la phrase « 6 zones… » :

| Ligne (anglais) | Garder si… |
| --- | --- |
| `Team up to smash the delivery truck and grab the boxes it drops.` | `Features.TruckEvent` allumé |
| `Every 30 minutes, an armored van crosses the street: hit it together for a box.` | `Features.ArmoredVan` allumé |
| `Sometimes the giant Fortune Tower appears in the last zone: break it as a team for huge, rare items.` | `Features.FortuneTower` allumé **et** le modèle `ENV_Event_FortuneVault` dans la place (sans lui, rien en jeu publié) |
| `Climb the weekly leaderboards.` | `Features.WeeklyLeaderboards` allumé et les panneaux en place |
| `Play on computer, phone, tablet or console with a controller.` | `Features.Gamepad` allumé |

Ligne de fin, facultative :

| Ligne (anglais) | Garder si… |
| --- | --- |
| `New update every Saturday! Like and favorite the game to get notified.` | Le rythme d'une mise à jour par samedi est tenu (pas d'interrupteur) |

Pas de ligne pour la boutique Robux, les gamepasses ni la caisse : la description ne pousse pas les achats.

Variante courte (une ligne, pour le résumé des campagnes ou un partage) :
`Smash, grab, run! Heist NPC stores, display your loot and steal from other players.`

À éviter dans la description : les promesses non vérifiables (« #1 game », « 50% off », « free Robux »), les noms
d'autres jeux, les mots-clés répétés, une fonction éteinte en PROD.

### Genre et mots-clés

- **Genre proposé** : **Simulation**, sous-genre **Tycoon** (liste des genres de Roblox relue le 24/11 ; la boucle
  « exposer, encaisser, améliorer » est celle d'un tycoon, comme les autres « Steal a … »). Autre choix possible dans la
  même liste : Simulation > Incremental Simulator. Il n'y a pas de sous-genre « Heist ». Le choix se fait sur le Creator
  Hub, dont la liste fait foi.
- **Mots-clés déjà placés dans la description**, une fois chacun : heist, tycoon, store, loot, guard, steal, shop.
- **Joueurs par serveur** : **6**, une boutique chacun (section 0 du doc partagé ; tag `PlayerPlot` × 6 ; page PROD
  réglée à 6 le 23/11).
- **Appareils** : ordinateur, téléphone, tablette, console (la manette est gérée, `Features.Gamepad = true` ; la console
  affiche la page sans vidéo).
- **Langue de la page** : anglais (textes du jeu en anglais). Traductions : à remplir par Cantin.
- **Promotional text** (champ facultatif, encore en bêta chez Roblox) : à remplir par Cantin, ou laisser vide.

### Textes courts pour les miniatures (anglais)

Peu de texte, qui décrit le jeu, en haut ou au milieu : le bas de la miniature est caché par le nombre de joueurs.
Pas de prix ni de promesse. Chaque scène existe dans le jeu de base (aucune ne dépend d'une fonction facultative).

| Miniature | Scène à montrer (vraie scène du jeu) | Texte |
| --- | --- | --- |
| 1 (principale) | Le joueur fracasse une vitrine, éclats en l'air, rayon et colis derrière | **SMASH & GRAB!** |
| 2 | Le joueur court avec un objet Légendaire, le vigile juste derrière | **OUTRUN THE GUARD** |
| 3 | Sa boutique pleine d'objets exposés, $/s au-dessus | **BUILD THE RICHEST SHOP** |
| 4 | Un joueur vole l'objet d'un autre, la victime arrive avec sa batte | **STEAL FROM PLAYERS** |
| 5 | Le couloir de nuit, mur fermé, vigiles de nuit | **NIGHT HEISTS** |
| 6 | Colis ouvert sur place, la rareté qui monte jusqu'à un objet Secret | **FIND SECRET ITEMS** |
| Samedi | Nouveauté de la semaine | **NEW UPDATE!** (seulement le jour de la mise à jour) |

---

## 2. Questionnaire de maturité (« Content Ratings Questionnaire »)

**Revu le 2026-11-24 d'après le code (main 52944638)**, avec le questionnaire de Roblox relu le même jour (page
« Content maturity and compliance », lien en fin de note). Ces réponses remplacent celles du 14/11. Les libellés des
questions sont ceux de Roblox, résumés en français.

**Qui et où** : Clément le remplit avant la sortie (demande de Cantin du 24/11), sur le jeu **PROD** « Steal a Shop »
(GameId 10774998269) : Creator Hub > le jeu > **Publish settings > Content ratings**. Le jeu DEV n'est pas concerné
tant qu'il reste privé.

Le questionnaire a quatre parties : type d'application, questions IARC, questions propres à Roblox, aperçu de la note.
Sans note, Roblox restreint le jeu. Une réponse inexacte peut valoir une modération, et Roblox ou l'IARC peuvent
remplacer ou retirer la note.

**Règle : répondre ce qui est vrai dans le jeu PROD publié. Ne jamais arranger une réponse pour baisser la note.**
Une note un cran plus haute coûte moins cher qu'une note fausse.

### Ce qui a changé depuis le 14/11

- Le banc et la Force sont retirés ; on frappe avec des armes (outils de `Config/Tools`) et des auras.
- Nouveau en jeu : la roue du hub (`Features.Wheel = true`), la Fortune Tower allumée (`Features.FortuneTower = true`),
  le fourgon blindé (`ArmoredVan`), les pièges (`Traps` ; banane et trappe en DEV seulement, `NewTraps = false`),
  l'agent de sécurité et le garde de porte (`Bodyguards`, `DoorGuard`), la cabine d'essayage où l'on démasque un
  déguisé à la batte (`FittingRoom`), la foule de témoins qui filme et crie (`WitnessCrowd`), le camion et le fourgon qui
  explosent sans faire de dégâts, l'intrus projeté à travers une vitre (`ShopGlassThrow = false`, DEV seulement).
- Monétisation : la boutique Robux est codée mais coupée en PROD (`RobuxShop = false`). La caisse exclusive est codée,
  allumée en DEV seulement. La chance du serveur est codée et coupée. Les tours de roue payants sont prévus sans produit.
  Tous les Id d'offres valent 0 (`Config/Monetization`, `Config/ProductIds`).
- Côté Roblox : la question des achats cite maintenant les **boosts de chance** (« chance-based boosts ») parmi les
  objets aléatoires payants. Le questionnaire se trouve dans « Publish settings > Content ratings ».

### Réponses proposées (V0)

| Partie | Question | Réponse proposée | Pourquoi (fichier, interrupteur) |
| --- | --- | --- | --- |
| Type | Type d'application | **Game** | Jeu à objectifs, ni réseau social ni appli de discussion |
| Début | Le jeu contient-il du contenu restreint (18 ans et plus) ? | **Non, puis remplir le questionnaire complet** | Rien de réservé aux adultes. S'arrêter au « Non » donne « Content May Vary » (16 ans et plus contrôlés) ; pour tous les âges (Roblox Kids et Select), il faut le questionnaire complet et une note Minimal, Mild ou Moderate |
| Violence | Y a-t-il de la violence ? | **Oui** | Coups de batte entre joueurs (`Config/Bat`, `BatService` : étourdi 2 s, poussé) ; vigiles, vigiles de nuit et police qui attrapent et arrêtent (animations `Catch`, `Arrest`, `Arrested`, `Knockdown` de `Contract/Animations`) ; pièges qui immobilisent (`Config/Traps`) ; agent de sécurité qui poursuit le voleur (`Bodyguards`) ; vitrines, portes, camion et fourgon cassés à coups d'outils (`Config/Tools`, `TruckEvent`, `ArmoredVan`) |
| Violence | Contre qui ? | **Humains et non-humains** | La batte et les pièges touchent des avatars ; vitrines, portes et véhicules sont des objets |
| Violence | Où (monde fantastique ou réaliste) ? | **Fantastique** | Ville cartoon en briques, 6 zones à thème ; aucune arme du monde réel (`Config/Tools` : poings, clé, pied-de-biche, marteau, masse, hache d'incendie, disqueuse ; aucune arme à feu) |
| Violence | Style | **Animé** | Style Roblox à studs, aucun rendu réaliste |
| Violence | Réactions des personnages | **Irréalistes** | Personne ne perd de PV : aucun service ne baisse la vie d'un Humanoid. Le joueur tombe, se relève, 3 s d'immunité (`Bat.HitImmunity`) ; pris par un vigile, il est étourdi et le vigile reprend l'objet |
| Violence | Fréquence et caméra | **« Often and far away » + « Rarely and close up »** | Consigne de Roblox pour la caméra par défaut à la 3e personne (relue le 24/11) |
| Violence | Comment le joueur le sait | **Violence directe** | Le coup de batte se voit |
| Sang et gore | Sang, mutilation ? | **Non** | Aucun sang ; seulement des éclats de verre (`Config/Shatter`) et des débris de véhicule (`Config/TruckEvent`) |
| Peur | Éléments effrayants ou horribles ? | **Non** (V0) | Poursuite, nuit avec vigiles de nuit, battements de cœur à moins de 10 studs du vigile (`Balance`, `HeartbeatDistance`), cris de la foule (`Config/Witness`, `Crowd_Scream`) : de la tension de poursuite, sans monstre, sans horreur, sans jumpscare. Si Clément trouve la nuit effrayante : « Scary », « Not often » |
| Sexualité, rencontres | Contenu sexuel, suggestif, rencontres ? | **Non** | |
| Jeux d'argent | Thème de jeu d'argent ? | **Non** | La roue donne un tour gratuit par jour, sans mise ni Robux ni argent du jeu, avec des lots du jeu (`Config/Wheel`, `Features.Wheel = true` ; tours payants : `ExtraSpin.ProductId = 0`). La Fortune Tower est une grande vitrine à casser à plusieurs (`Config/FortuneTower`) : « Fortune » est un nom, il n'y a ni mise ni casino. Les colis se prennent en braquant, ils ne s'achètent jamais. Aucune machine à sous, roulette, carte, dé ni pari |
| Langage | Grossièretés ? | **Non** | Textes du jeu en anglais neutre |
| Substances | Alcool, tabac, drogue ? | **Non** | Les potions (`Config/Potions` : Money, Strength, Invisibility) sont des fioles magiques. Clément vérifie qu'aucune icône ne ressemble à une bouteille d'alcool |
| Humour grossier | Fonctions du corps pour faire rire ? | **Non** | La peau de banane fait glisser, rien de plus (DEV seulement) |
| Achats | Le jeu vend-il des produits développeur, des passes ou des récompenses aléatoires ? | **Oui** | Gamepasses et produits codés (`Config/Monetization`), boutique Robux prévue ; création des offres sur le Creator Hub après les réponses de Clément à L-351 (voir les points incertains) |
| Achats | Objets aléatoires payants (caisses, clés, boosts de chance…) ? | **Non** | Aucune offre aléatoire ne se vend en PROD : les quatre trouvées sont coupées (tableau suivant). Rien d'aléatoire ne s'achète non plus avec l'argent du jeu (armes, auras, améliorations, arbre de compétences : prix fixes ; les colis ne se vendent jamais) |
| Divers | Les joueurs communiquent-ils (voix, texte, images, sons) ? | **Oui** | Chat de Roblox par défaut : le code ne le coupe pas (aucun réglage de `TextChatService` dans `src/`) |
| Divers | Bloquer des joueurs ? Signaler des joueurs ? | **Oui / Oui** | Fournis par Roblox |
| Divers | Modération du chat ? | **Oui** | Filtre de Roblox. Le jeu ne montre aucun texte écrit par un joueur aux autres, à part les noms (les codes saisis dans `CodeController` partent au serveur seul) |
| Divers | Échanges limités aux amis invités ? | **Non** | Pas de serveurs privés : aucun code n'en parle (ni `PrivateServerId` ni `PrivateServerOwnerId` dans `src/`), et leur ouverture attend la question 6 de L-351. Cantin vérifie qu'ils sont désactivés sur le Creator Hub |
| Divers | Position physique précise partagée ? | **Non** | Roblox ne la donne jamais au jeu |
| Divers | Symboles nazis, atteinte à l'identité coréenne, terrorisme ? | **Non / Non / Non** | |
| Divers | Descriptions réalistes de crimes, **techniques détaillées utilisables pour un délit** ? | **Non** | Le vol est cartoon : casser une vitrine, ouvrir un colis, courir, se déguiser à la cabine. Aucune vraie méthode de vol ou d'effraction n'est montrée ni expliquée |
| Roblox | Lieu social (hangout) ? Espaces privés ? | **Non / Non** | Jeu à objectifs ; les boutiques sont des parcelles de jeu que tout le monde peut braquer |
| Roblox | Création libre visible des autres (dessin, texte, pixel art) ? | **Non** | Les objets se rangent sur des présentoirs prévus ; aucun texte libre |
| Roblox | Thème sensible (politique, religion…) ? | **Non** | |
| Roblox | Contenu capturé dans d'autres jeux Roblox ? | **Non** | Aucun `TeleportService` ni capture dans `src/` |
| Roblox | Interaction avec une IA générative ? | **Non** | Le bot et les PNJ suivent des scripts (`BotService`, `WitnessService`) ; `NotificationService` appelle l'API de notifications de Roblox, pas une IA |
| Roblox | Partage de médias pris en jeu ? | **Non** | Aucun `CaptureService` ; les « photos » des témoins sont des animations de PNJ |
| Roblox | Fil de contenu continu, audio ou vidéo en lecture automatique ? | **Non** | Pas de fil de médias ; la musique d'ambiance du jeu n'en est pas un |

### Offres aléatoires payantes trouvées dans le code (24/11)

Toutes sont coupées en PROD. Les autres offres ne sont pas aléatoires : gamepasses, packs d'argent (montant fixe), pack
de départ (contenu fixe), Ouvrir maintenant (retire l'attente de l'antivol), zZz, Vengeance, Rideau, Bouclier.

| Offre | Ce qu'elle donne | Interrupteur | En PROD aujourd'hui |
| --- | --- | --- | --- |
| Caisse exclusive (`Monetization.Crate`, lots de 1, 3 et 10 à 99, 249 et 799 R$) | Un objet `Exclusive_*` tiré au hasard (30, 30, 25, 10, 4 et 1 %) | `Features.RobuxCrate = false` ; `Features.RobuxCrateDev = true` l'allume dans le jeu DEV seulement (`Crate.Live`) ; Id à 0 | Cachée, pas en vente |
| Chance du serveur ×2, ×4, ×8 (`ServerLuck2`, `4`, `8` : 149, 399 et 999 R$) | Boost de chance des colis pour tout le serveur pendant 15 min | Constante `SERVER_LUCK = false` en tête de `Config/Monetization` (**pas dans `Features`**), puis `Features.RobuxShop = false` ; Id à 0 | Cachée, pas en vente |
| Chance ×3 (`Luck3`, 79 R$) | Colis plus rares pendant 15 min | `Ready = false` (effet pas codé), `Features.RobuxShop = false` ; Id à 0 | Pas codée |
| Tours de roue en plus (`Config/Wheel.ExtraSpin`, 25 R$) | Un tour de roue de plus, lot tiré au hasard (chances affichées en %) | `ExtraSpin.ProductId = 0` ; pas branché à `MonetizationService` (`WheelService.AddSpins` est prêt) ; **pas sous `RobuxShop`** | Bouton « Soon », pas en vente |

### Note attendue

**Légère (Mild)**, avec le descripteur « violence légère » : violence cartoon, répétée, réactions irréalistes, sans sang.
Minimal et Mild ouvrent Roblox Kids (5 à 8 ans) et Roblox Select (9 à 15 ans), sous réserve de leur évaluation. Si
l'aperçu affiche **Modérée (Moderate)**, souvent à cause de « Humains » et « Violence directe », le jeu reste ouvert à
Roblox Select (9 à 15 ans) et aux 16 ans et plus.

**Ne jamais arranger une réponse pour baisser la note.** Si l'aperçu affiche Moderate, on l'accepte.

### À refaire quand…

Roblox demande de remettre à jour le questionnaire après toute mise à jour qui change une réponse.

1. **La boutique Robux s'allume** (`Features.RobuxShop = true` avec au moins un Id ≠ 0) : « Achats » reste « Oui » ;
   relire la question des objets aléatoires payants.
2. **Un objet aléatoire payant s'allume** : `Features.RobuxCrate = true`, `SERVER_LUCK = true`, `Luck3` prêt, ou
   `Wheel.ExtraSpin.ProductId ≠ 0`. La réponse devient « Oui ». Avant d'allumer, la règle de Roblox (Randomized
   Virtual Items Policy) demande : les chances en % avant l'achat, total 100 ; pour un boost de chance, son effet en
   chiffres et les chances affichées mises à jour pendant le boost ; l'offre cachée là où `PolicyService` dit
   `ArePaidRandomItemsRestricted`.
3. **Les tours de roue deviennent payants** : relire aussi « Jeux d'argent ».
4. **Les serveurs privés s'ouvrent** (L-351, question 6) : « Échanges limités aux amis invités » devient « Oui ».
5. **L'intrus projeté à travers une vitre s'allume en PROD** (`ShopGlassThrow = true`) : relire « Réactions » et
   « Fréquence » (V0 : rien ne change, il se relève).
6. **Contenu vraiment effrayant** (monstre, événement d'horreur, Halloween) : « Peur » change.
7. **Texte ou image d'un joueur montré aux autres** (nom de boutique, pancarte) : « Création libre » et « Partage de
   médias » changent.
8. **Arme à feu, sang ou alcool** ajoutés : les rubriques correspondantes changent.
9. À chaque mise à jour du samedi, relire ce tableau.

### Points à vérifier avant d'envoyer

1. **Vérification du compte** : pour tous les âges, il faut un compte vérifié, la double authentification, et soit
   2 mois de Roblox Plus ou Premium, soit les frais remboursables de 1 000 Robux, puis l'évaluation Kids et Select.
   La doc ne dit toujours pas si c'est le compte qui publie (Cantin) ou le propriétaire du groupe (Clément) qui doit
   remplir ces conditions : le tester sur la place PROD bien avant la sortie.
2. **Vigiles et police** : le code le confirme, ils attrapent sans enlever de vie (aucune perte de PV).
3. **Potions** : leurs icônes et modèles ne doivent rien évoquer d'alcool (Clément).
4. **Serveurs privés** désactivés sur le Creator Hub (Cantin).
5. **Chat** pas coupé dans les réglages de la place (sinon « communication » change).
6. **Roue** : son écran `UI_Wheel` et ses icônes (dont `WHEEL_Jackpot`) ne doivent pas faire casino (jetons, machine à
   sous). Sinon, « Jeux d'argent » devient « Oui, non jouable », ce qui limite le jeu aux 13 ans et plus.

---

## 3. Liste de publication PROD, pas à pas (mise à jour du 09/12/2026 pour la sortie du vendredi 11/12)

Remplace la liste du 14/11 (7 étapes d'origine ; les gestes de la copie locale et du prod-check restent, étape 5 et
en-tête de `tools/prod-check.luau`). Faite d'après `src/` à `0724215d`, `docs/claude/plan-de-sortie.md`, la section 0 de
`docs/claude/passation-chef-code-2026-11-28.md` et `docs/claude/notes/2026-12-09_manques-sortie.md`.
**« À vérifier »** = ce que le dépôt ne prouve pas (Creator Hub, contenu de la place PROD, tests humains).
Tout se publie au nom du **groupe RoundStone Studio** (ID 207192094, propriétaire Clément), jamais sur un compte perso.

Repères (`Config/GameEnv`) : DEV = GameId 10774974820, place 131580149465482 ; TEST = GameId 10778712931, place
94785952318518 ; PROD = GameId 10774998269, place 121215476173365. À faire une première fois à blanc sur la place PROD
privée, puis le jour J.

### Étape 0 : conditions avant de commencer

- [ ] Les tests humains des fonctions « oui » du tableau de lancement sont passés (liste « Tests à faire » de la liaison).
      Règle C2 : en PROD, seul ce qui a un test humain passé est allumé. **À vérifier** : au 09/12 le cœur de la V1
      (`EconomyBT`, `ItemsV3`, `WeaponsV2`, `TutorialV3`, `StoreStealth`, `GuardAlert`, `ChaseV3`, `RebirthBT`) n'a aucun
      test passé et les zones 4 à 6 ne sont pas construites (`2026-12-09_manques-sortie.md`, A1 à A4).
- [ ] Séance « V1 candidate » jouée sur le DEV (T-615) : `LaunchProfile` = `V1Candidate`, achats coupés dans le DEV publié.
- [ ] `Config/LaunchProfile.luau` à jour : `perl tools/ironix/profil-lancement.pl --verifier` répond « à jour » (vérifié le
      09/12 : 150 allumées, 45 éteintes, 29 sans choix, 12 hors tableau, 34 décisions ouvertes, empreinte d59169e5).
      Sinon : `perl tools/ironix/profil-lancement.pl`, relire le diff, le committer à part (chef code).
- [ ] Suite complète de bancs verte sur le `src` qui part (dernière : 434/434 le 09/12 sur `src` `2808f405`, puis 41 bancs
      ciblés ; **à refaire sur le commit de sortie**) et typecheck sans nouvelle erreur.

### Étape 1 : place PROD, groupe, Creator Hub (à vérifier : tout se lit sur le Creator Hub)

- [ ] Place PROD « Steal a Shop » dans le groupe RoundStone Studio, **privée** tant que tout n'est pas fini.
- [ ] Le rôle « Dev » d'Ironix peut publier cette expérience ; le propriétaire du groupe a un compte vérifié et la double
      authentification (L-613).
- [ ] **Admins** (`Config/Admin.luau`) : en ligne, admin = un `UserIds` ou un rang de groupe >= `MinGroupRank` (254) ;
      vérifier le rang du rôle « Dev » d'Ironix. Personne d'autre.
- [ ] **Badges** (`Config/Badges.luau`) et **produits Robux** : les Ids PROD sont écrits dans `Config/Monetization.luau`
      (`Config/ProductIds.luau` ne contient que la table `Dev`). Chaque offre vendue au lancement existe sur le Creator Hub de
      la PROD au bon prix. `RobuxCrate` et `ServerLuck` (Ids à 0, `2026-12-09_manques-sortie.md` B4) : créer les produits ou
      les laisser éteints ; `Luck3OnHold` reste `false` (carte « Soon »).
- [ ] **Armes et trails en Robux** (L-440, prix validés par Clément en L-687 ; `Features.CosmeticRobuxBuy`, coupé en PROD) :
      28 produits développeur à créer **au nom du groupe**, dans la PROD et dans le DEV, un par objet (les 7 premiers
      rangs de chaque famille, zones 1 et 2, ne sont pas vendus en Robux : pas de produit, bouton caché). Clé de
      l'offre, nom de l'objet, prix en Robux :
      armes : `WeaponCrowbar` Crowbar 19, `WeaponShovel` Shovel 29, `WeaponCactusClub` Cactus Club 29, `WeaponPickaxe`
      Pickaxe 49, `WeaponShipOar` Ship Oar 49, `WeaponHammer` Hammer 79, `WeaponAnchor` Anchor 79, `WeaponIcePick` Ice Pick
      99, `WeaponSledgehammer` Sledgehammer 99, `WeaponFireAxe` Fire Axe 149, `WeaponObsidianAxe` Obsidian Axe 149,
      `WeaponAngleGrinder` Angle Grinder 199, `WeaponChainsaw` Chainsaw 299, `WeaponMagmaHammer` Magma Hammer **499** ;
      trails : `TrailWind` Wind 49, `TrailSnow` Snow 49, `TrailFootprints` Footprints 79, `TrailCandyCane` Candy Cane 79,
      `TrailAurora` Aurora 99, `TrailTurbo` Turbo 99, `TrailLightningTrail` Lightning 149, `TrailRainbow` Rainbow 149,
      `TrailComet` Comet 199, `TrailLava` Lava 199, `TrailHyperspace` Hyperspace 199, `TrailGalaxyTrail` Galaxy 299,
      `TrailPhoenix` Phoenix 299, `TrailBlackHole` Black Hole 299.
      Id PROD : champ `Id` de la ligne de l'offre dans `Config/Monetization.luau` (`ItemRobuxOffers`) ; Id DEV : même clé
      dans `Config/ProductIds.luau` (table `Dev`) ; prix de secours déjà posés (champ `Price` de la même ligne). Tant qu'un
      Id vaut 0 : bouton « Soon ». `tools/prod-check.luau` met un rouge si `CosmeticRobuxBuy` est allumé avec un de ces
      Ids PROD à 0.
- [ ] Creator Hub > PROD > Paramètres > Sécurité : accès Studio aux API **coupé** (un Play sur PROD écrirait dans les vrais
      profils) ; `HttpEnabled` coupé.
- [ ] **Permissions d'utilisation des assets** : animations, sons, images et maillages du groupe autorisés pour
      l'expérience PROD (pas seulement DEV). En Play sur la copie : aucune ligne « Failed to load animation / sound ».

### Étape 2 : Play de contrôle sur DEV (Studio)

- [ ] Play sur la copie du DEV avec `LaunchProfile` = `V1Candidate` : aucune ligne rouge du ContractChecker, aucune erreur,
      rapport d'écarts du profil lu.
- [ ] « Serveur + 2 clients » : boucle complète (entraînement, casse, colis, vigile, exposition, encaissement) et un vol
      entre joueurs. Compte neuf : le tutoriel démarre (profil vide). En Studio le tuto est sauté (`TutorialSkipInStudio`) :
      le relancer par le crochet `TutorialReset` du Workspace.
- [ ] Simulateur d'appareil : un Android et un iPhone, portrait et paysage (T-195, T-191 : **à vérifier**, pas joués au 09/12).

### Étape 3 : réglages du code pour le commit de sortie (`src/`, Ironix seul)

Décision de Cantin (08/12) : `RobuxShop` et `EconomyBT` sont allumés **dans le fichier** `Config/Features.luau`, après leurs
séances de test, car ils ne se règlent pas à chaud (un serveur PROD qui démarre sans réponse de ConfigService les garderait
éteints toute sa vie). Renaissance en PROD : allumer ensemble `EconomyBT`, `RebirthBT`, `HeistZoneReference` et
`RebirthKeepAll` (`docs/claude/notes/2026-12-08_renaissance-chemin.md`).

- [ ] Le commit de sortie ne change que ces lignes (lot 1 : `RobuxShop`, `EconomyBT`, catalogue et économie) ; tout le reste
      reste `false` en PROD et s'allume par clé. **À vérifier** : branche et liste de clés `Feature_X` par lot pas encore
      préparées (`2026-12-09_manques-sortie.md`, A6).
- [ ] Contrôle fait le 09/12 sur `0724215d` : chaque interrupteur ajouté depuis le 05/12 a son PROD à `false` et sa variante
      `…Dev`, sauf les cas voulus. À `true` en PROD, sans variante `Dev` : `FittingRoomOffInTest` (n'agit que dans le jeu
      TEST), `LeaderboardHideDevs` (allumé en PROD à la demande de Cantin, 05/12), `V1CandidatePurchases` (n'agit que dans le
      DEV publié), `TutorialSkipInStudio` (Studio seulement). `Luck3OnHold` est à `false`, sans variante. Quatre variantes
      `Dev` volontairement à `false` : `ArmoredVanBannerDev`, `UnboxSilhouettesPrevZoneDev`, `SeenEdgeSignalDev`,
      `StoreReqSignsDev`. Relancer ce contrôle sur le commit de sortie.
- [ ] **À vérifier** : les changements de `Config/Zones.luau` et `Config/Items.luau` du 09/12 (chances de la zone 2, bandeaux
      « Pirate Port » et « Christmas Village », catalogue) ne sont pas derrière un interrupteur : ils partent en PROD tels quels.
- [ ] Aucun `print` de débogage bruyant dans la sortie d'un Play.

### Étape 4 : DataStore PROD et profils existants

- [ ] DEV et PROD sont deux expériences : `PlayerData` est une base différente dans chacune (nom fixé dans `DataService`, à
      ne jamais changer).
- [ ] **À vérifier** : conversion des profils PROD déjà existants au premier chargement avec `EconomyBT` + `ItemsV3`
      (`DataService.luau`, irréversible en pratique) : pas de banc sur des profils synthétiques de l'ancienne version
      (`2026-12-09_manques-sortie.md`, A9). Ne pas publier sans.
- [ ] Ne jamais publier DEV par-dessus PROD pendant que des joueurs jouent : publier, puis redémarrer les serveurs.

### Étape 5 : copie locale et `tools/prod-check.luau`

- [ ] Dans la place DEV, Fichier > Enregistrer dans un fichier (`StealAShop-PROD-AAAAMMJJ.rbxl`), fermer, ouvrir ce fichier
      (`PlaceId` = 0 : le retrait y est permis).
- [ ] Coller `tools/prod-check.luau` avec `RETIRER = false` et lire le rapport : dossiers `_*` du Workspace et de ServerStorage,
      `MapBackups`, `MapBackup_*` et `_Sauvegarde_*`, `FX_Auras_Import`, `FX_Eclair_Cloud`, `GuiAnimatorPlugin`, `TestService`,
      packs piégés de L-143, scripts suspects, `HttpEnabled`, attributs de test du Workspace.
- [ ] `RETIRER = true`, relancer, puis `RETIRER = false` : rapport à 0.
- [ ] Lire d'abord le bloc « VÉRIFICATIONS PROD » en tête du rapport (lecture seule, 09/12) : **rouge = ne pas publier**,
      orange = à regarder, vert = bon. Il contrôle : Ids PROD de tous les gamepasses, produits, paliers d'Ouvrir maintenant,
      boosts, caisse (si allumée) et badges (non nuls, aucun Id de DEV, aucun doublon) ; `Config/GameEnv` et
      `ProductIds.Environment` (jeu lu comme PROD, ni DEV ni TEST, achats ouverts, place = PROD ou copie locale) ;
      interrupteurs de `Config/Features` contre le profil `Config/LaunchProfile` (même calcul que le jeu :
      `Shared/LaunchProfile.Gaps`, variantes `…Dev` ignorées) et empreinte du profil ; attribut `LaunchProfile` de
      `ServerScriptService` ; attributs de test du Workspace ; dossiers `Greybox`, `Backup`, `Sandbox`, `Proto`… sans préfixe `_`.
      Ces lectures passent avant le nettoyage et ne retirent rien, même avec `RETIRER = true`.
- [ ] Aucun rouge. Un rouge « Interrupteurs » veut dire que `Config/Features` (valeurs PROD) n'est pas encore aligné sur
      le profil de lancement (`perl tools/ironix/profil-lancement.pl --verifier`) : décision d'Ironix, pas du script.
- [ ] À la main : l'attribut `LaunchProfile` se lit au bilan (le script ne l'efface pas : `game.ServerScriptService:SetAttribute("LaunchProfile", nil)`).
- [ ] Jamais retirés : `ServerStorage/AnimRigs`, `ServerStorage/RBX_ANIMSAVES`, les dossiers de code.

### Étape 6 : publier au nom du groupe

- [ ] Fichier > Publier sur Roblox sous… > tuile « Steal a Shop » du groupe > place de départ > **Écraser** (jamais « Publier »
      simple depuis DEV). Fermer la copie locale (pour ne pas la republier).
- [ ] Redémarrer les serveurs (Creator Hub > Mettre à jour / Redémarrer les serveurs).
- [ ] Place PROD encore privée : rejoindre avec 2 comptes, refaire la boucle, quitter et revenir (sauvegarde), tuto d'un
      compte neuf.
- [ ] Page du jeu (section 1), icône et miniatures de Clément, questionnaire de maturité (section 2 ; à revoir si
      `RobuxCrate`, `ServerLuck` ou le ×3 Luck sont vendus : offres aléatoires payantes).
- [ ] Le jour J : passer l'expérience en **Publique** (Creator Hub > Publier > Gérer l'audience). Noter la publication dans le
      journal des décisions du doc partagé (section 15).

### Étape 7 : allumage par lots sans republier (`Config/LiveFeatures`)

Creator Hub > le jeu PROD > Configs : une clé booléenne `Feature_<Nom>` (préfixe `LiveFeatures.KeyPrefix`) = `true`, publiée.
Clé absente : la valeur de `Config/Features`. Seuls les noms de la liste `Hot` changent sur un serveur déjà lancé ; les
autres prennent la valeur au **prochain serveur** (redémarrer les serveurs). Secours sur un seul serveur : la commande
d'admin `/feature <Nom> on|off`. DEV et PROD ont chacun leurs clés.

- [ ] **À vérifier** : le mécanisme n'a jamais été prouvé sur un jeu publié (T-350 ouvert) : le jouer sur le DEV publié avant le
      jour J (clé posée, serveur redémarré, effet constaté, clé retirée).
- [ ] Allumer lot par lot (lots : `docs/claude/plan-de-sortie.md`, section 5 ; ordre : `docs/claude/liste-lancement.md`), un
      test humain par lot, puis un jeu de test (boucle, sauvegarde) après chaque lot.
- [ ] Une fonction qui tourne mal : sa clé repasse à `false` (ou est supprimée), sans republier.
- [ ] Une fonction qui dépend d'une autre (`ChaseRamp` dépend de `ChaseV3`, etc.) ne s'allume pas seule.

### Ce que `tools/prod-check.luau` contrôle depuis le 09/12 (relevé du 09/12 : ce qui manquait est fait)

Fait le 09/12 : le script a maintenant un bloc de vérifications en lecture seule (rouge, orange, vert) en tête du rapport :
Ids PROD (0, Id de DEV, doublons), `Config/GameEnv` et `ProductIds.Environment`, interrupteurs contre `Config/LaunchProfile`,
attribut `LaunchProfile`, attributs de test, dossiers de travail sans `_`. Il tourne en Edit, sans Play. Banc hors Studio :
`prodcheck` (fausse place, vrais modules de `src/shared`). Rester à faire, à la main : les Ids existent bien sur le Creator Hub
(le script ne peut pas le lire), la liste ci-dessous ne vaut plus que pour ce qu'il ne lit toujours pas.

Avant le 09/12, le script ne lisait ni `Config/` ni `Features`. Il ne contrôlait pas :

- les Ids PROD de `Config/Monetization.luau` (non nuls, existants) ;
- les interrupteurs PROD de `Config/Features.luau` (lesquels sont à `true`) ni leur accord avec `Config/LaunchProfile` ;
- `Config/GameEnv` (GameId PROD 10774998269) ni `ProductIds.Environment` (doit rester « Auto ») ;
- l'attribut `LaunchProfile` de `ServerScriptService` (posé pour la séance V1 candidate, reste dans la place) ;
- les attributs de test des nouveautés du 05 au 09/12 qui ne finissent pas par `Test|Debug|Now|SkipTo|Reset` ;
- les dossiers `Greybox` (ou équivalents) qui ne commencent pas par `_`, et les anciennes zones laissées dans le DEV.

Ces contrôles de code peuvent vivre dans `src/` (lus au démarrage) : décision d'Ironix, pas fait ici.

## 4. Ce que chacun doit fournir

### Clément (visuels)

| Livrable | Taille et format exigés par Roblox | Règles |
| --- | --- | --- |
| **Icône** | Carré, **512 × 512 px** au moins (modèle Roblox de 512 × 512), PNG ou JPG | Lisible à environ 150 × 150 px ; montre le vrai jeu (pas d'image trompeuse) ; une seule par langue |
| **Miniatures** | **1920 × 1080 px, 16:9** (autre ratio = étirée), PNG, JPG, GIF, TGA ou BMP, moins de 3 Mo ; **10 au plus** (vidéos comprises) | Vraie scène du jeu ; peu de texte, rien d'important en bas (nombre de joueurs) ; pas de prix ni de promesse ; textes de la section 1 |
| **Vidéo** (facultative) | Comptée dans les 10 ; 3 envois par mois (un refus compte) ; pas sur console ni casque VR | Vrai gameplay ; montage, angles et logo permis ; musique du catalogue Roblox sans paroles ; ni voix ni narration ; pas d'images réelles |
| Miniature « samedi » | Même format | Une version « NEW UPDATE! » par mise à jour |

Toutes ces images passent par la modération de Roblox avant d'être visibles : les envoyer au moins 2 ou 3 jours
avant la sortie.

### Cantin (Ironix), lui-même

1. Creator Hub : vérification d'âge ou d'identité, double authentification, et (pour tous les âges) Roblox Plus ou
   Premium 2 mois ou les 1 000 Robux remboursables. Claude ne peut ni ne doit le faire à sa place.
2. Vérifier qui, de lui ou de Clément, doit remplir ces conditions pour un jeu de groupe (point 2.1).
3. Régler le rang « Dev » ou `Admin.UserIds` (étape 2).
4. Remplir la page, choisir le genre, téléverser icône et miniatures de Clément.
5. Remplir le questionnaire avec la section 2, relire l'aperçu de la note, l'envoyer.
6. Faire la liste de publication (section 3), publier, passer en public le jour de la sortie.
7. Écrire la part des Robux du groupe reversée à chacun avant toute publication (Partie 1, question ouverte
   « Partage des revenus »).

---

## Sources (doc officielle Roblox, lue le 2026-11-14)

- Questionnaire et notes (relue le 2026-11-24 pour la section 2) :
  https://create.roblox.com/docs/production/promotion/content-maturity
- Objets aléatoires payants (relue le 2026-11-24) :
  https://create.roblox.com/docs/production/monetization/randomized-virtual-items-policy
- Genres et sous-genres (relue le 2026-11-24) : https://create.roblox.com/docs/production/publishing/experience-genres
- Rendre un jeu public, conditions, frais, titre et description (relue le 2026-11-24) :
  https://create.roblox.com/docs/production/publishing/publish-experiences-and-places
- Miniatures et vidéos : https://create.roblox.com/docs/production/publishing/thumbnails
- Icône : https://create.roblox.com/docs/production/publishing/experience-icons
- Règles de conduite (métadonnées trompeuses = spam) :
  https://en.help.roblox.com/hc/en-us/articles/203313410-Roblox-Rules-of-Conduct

Aucune règle propre aux jeux « Steal a … » ni au thème du vol n'a été trouvée : le vol cartoon relève des règles
générales (violence cartoon, pas de techniques criminelles détaillées).

## Résultat du prod-check en lecture seule (Claude, 2026-11-14, place DEV en Team Create, `RETIRER = false`)

- Dossiers de développement à retirer avant la PROD : `Workspace._SHOWROOM_CLEMENT` (30 096 objets), `Workspace._INBOX_CLEMENT` (vide), `ServerStorage._GREYBOX_REMPLACE` (856 objets).
- Packs piégés de L-143 : aucun (déjà retirés). Scripts suspects (`Runtime`, `ScreenBuilder`, `require` d'un numéro, `loadstring`, `getfenv`, `HttpService`) : aucun.
- `HttpService.HttpEnabled = false` : bien. Aucun attribut de test sur le Workspace.
- 5 scripts hors des dossiers de code, à regarder avant la PROD :
  - `Workspace._PROTO_AURA_ECLAIR.Mannequin.Animate` (LocalScript) : prototype d'aura de Clément, posé à la racine du Workspace et pas dans un dossier de développement, il partirait en PROD ; à ranger dans `_SHOWROOM_CLEMENT` ou à ajouter à la liste du prod-check ;
  - `ReplicatedStorage.GuiAnimatorPlugin` (3 ModuleScripts sains, restes d'un plugin, déjà cités en L-143) : à retirer s'ils ne servent pas ;
  - `TestService.LuauLSP_Settings` (ModuleScript, réglages de l'extension Luau LSP) : à retirer de la copie PROD.
- Depuis le lot101 (a434), ces trois cas sont retirés par le prod-check (règles 1, 6 et 7 de l'étape 4).
