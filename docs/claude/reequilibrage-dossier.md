# Dossier du rééquilibrage de Steal a Shop (économie et progression)

Dossier écrit le 01/12/2026 par Claude (session d'Ironix, chef code), en lecture seule du dépôt, à la demande de Cantin. Il est fait pour être transmis tel quel à une **IA conseillère externe** qui connaît le genre « Steal a … » sur Roblox, mais rien de ce projet ni de son code. Il ne change rien au jeu : aucun fichier de `src/` n'a été touché.

Base lue : `main` au commit `79233c57` (liaison jusqu'à L-580), plus la branche `poursuite-option-a` (`ce4039d6`, pas encore fusionnée) pour la poursuite. Les numéros de ligne cités (`fichier:ligne`) sont ceux de ce commit.

---

## 0. Mode d'emploi

### 0.1 Ce qu'il faut savoir pour lire ce dossier

- **Le jeu** : jusqu'à 6 joueurs par serveur. Chaque joueur a une **boutique** (sa parcelle dans le hub, la « zone safe ») où il expose des objets qui rapportent des **$/s**. Il les vole dans des **magasins PNJ** alignés dans un **couloir** de 6 **zones**, de plus en plus riches et dures. Boucle : tapis de course (stat **Speed**) et achats d'armes et d'auras (stat **Strength**, les dégâts) → casser la **vitrine** d'un magasin PNJ avant la fin d'un chrono → ouvrir sur place **un colis** du rayon (sa rareté, sa chance, l'objet qui sort, son poids, sa mutation) → ramener l'objet à la zone safe en semant le **vigile** → l'exposer → encaisser → améliorer → braquer plus loin, ou braquer la boutique d'un autre joueur.
- **Serveur autoritaire** : le serveur décide de tout ce qui touche à l'argent, aux PV, aux raretés et aux prix ; le client ne fait qu'afficher.
- **Argent** : un seul compteur, `Cash`, nombre Luau (double 64 bits), dans le profil sauvegardé par ProfileStore.
- **Notation des grands nombres** (celle du jeu, `src/shared/Format.luau`) : K = 10³, M = 10⁶, B = 10⁹, T = 10¹², **Qa** = 10¹⁵, **Qi** = 10¹⁸, puis Sx, Sp, Oc, No, Dc (10³³).
- **Échelle des vitesses** : Roblox mesure la marche en studs/s (`WalkSpeed`). Depuis le 16/11 (vague 61), la vitesse **réelle** est le double de la formule (`Balance.Stats.RealSpeedScale = 2`, `src/shared/Config/Balance.luau:67`) : « marche 16 » à l'échelle 1 = 32 studs/s en jeu. Les tableaux donnent les deux quand c'est utile.

### 0.2 PROD, DEV, TEST, LAB et interrupteurs

- Trois jeux Roblox (plus un LAB) : **PROD** (le jeu public, pas encore sorti), **DEV** (le jeu de travail), **TEST** (copie publique pour les testeurs, traitée comme le DEV, `src/shared/Config/GameEnv.luau`), **LAB** (essais isolés, traité comme TEST).
- Chaque fonction nouvelle passe derrière un **interrupteur** de `src/shared/Config/Features.luau`. Beaucoup ont deux lignes : `Nom` (allumé partout, donc en PROD) et `NomDev` (allumé seulement dans DEV, TEST et LAB). **Règle C2 de Cantin (24/11)** : en PROD, à la sortie, seul ce qui a passé un test humain est allumé ; tout le reste est codé, éteint, et doit pouvoir se rallumer **sans republier** (surcharge depuis le Creator Hub, `src/shared/LiveFeatures.luau`, appliquée au prochain serveur pour les interrupteurs d'économie).
- **Décision de Cantin du 29/11 (V1)** : la nouvelle économie (`EconomyBT`, « table 2 ») et le nouveau catalogue d'objets (`ItemsV3`) **sortent en V1** (`docs/claude/liste-lancement.md:87` et `:90`). Aujourd'hui ils sont encore **éteints en PROD et allumés en DEV**. Tout le reste du tableau de lancement est encore à remplir par Clément (L-544, L-554).

Les interrupteurs qui touchent l'économie, état au commit lu :

| Interrupteur (`Features.luau:ligne`) | PROD | DEV/TEST | Ce qu'il change |
| --- | --- | --- | --- |
| `EconomyBT` (412) / `EconomyBTDev` (415) | false | true | Table 2 de l'économie (tous les nombres de la section 2) ; profils convertis au chargement |
| `ItemsV3` (237) / `ItemsV3Dev` (239) | false | true | Catalogue v3 (objets « drôles ») ; raretés des zones 1 et 2 changées |
| `WeightIncomeV2` (433) / `…Dev` (435) | false | true | Revenu proportionnel au poids (×1 000 à 10 000 kg) ; paliers de poids V2 ; prix de la table 2 remis à l'échelle (« table 2 bis ») ; seulement avec la table 2 |
| `LuckModelV2` (425) / `…Dev` (427) | false | true | Modèle de chance « R2, sans plafond » (chance achetée qui pousse ×8 et ×10, chance serveur sur les rayons, les mutations, la roue) |
| `LuckAdditive` (470) / `…Dev` (472) | false | true | Les bonus de chance s'additionnent (×3 + ×2 = ×5) au lieu de se multiplier |
| `RebirthBT` (419) | false | false | Renaissance permise avec la table 2 : **coupée partout**, donc la renaissance disparaît dès que la table 2 est active |
| `Rebirth` (28) | true | true (mais coupée par la table 2) | Renaissance |
| `ArmoredVan` (137) | true | true | Fourgon blindé toutes les 30 min |
| `ArmoredVanV2` (148) / `…Dev` (150) | false | true | Fourgon V2 (paliers zone 6 → zone 1, 12 colis au sol) |
| `ArmoredVanBurst` (142) / `…Dev` (144) | false | true | Colis du fourgon V1 qui jaillissent (V2 l'emporte) |
| `ZoneBoxEverywhere` (480) / `…Dev` (482) | false | true | Plus de colis Standard/Premium/Luxe : camion, cadeaux, codes donnent des colis de zone |
| `SkillOfflineTime` (243) / `…Dev` (245) | false | true | 2 nœuds de l'arbre : +30 min de hors ligne chacun |
| `SkillBoxLuck` (355) / `…Dev` (357) | false | true | Nœud « chance des colis » de l'arbre |
| `ServerLuck` (361) / `…Dev` (363) | false | true | Chance du serveur en Robux (×2, ×4, ×8) ; produits non créés (`Id = 0`) |
| `RobuxShop` (23) | false | false | Boutique Robux fermée partout (Cantin crée lui-même produits et gamepasses) |
| `TrainingX4` (543) / `…Dev` (545) | false | true | Gamepass ×2 Training devient ×4, non cumulé avec ×2 Speed |
| `WeightTail` (440) / `…Dev` (442) | false | true | Étiquettes Titan/Cosmic au-delà de 10 000 kg (le tirage au-delà de 10 000 kg, « a528b », n'existe pas ; le revenu reste plafonné à 10 000 kg, `src/shared/ItemWeight.luau:200`) |
| `HugeWeightSize` (462) / `…Dev` (464) | false | true | Taille visuelle ×160 à 10 000 kg (aucun effet sur l'argent) |
| `UnboxHitLuck` (395) / `…Dev` (397) | false | true | Chance qui « monte » à chaque coup sur le colis : **visuel seulement** depuis le 28/11 |
| `ZoneLuckScale` (737) / `…Dev` (739) | false | true | Chance et cote « 1 IN N » **affichées** à l'échelle de la zone : **visuel seulement** |
| `BoxZoneTag` (714) / `…Dev` (716) | false | true | Colis étiqueté « ZONE N » : l'objet sort de la zone N |
| `ChaseV3` (38) / `…Dev` (40) | false | true | Nouvelle poursuite du vigile de jour |
| `Wheel` (79), `Quests` (76), `WeeklyChest` (59), `FortuneTower` (56), `TruckEvent` (31), `NightCycle` (29), `HeistPartnerBonus` (91), `Index` (27) | true | true | Roue, quêtes, coffre hebdo, tour, camion, nuit, prime au complice, index |

**Piège à connaître** : la table 2 n'est **pas un seul objet**. Avec `WeightIncomeV2` allumé, `Config/Economy` remplace les prix de la table 2 par ceux d'une « table 2 bis » (`src/shared/Config/Economy.luau:275-328`, `:377-379`). Tous les tests du DEV depuis le 27/11 ont été faits avec la table 2 bis, le poids V2 et la chance R2 additive. Le tableau de lancement ne dit encore rien de `WeightIncomeV2`, `LuckModelV2` ni `LuckAdditive` (lignes 91, 111, 114 de `liste-lancement.md`, colonne vide). Sortir `EconomyBT` seul donnerait une économie (table 2 sans poids V2, prix d'a497) que personne n'a jouée depuis le 27/11.

---

## 1. La boucle de progression, en chiffres

Chaque sous-section dit la formule, les valeurs, et ce qui diffère entre PROD (table 1) et DEV (table 2 bis, catalogue v3, poids V2, chance R2 additive).

### 1.1 La stat Speed et la marche

**Ce que c'est.** `Stats.Speed` (la « vitesse entraînée ») ne sert qu'à deux choses : la **marche** du personnage et le **panneau** de chaque zone. La valeur affichée au joueur et comparée au panneau est la **Speed affichée** = Speed entraînée × multiplicateur du trail équipé (`Formulas.ShownSpeed`, `src/shared/Config/Formulas.luau:26`).

**Marche** (`Formulas.WalkSpeed`, `Formulas.luau:35-44`, appliquée par `src/server/Services/StatsService.luau:177`) :

`WalkSpeed réelle = 2 × min(70, 16 + WalkPerDecade × log10(1 + Speed affichée / SpeedScale))`

| | Table 1 (PROD) | Table 2 (DEV) |
| --- | --- | --- |
| `WalkPerDecade` | 4 (`Balance.luau:79`) | 2,95 (`Economy.luau:191`) |
| `SpeedScale` | 100 (`Balance.luau:80`) | 140 (`Economy.luau:192`) |
| Marche de départ / plafond (réel) | 32 / 140 studs/s | 32 / 140 studs/s |

C'est une échelle **logarithmique** : multiplier la Speed par 10 ne donne que +8 studs/s réels (table 1) ou +5,9 (table 2). Porter un colis ou un objet PNJ : ×0,9 (`Balance.Carry.NPCBoxSpeedMultiplier`, `Balance.luau:232`). Porter un objet volé à un joueur : vitesse fixe 32 (`:236`), et 40 × 0,85 = 34 dans la zone safe (`Balance.SafeZoneSpeed`, `:263-273`).

**Sources de Speed :**

- **Tapis** de sa parcelle (`Formulas.TreadmillGain`, `Formulas.luau:139`) : gain par seconde = `GainPerSecond × 2^(niveau affiché − 1)`. Table 1 : 1/s au niveau 1, 20 niveaux (524 288/s au niveau 20). Table 2 : 6/s au niveau 1, 25 niveaux (100 663 296/s au niveau 25 ; `Economy.luau:193`, `:199`). Le serveur verse une fois par seconde.
- **Bonus au tap** : supprimé le 28/11 (`Training.Treadmill.TapBonus = 0`, `src/shared/Config/Training.luau:33` ; avant +50 % pendant 1 s après un tap ; bug « chaque clic donne ×2 »).
- **Bulles ×N** autour du tapis (`src/shared/Config/Bubbles.luau:21-36`) : une bulle toutes les 4 à 6 s, 2 au plus, vie 6 s ; un clic donne le gain d'une seconde × N, N tiré dans ×2 (55 %), ×3 (22 %), ×4 (11 %), ×5 (6 %), ×7 (3,5 %), ×10 (2 %), ×20 (0,5 %). Valeur moyenne ×3,05 toutes les 5 s, soit un tapis **×1,61** pour qui les prend toutes (×1,30 pour le « joueur moyen » du simulateur).
- **Trail** (traînée) : multiplie la Speed affichée : Dust ×2, Wind ×3, Turbo ×5, Comet ×8, Hyperspace ×12 (`src/shared/Config/Cosmetics.luau:118-122`).
- **Gamepasses** (Robux, boutique fermée aujourd'hui) : ×2 Speed (49 R$) et ×2 Training (149 R$, ×4 et non cumulé avec `TrainingX4`) (`src/shared/Config/Monetization.luau:189-199`).
- **Événement live** « Training Weekend » ×2 pendant 48 h (`src/shared/Config/LiveEvents.luau:90`).
- La potion de vitesse a été **retirée** le 14/11 (`src/shared/Config/Potions.luau:22-23`).

### 1.2 La stat Strength (dégâts par coup)

`Dégâts d'un coup = Power de l'arme × Multiplier de l'aura` (`Formulas.HitDamage`, `Formulas.luau:21`), × 1,5 en plus avec la **potion de force** (2 min ; `Potions.luau:40`), qui n'entre dans **aucun** calcul de PV ni de panneau. Il n'y a plus de banc ni de stat Force depuis le 14/11. Le plafond de **5 coups par seconde** vaut pour tout le monde et toutes les cibles (`Balance.Hit.MaxHitsPerSecond`, `Balance.luau:96`).

**Armes** (`src/shared/Config/Tools.luau:62-68`) : la puissance est la même dans les deux tables, seuls les prix changent (section 2).

| Arme | Power | Prix table 1 | Prix table 2 bis |
| --- | --- | --- | --- |
| Fists (départ) | 1 | 0 | 0 |
| Wrench | 5 | 300 | 400 |
| Crowbar | 100 | 3,1K | 1,9M |
| Hammer | 2 000 | 88K | 210M |
| Sledgehammer | 40 000 | 1,2M | 1,1T |
| FireAxe | 60 000 | 9,9M | 800T |
| AngleGrinder | 100 000 | 69M | 6Qa |

**Auras** (8 vendues, `Cosmetics.luau:91-98` ; 6 anciennes retirées de la boutique, `:75-80`, gardées pour la migration et pour les **kits** des zones, qui les nomment encore) :

| Aura | ×dégâts | Prix table 1 | Prix table 2 bis |
| --- | --- | --- | --- |
| Shine (≈ Spark) | ×2 | 100 | 130 |
| Fire (≈ Flame) | ×3 | 4,7K | 1,1M |
| Storm | ×4 | 22K | 70M |
| Poison (≈ Lightning) | ×5 | 130K | 210M |
| Tornado (≈ Plasma) | ×8 | 1,9M | 1,1T |
| Angel (≈ Galaxy) | ×12 | 15M | 330T |
| Demon | ×16 | 39M | 2,1Qa |
| Chained (≈ Royal) | ×20 | 110M | 6Qa |

**Nouveau (L-578, L-579, 01/12)** : Clément a décidé de passer de 7 à **21 armes** (14 nouvelles, du plus faible au plus fort, réparties dans les 6 zones : Plunger, Frying Pan en zone 1 ; Machete, Tiki Club, Stone Axe en zone 2 ; Shovel, Cactus Club, Pickaxe en zone 3 ; Ship Oar, Anchor en zone 4 ; Ice Pick en zone 5 ; Obsidian Axe, Chainsaw, Magma Hammer en zone 6). **Aucune puissance ni aucun prix n'est fixé** : ils sont à faire. Les zones y sont nommées par biomes (ville, jungle, désert, pirate, glace, volcan), alors que `Config/Zones` dit encore Mini Mart, Toys, Electronics, Jewelry, Gallery, Bank (`src/shared/Config/Zones.luau:90-157`).

### 1.3 Les vitrines des magasins PNJ

Chaque zone fixe deux choses : sa **Speed demandée** (`SpeedRequired`) et son **kit** (une arme et une aura) ; tout le reste est **calculé** (`Zones.luau:194-224`).

- `AdvisedDamage` = Power de l'arme du kit × aura du kit : **1, 10, 300, 10K, 320K, 2M** (zones 1 à 6, identique dans les deux tables ; marche « lissée » par a226 le 17/11).
- **PV de la vitrine** (`Zones.luau:173-179`, `:215`) : `PV = AdvisedDamage × n × T × 5 / (1 + 0,03 × T)`, où 5 = coups/s, 0,03 = régénération de 3 % des PV max par seconde (`Balance.Window.RegenPerSecond`, `Balance.luau:101`), et :
  - zones 2 à 5 : n = 1 joueur, T = `SoloBreakTime` = **6,5 s** (`Balance.luau:127`) → facteur 27,197 ;
  - zone 6 : n = `LastZoneTeamSize` = **2 joueurs**, T = `LastZoneBreakTime` = **6 s** (`:130-131` ; 6,5 → 6 le 28/11, Cantin : « très, très juste ») → facteur 50,847 ;
  - zone 1 : fixé à **15 PV** (`Zones.luau:99`, vague 61).
- **Chrono de police** : au premier coup, la vitrine doit tomber en **8 s** (`Balance.Window.BreakTimer`, `Balance.luau:104`), sinon elle revient à ses PV max. Après la casse, chrono « HEIST » de **10 s** (`:144`) avant que le rideau tombe.
- Un joueur ne peut braquer qu'un magasin à la fois (`:160-165`). **Un seul colis par braquage** (vague 62, 15/11).

Temps de casse au niveau exact du kit (calcul : `t = PV / (n × 5 × dégâts × potion − 0,03 × PV)` ; le banc a226, qui compte des coups entiers, donne 14,3 s / 8,3 s / 5,8 s en zone 6, T-499) :

| Zone | PV | Seul | Seul + potion | À 2 | À 2 + potion |
| --- | --- | --- | --- | --- | --- |
| 1 | 15 | 3,3 s | 2,1 s | 1,6 s | 1,0 s |
| 2 | 272 | 6,5 s | 4,1 s | 3,0 s | 1,9 s |
| 3 | 8 159 | 6,5 s | 4,1 s | 3,0 s | 1,9 s |
| 4 | 271 967 | 6,5 s | 4,1 s | 3,0 s | 1,9 s |
| 5 | 8 702 929 | 6,5 s | 4,1 s | 3,0 s | 1,9 s |
| 6 | 101 694 915 | **14,6 s (> 8 s : impossible)** | **8,5 s (impossible)** | 6,0 s | 3,8 s |

Conséquences : la **force est une barrière dure** (on casse ou on ne casse pas dans les 8 s ; avec la régénération, un joueur à moins de 3 % × PV / 5 de dégâts par seconde ne fait jamais tomber la vitrine) ; la zone 6 est **impossible seul** par construction.

### 1.4 Le panneau de conseil et le vigile de jour

**Le panneau** (billboard `BB_StoreInfo` au-dessus de chaque vitrine, bandeau `UI_ZoneBanner` à l'entrée de zone ; `src/shared/AdvicePanel.luau`) écrit « Speed 15K » (= `SpeedRequired`) et « Strength 10 » (= `AdvisedDamage`), en zone 6 « Strength 2M ×2 players » (`AdvicePanel.luau:70-83`). Couleur : vert si la valeur du joueur atteint la valeur conseillée, orange de 50 à 99 % (`Balance.StorePanel.OrangeFrom = 0.5`, `Balance.luau:137`), rouge en dessous. En zone 6, le vert demande la force **de deux joueurs** (un joueur seul au kit est orange). **Les arches de zone ne bloquent personne** (`TutorialService.luau:1424`, relevé par l'enquête a514) : le panneau conseille, il n'interdit rien.

**La vitesse du vigile.** Le vigile de magasin de jour poursuit le porteur jusqu'à la zone safe, sans fin (`Balance.Guard`, `Balance.luau:199-228`). Distance de la vitrine à la zone safe (`ReturnDistance`) : 75, 175, 300, 450, 625, 825 studs (`Zones.luau:100-155`). Trois règles coexistent :

1. **PROD (poursuite V2)** : au-dessus de la Speed du panneau, le vigile reste à 14 studs et **n'attrape jamais** en ligne droite ; en dessous, il se rapproche jusqu'à 16 studs/s, linéairement selon la Speed (`docs/claude/poursuite-vigile-dossier.md:255`).
2. **DEV (poursuite V3, `ChaseV3Dev`)** : vitesse propre du vigile `GuardSpeed = 2 × arrondi(0,9 × marche au panneau + 1)` (`Zones.luau:219-220`) : 26,8 ; 41,6 ; 52,4 ; 63,2 ; 74,0 ; 91,0 studs/s (table 2). Au panneau exact avec l'objet, le vigile est plus rapide de 2 studs/s, mais n'a pas le temps d'attraper avant la zone safe s'il part de sa distance de croisière.
3. **Option A de Cantin (29/11, branche `poursuite-option-a`, pas fusionnée)** : base du vigile V3 = `Zones[z].PanelCarrySpeed` = la marche **exacte** d'un porteur au panneau, objet compris (sans le +1) ; `Chase.V3.PanelBase = true`. Valeurs (table 2) : 28,8 ; 39,6 ; 50,35 ; 61,1 ; 72,0 ; 89,0 studs/s. Au panneau et au-dessus, le vigile **tient** son écart ; sous le panneau, il le réduit de (base − marche) ; un arrêt ou un demi-tour = capture. Modèle hors Studio : `docs/claude/poursuite/modele-resume.txt` (branche `poursuite-option-a`).

**Ce que l'option A dit de l'économie (important).** D'après le modèle de la branche, un porteur à **la moitié** de la Speed du panneau n'est **pas** attrapé avant la zone safe, ni en zone 3 (capture prévue à 17,6 s, zone safe atteinte à 6,2 s) ni en zone 6 (écart encore de 35,6 studs à l'arrivée). Comme la marche suit le logarithme de la Speed, il faut environ **30 fois moins** que le panneau (calcul de ma part : −5,3 studs/s par facteur 10 avec l'objet, en table 2, contre une croisière de 24 à 45 studs) pour être rattrapé dans les zones actuelles. Autrement dit : **la Speed n'est presque pas une barrière** ; la force l'est. Ce constat dépend de la longueur des zones : Clément a décidé le 29/11 de les allonger d'environ ×2,27 (L-576 : 2 064 studs de couloir au lieu de 908), ce qui doublera les retours et redonnera du poids à la Speed.

### 1.5 Les colis : rareté, chance, objet, poids, mutation

Déroulé d'un braquage réussi : la vitrine tombe, le joueur ouvre **un** colis du rayon (10 emplacements par magasin, `Balance.Heist.ShelfSlots`, `Balance.luau:157`), l'objet sort, réservé 5 s à l'ouvreur (`ShelfOpen.ReserveTime`, `src/shared/Config/ShelfOpen.luau:91`), puis il le porte jusqu'à sa boutique. Les rayons se remplissent à la tombée de chaque nuit.

**Étape 1 : la rareté du colis**, tirée à la mise en rayon dans `Rarities.ZoneOdds` (`src/shared/Config/Rarities.luau:267-283`) :

| Zone | Table 1 + catalogue v2 (PROD) | Catalogue v3 (DEV) |
| --- | --- | --- |
| 1 | Commun 100 | Commun 97, Peu commun 3 |
| 2 | Commun 98,4, Peu commun 1,6 | Commun 74, Peu commun 24,8, Rare 1,2 |
| 3 | Commun 33, Peu commun 65, Rare 2 | identique |
| 4 | Commun 38,5, Peu commun 37,5, Rare 21,2, Épique 2,8 | identique |
| 5 | Peu commun 38,7, Rare 37,5, Épique 21, Légendaire 2,8 | identique |
| 6 | Rare 38,9, Épique 36,4, Légendaire 24,235, Mythique 0,42, Secret 0,045 | identique |

Ces pourcentages de colis sont réglés pour viser la vraie part de chaque rareté **d'objet** (repères de Cantin du 20/11 : la plus basse de la zone ≈ la moitié, celle qui apparaît de 1 à 3 %, Mythique ≈ 0,5 %, Secret de 0,02 à 0,05 %). Divin (8e rareté) : 0 partout, aucun objet.

**Étape 2 : la chance de la boîte** (`ShelfOpen.LuckTable`, `ShelfOpen.luau:41-49`) : ×1 (55 %), ×1,5 (20 %), ×2 (12 %), ×3 (7 %), ×5 (4 %), ×8 (1,5 %), ×10 (0,5 %) ; moyenne ×1,74. Puis, selon les interrupteurs (`src/shared/OpenLuck.luau`, en-tête) :

- PROD : chance = tirage × événement × chance serveur (Robux) × arbre (BoxLuck ×1,1 à ×1,5, `src/shared/Config/SkillTree.luau:313`) ; tout se multiplie ; pile maximale ×120.
- DEV (R2 + additif) : la **chance achetée** = somme des bonus actifs (personnelle ×3 pendant 30 min, Robux 79 R$ ; serveur ×2/×4/×8 ; arbre ×1,1 à ×1,5) ; elle multiplie les parts du ×8 et du ×10 (prises sur ×1), puis le ×N tiré ; pile maximale ×125. La chance serveur monte aussi la rareté des colis mis en rayon, les mutations et la roue.
- **Visuel seulement** (rien ne change au tirage) : la chance qui « monte » à chaque coup sur le colis (`UnboxHitLuck`, jusqu'à ×4 la base affichée, `src/shared/Config/Unbox.luau:384-394`) et l'affichage par zone (`ZoneLuckScale`, `ShelfOpen.luau:156-178`) : chance affichée de 1–100 en zone 1 à 10B–1T en zone 6, cote « 1 IN N » affichée de 2–50 à 5B–500B. Décision de Cantin (28/11) : « purement visuel, aucun rééquilibrage, vraies cotes gardées pour tout ce qui s'achète en Robux ».

**Étape 3 : la rareté de l'objet**, tirée dans la table de la caisse (`ShelfOpen.BoxRarityOdds`, `ShelfOpen.luau:70-79` ; une caisse Commune : Commun 88,8 %, Peu commun 9, Rare 1,8…), limitée aux raretés de la zone, et chaque cran **au-dessus** de la caisse est multiplié par `ShelfStepUp = 0,05` (×0,05 par cran, ×0,0025 pour deux ; `:86`), avant que la chance multiplie ces parts « au-dessus » (`LuckBoost = "AboveBox"`, `:89` ; calcul dans `src/shared/Config/ShelfBoxes.luau:96-134`). Résultat mesuré le 27/11 (L-444 a) : un colis Commun en zone 2 donne 99,5 % de Communs, encore 95 % à ×10 de chance. **La montée est presque nulle** ; Clément voulait « qu'une boîte épique puisse donner un commun… et la commune un rare » : demande encore ouverte.

**Étape 4 : l'objet**, au hasard dans sa zone et sa rareté (`Items.Pick`). Catalogue v2 (PROD) : 83 objets ; v3 (DEV) : 12 objets tirés par zone (11 en zone 6, plus le Secret), 11 hors tirage. **Catalogue v5.2 validé par Clément le 29/11 (L-559), pas codé** : 72 objets, **deux raretés par zone** (Z1 Commun + Peu commun, Z2 Peu commun + Rare, … Z6 Mythique + Secret), le Secret seulement en zone 6, la montée de rareté plafonnée à la rareté haute de la zone ; revenus et pourcentages « à Ironix ».

**Étape 5 : le poids** (`src/shared/Config/Weight.luau`, `src/shared/ItemWeight.luau`), de 1 à 10 000 kg, tiré par paliers (uniforme en logarithme dans un palier). Il fait la taille et le revenu : facteur = `(kg / 10)^IncomeExponent`, plafonné à 10 000 kg (`ItemWeight.luau:200`).

| | PROD (paliers d'origine) | DEV (poids V2) |
| --- | --- | --- |
| Paliers (`Weight.luau`) | `Tiers` (161-175) : 10 000 kg à 0,001 % | `TiersV2` (81-95) : 10 000 kg à 0,2 % (1 sur 500) |
| Exposant du revenu | 1/3 (208) : 10 000 kg = ×10 | 1 (186) : 1 kg ×0,1, 100 kg ×10, 10 000 kg ×1 000 |
| Effet de la chance | ×chance sur les paliers ≥ 50 kg (`LuckFrom`, 180) | ×chance^(k/9), k = 1 à 9 selon le palier |
| **Facteur moyen** (mon calcul, chance ×1 / ×3 / ×10) | ×1,22 / ×1,48 / ×1,88 | **×11,6 / ×22,8 / ×49,8** |

(Le commentaire de `Economy.luau:265` dit « ×9 en moyenne » : c'était la règle a513 v1 ; avec les paliers V2 de Cantin, la moyenne est ×11,6.)

**Étape 6 : la mutation d'effet** (`src/shared/Config/Mutations.luau:80-88`), tirée à part : Shiny ×1,5 (6 %), Gold ×2 (3 %), Neon ×2,5 (2 %), Diamond ×3 (1,5 %), Glitch ×4 (1 %), Hacked ×6 (0,5 %), Rainbow ×10 (0,2 %) ; 14,2 % au total, **×1,19 en moyenne**. Les tailles Huge (250 kg+) et Colossal (2 500 kg+) sont des étiquettes de poids, sans revenu en plus.

**Antivol en base** : un objet tout juste posé reste volable pendant 5 s (Commun) à 120 s (Secret) (`ShelfOpen.AntiTheft`, `ShelfOpen.luau:122-131`).

### 1.6 Le revenu des objets exposés

**Formule** (`Formulas.ItemIncome`, `Formulas.luau:72-96`), puis × poids × mutation, arrondi à l'entier (`Formulas.RoundIncome`, `:54`, au moins 1 $/s) :

- **Table 1** : `Income[rareté] × (1 + 0,25 × zones au-dessus de la première zone de la rareté) × 1,1^(rang − 1)` ; Income = 1, 8, 60, 450, 3 500, 25 000, 150 000 (Secret), 750 000 (Divin) (`Economy.luau:116`, `Rarities.IncomeRules`, `Rarities.luau:349-353`).
- **Table 2** (a497, 26/11) : `25^rareté × 10^(zone de l'objet − 1) × 1,1^(rang − 1)` ; Commun = 1, Peu commun 25, Rare 625, Épique 15 625, Légendaire 390 625, Mythique 9 765 625, Secret 244 140 625, Divin 6,1B (`Economy.luau:185`) ; le Secret et le Divin comptent en zone 6, la caisse exclusive Robux en zone 5,5 (`:187`).
- Le **rang** est la place de l'objet dans sa zone et sa rareté (ordre de l'index), +10 % par rang.

**M global** (`src/server/Services/DisplayService.luau:165-200`) = (1 + bonus en %) × multiplicateurs : Premium Roblox +10 % (`Monetization.luau:435`), amis présents +15 % chacun, 4 au plus (`src/shared/Config/Hub.luau:12-13`), renaissances +50 % chacune, additionnées (`src/shared/Config/Rebirths.luau:96`, `src/server/Services/RebirthService.luau:512`) ; × gamepass ×2 Cash (299 R$), × boost ×2 (récompenses, roue), × événement « Admin Abuse » ×2 (samedi 16 h, 30 min, `LiveEvents.luau:78`, `:95`), × potion Money ×2 (2 min).

**Encaissement** : les $/s tombent sur la plaque de chaque présentoir ; le joueur passe dessus pour encaisser (gamepass Auto Collect : tout seul). Les **présentoirs** : 4 au départ, 8 au rez-de-chaussée, puis un **étage** acheté et ses 8 places, plus 4 présentoirs bonus du gamepass +4 Displays (`Balance.Display`, `Balance.luau:246-249` ; `src/shared/Config/ShopGrowth.luau:77-86`). Inventaire non exposé : 30 objets.

**Prime au complice** : chaque ami entré dans le même magasin reçoit 60 s du revenu de l'objet rapporté (`Balance.luau:170`).

### 1.7 Les gains hors ligne

`gain = absence (plafonnée) × revenu exposé au départ × M global sans les boosts × taux` (`src/shared/Config/Offline.luau`, `OfflineService`). Versé au clic « Claim ».

| | Table 1 (PROD) | Table 2 (DEV) |
| --- | --- | --- |
| Taux | 100 % (`Offline.luau:73`) | 50 % (`Economy.luau:256`, L-413, Clément d'accord le 26/11) |
| Plafond de base | 4 h | 2 h (`Economy.luau:257`, a515, Cantin 27/11) |
| Avec les 2 nœuds de l'arbre (+30 min chacun, `SkillOfflineTime`, éteint en PROD) | 5 h | 3 h |

Pas de plafond par jour : chaque retour paie une absence complète (enquête a514). Sur 8 h de nuit, un joueur de zone 6 récupère l'équivalent de 1 h à 1 h 30 de jeu actif en table 2.

### 1.8 Les améliorations de la boutique

**Tapis** (`src/shared/Config/Upgrades.luau:53-61`, `Formulas.UpgradeCost` `Formulas.luau:118`) : liste de prix explicite (`Costs`), un prix par niveau.

| Niveau affiché | Gain/s table 1 | Prix du suivant, table 1 | Gain/s table 2 | Prix du suivant, table 2 bis |
| --- | --- | --- | --- | --- |
| 1 | 1 | 150 | 6 | 150 |
| 2 | 2 | 570 | 12 | 450 |
| 3 | 4 | 2,2K | 24 | 34K |
| 4 | 8 | 2,8K | 48 | 70K |
| 5 | 16 | 3,6K | 96 | 150K |
| 6 | 32 | 4,6K | 192 | 480K |
| 7 | 64 | 15K | 384 | 970K |
| 8 | 128 | 46K | 768 | 1,4M |
| 9 | 256 | 140K | 1,5K | 2,9M |
| 10 | 512 | 430K | 3K | 5,3M |
| 11 | 1K | 1,3M | 6,1K | 9,4M |
| 12 | 2K | 3,7M | 12,2K | **9,4B** |
| 13 | 4K | 14M | 24,5K | 20B |
| 14 | 8,1K | 51M | 49,1K | 41B |
| 15 | 16,3K | 190M | 98,3K | 85B |
| 16 | 32,7K | 700M | 196K | **8,5T** |
| 17 | 65,5K | 2,6B | 393K | 27T |
| 18 | 131K | 9,6B | 786K | 170T |
| 19 | 262K | 35B | 1,5M | 300T |
| 20 | 524K | (max) | 3,1M | 460T |
| 21 à 25 | — | — | 6,2M à 100M | 700T, 1,1Qa, 1,65Qa, 2,5Qa, (max) |
| **Cumul pour tout acheter** | | **48,1B** | | **6,9Qa** |

Découpage de Cantin (25/11) pour la table 2 : niveaux 1-3 en zone 1, 4-8 en zone 2, 9-12 en zone 3, 13-16 en zone 4, 17-25 en zone 5, avec un **grand saut** à l'entrée de chaque zone (« il faut braquer une nouvelle boutique pour acheter le tapis suivant ») ; les niveaux 19 à 25 coûtent chacun au moins une absence complète du joueur moyen (`Economy.luau:194-200`). Le modèle 3D du tapis change tous les 2 niveaux (11 variantes, plus Casino en DEV ; `Upgrades.luau:109-146`), purement visuel.

**Présentoirs** (5e au 8e, puis l'étage et ses 8 places) :

| | Table 1 | Table 2 bis |
| --- | --- | --- |
| 5e à 8e | 500 ; 1,3K ; 1,6K ; 2,1K | 600 ; 1,6K ; 34K ; 68K |
| Étage | 2,8K | 3,7M |
| Places 1 à 8 de l'étage | 3,6K ; 4,8K ; 9,8K ; 20K ; 42K ; 72K ; 120K ; 300K | 6,2M ; 7M ; 8,4B ; 19B ; 38B ; 3,3T ; 8T ; 28T |

### 1.9 L'arbre de compétences

`src/shared/Config/SkillTree.luau` : tuiles achetées avec l'argent du jeu, certaines ouvertes par les renaissances. Prix table 1 (`SkillTree.luau`) et table 2 bis (`Economy.luau:302-317`), par niveau :

| Tuile | Effet | Table 1 | Table 2 bis | État |
| --- | --- | --- | --- | --- |
| Walls | décor (aucun effet) | 1,3K → 1,6M (4 niv.) | 1,7K → 79B | allumée |
| GlassThickness (Reinforced Door) | +8 à +40 coups sur la porte de sa boutique | 1,9K → 6M (5) | 2,6K → 9T | allumée |
| GlassRegen | réparation 4 à 8 %/s de la porte | 2,6K → 5M (5) | 3,5K → 5T | allumée |
| Cameras | alerte, voleur surligné | 980 → 100K (3) | 1,3K → 11M | DEV seulement |
| Bodyguards | agent de sécurité | 3,8K → 160M (5) | 5,6K → 550T | éteinte partout |
| PotionLuck | potions ×1/0,8 à ×2 plus souvent | 1,7K → 150K (3) | 2,3K → 34M | allumée |
| Curtain | fermer sa boutique 45 à 60 s (1 renaissance) | 2,6K, 27K | 3,5K, 1,8M | allumée |
| DoorGuard | garde à la porte (3 renaissances) | 530K | 3,8B | éteinte |
| PotionTime | potions ×1,25 / ×1,5 plus longues (2 ren.) | 3,8K, 49K | 5,6K, 4,6M | allumée |
| Traps | 1 à 4 pièges (4 ren.) | 27K → 9,9M | 1,8M → 43T | DEV seulement |
| BoxLuck | chance des colis ×1,1 à ×1,5 | 6K → 35M (5) | 22K → 150T | DEV seulement |
| FittingRoom | déguisement 60 s | 50K | 4,6M | allumée |
| OfflineTime1 / 2 | +30 min de hors ligne | 250K / 2,5M | 98M / 200T | DEV seulement |

Les prix de la table 2 suivent la règle « un prix garde sa valeur comptée en revenus » (courbe d'a497), puis les facteurs d'a513 ; **ils n'ont jamais été simulés** (`Economy.luau:269`).

### 1.10 Boutiques d'armes, d'auras et de trails

Prix : sections 1.2 et 2. Règle de la table 2 (a497, Cantin 26/11) : **le kit d'une zone coûte ce qu'il faut pour que la force arrive en même temps que la vitesse** (avant a497, la force de la zone 6 arrivait à 7 h 30 et la vitesse à 20 h). Le kit de la zone 2 (Wrench + Shine) reste payé par les **dons du tutoriel** (étapes 7 et 8, `src/shared/Config/Tutorial.luau:78-79`).

**Armes de Clément, 21 au lieu de 7 (01/12, L-578, L-579, L-586 ; décisions de Cantin)** : 12 armes intermédiaires entre les armes des kits (puissance par interpolation géométrique entre voisines, prix sur la même position) et deux armes de fin de jeu après l'Angle Grinder, dans l'ordre de Clément. Les kits des zones, donc les PV des vitrines, ne changent pas ; l'Angle Grinder reste le kit de référence de la zone 6 (et du simulateur, qui lit les kits par identifiant). Interrupteur `WeaponsV2` (DEV seulement au 01/12).

Prix retenus pour l'économie V1 testée (table 2 poids V2) des deux armes de fin de jeu, et règle V1 de la zone 6 :

| Arme | Puissance | Prix retenu | Ce qu'elle permet en zone 6 (Royal, chrono 8 s) |
| --- | --- | --- | --- |
| Angle Grinder (kit) | 100 000 | 6 Qa | à deux au niveau du panneau ; seul, 8,5 s avec la potion : échoue |
| Chainsaw | 140 000 | **23 Qa** | seul avec la potion de force (5,67 s) ; sans potion 9,3 s : échoue |
| Magma Hammer | 200 000 | **90 Qa** | seul sans potion (6,00 s) |

Délai simulé entre l'achat de l'Angle Grinder et la première casse solo de la vitrine Z6 (joueur moyen seul, 101 parties, jeu du 01/12) : **4 h 18** [1 h 05 – 6 h 11] avec la Chainsaw et la potion, **12 h 15** [5 h 48 – 15 h 51] en économisant pour le Magma Hammer. Délais simulés **hors cadeaux** (récompenses, roue) et en supposant **une potion de force disponible** pour la Chainsaw (elles apparaissent dans le couloir, 5 en stock). Prochain signal pour revoir ces prix : le **temps réellement joué** entre l'achat de l'Angle Grinder et la première casse solo de Z6. Détail et commandes : rapport `armes-simulation.md` des notes du chef code.

### 1.11 La renaissance

`src/shared/Config/Rebirths.luau`, `src/server/Services/RebirthService.luau` (en-tête, lignes 1-60). Conditions : un montant d'argent **et** un objet précis, remis. Gain : **+50 % de revenus permanents** par renaissance, additionnés (×1,5, ×2, ×2,5…), l'ouverture de tuiles de l'arbre et un titre. Remis à zéro : argent, Speed, tapis, présentoirs, armes, auras, trails, hors ligne en attente, tous les objets sauf les **3 qui rapportent le plus**. Gardés : index, arbre, achats Robux, récompenses, etc.

| Renaissance | Argent table 1 | Argent table 2 bis | Objet demandé (v2) | Temps de jeu simulé (14/11, périmé) |
| --- | --- | --- | --- | --- |
| 1 | 170M | 600T | Diamant géant (Légendaire Z6) | 8 h 14 |
| 2 | 4,2B | 15Qa | Trône en or (Légendaire Z6) | 15 h 56 |
| 3 | 11B | 40Qa | Statue de la Liberté (Mythique Z6) | 22 h 49 |
| 4 | 17B | 60Qa | Peluche géante (Peu commun Z2) | 30 h 08 |
| 5 | 22B | 80Qa | PC gamer (Rare Z3) | 36 h 35 |
| 6 | 27B | 95Qa | Couronne (Épique Z4) | 42 h 10 |
| 7 | 42B | 150Qa | Masque ancien (Légendaire Z5) | 49 h 51 |
| 8 | 59B | 220Qa | Coffre de diamants (Mythique Z6) | 55 h 59 |
| 9 | 63B | 230Qa | Clé du coffre ultime (Mythique Z6) | 64 h 06 |
| 10 et suivantes | 76B, puis ×1,3 chacune | 280Qa, puis ×1,3 | Clé du coffre ultime | 70 h 07 |

État : **allumée en PROD** (table 1), **coupée en DEV et TEST** par la table 2 (`Economy.RebirthAllowed`, `Economy.luau:391` ; `Rebirths.luau:82`), avec des montants « V0 d'attente » jamais simulés. **L-545** (Clément, 28/11 : « seul l'argent part » à la renaissance) a été **mis de côté** par Cantin le 29/11 : la renaissance se décide dans le tableau de lancement. En sortant `EconomyBT` en V1 sans `RebirthBT`, la renaissance **disparaît** de la V1.

### 1.12 Roue, récompenses, coffre, index, codes, quêtes

- **Roue** (`src/shared/Config/Wheel.luau:50-59`) : un tour gratuit par jour UTC. 5 min de revenus (30 %), colis de sa meilleure zone (20 %), ×2 argent 10 min (15 %), potion Money (5 %), 15 min de revenus (15 %), « Rare Box » = colis de la **zone suivante**, 3 meilleures raretés à 60/30/10 % (7 %), potion de force (5 %), 60 min de revenus (3 %). Avec la chance R2, les secteurs de poids ≤ 7 sont multipliés par la chance achetée (`:64`, `:121-138`), et les chances affichées sont les vraies (règle Roblox, a511).
- **Récompenses du jour** (`src/shared/Config/Rewards.luau:70-81`) : J1 5 min de revenus, J2 colis (de zone avec `ZoneBoxEverywhere`), J3 15 min, J4 colis « Premium » (meilleure zone, meilleure rareté ×1,5), J5 ×2 argent 15 min, J6 30 min, J7 **objet Épique ou mieux**. Un jour manqué fait reculer d'un jour. **L-577 (Clément, 01/12)** : J2 deviendrait la caisse Épique et J5 une **grosse arme** (masse sur la maquette ; aucun `Kind` ne donne d'arme aujourd'hui).
- **Temps de jeu du jour** (`Rewards.luau:85-90`) : 5 min → 2 min de revenus ; 15 min → colis de la meilleure zone ; 30 min → ×2 argent 10 min ; 60 min → colis de la **zone suivante** (3 meilleures raretés).
- « X min de revenus » = revenu actuel × minutes, au moins 50 $/min (`:124`).
- **Coffre de la semaine** (5 jours de connexion) : objet Épique ou mieux (`:137-151`).
- **Point important** : un colis « Épique ou mieux » est tiré dans la zone `max(meilleure zone du joueur, première zone où l'Épique existe = 4)` (`src/server/Services/UnboxService.luau:1581-1586`). Un joueur de zone 2 reçoit donc un objet **de zone 4** : en table 2, 15,6M à 18,9M $/s de base (× poids moyen ×11,6), quand son revenu est de quelques centaines de $/s.
- **Index** (`src/shared/Config/Index.luau:126-133`) : une zone complète donne **un** objet de boutique (Wrench, Flame, Turbo, Sledgehammer, Galaxy, Hyperspace), jamais d'argent.
- **Codes** : liste vide côté serveur (`src/server/Services/Code/GiftCodes.luau:19`) ; un code annoncé hors du jeu ne donne rien de ce qui se vend en Robux (a511).
- **Quêtes** (`src/shared/Config/Quests.luau:44-103`) : 3 par jour parmi 6 (braquer → 10 min de revenus ; ouvrir des colis → objet de la 2e rareté de la zone ; gagner 15 min de revenus → ×2 10 min ; tapis → 5 min ; voler un joueur → objet de la rareté la plus haute de la zone ; casser une vitrine → potion Money).

Ces lots **en minutes de revenus** suivent tout seuls l'économie active ; les lots **en objets** (colis de zone, Épique) n'en dépendent pas et sont les plus forts.

### 1.13 Le receleur

`src/shared/Config/Pawn.luau:12` et `Balance.luau:249` : il rachète un objet **120 × son $/s** (mutation et poids compris, sans les bonus du joueur), soit 2 minutes de son revenu. Sert surtout à vider l'inventaire.

### 1.14 Les événements

- **Nuit** (`src/shared/Config/Night.luau:18-20`) : jour 8 min (dont 30 s d'alerte), nuit 2 min ; un mur ferme le couloir, des vigiles de nuit patrouillent ; les rayons se remplissent à la tombée de la nuit.
- **Camion** (`src/shared/Config/TruckEvent.luau:24-52`) : toutes les 8 à 12 min, dans une zone au hasard ; PV = 100 × dégâts conseillés de la zone ; 12 colis (6 « Standard », 4 « Premium », 2 « Luxe », devenus des colis de la zone du camion avec `ZoneBoxEverywhere`) qui tombent au sol pour tous.
- **Fortune Tower** (`src/shared/Config/FortuneTower.luau`) : toutes les 40 à 60 min, en zone 6, 2 joueurs au moins ; PV = 3 × 2M × 5 × 90 = **2,7B** (`:38`) ; 6 colis de la zone 6, Mythique 90 % / Secret 10 % (`:104`, `:118`), tailles Huge 80 % / Colossal 20 %.
- **Fourgon blindé** (`src/shared/Config/ArmoredVan.luau`), toutes les 30 min, le jour, 2 min 30 de trajet :
  - **V1 (PROD)** : PV = 300 × la somme des dégâts des joueurs du serveur (`:44`) ; récompense par rang : **top 3** = colis de la **zone suivante** de la meilleure zone du joueur, 3 meilleures raretés (`:51-58`) ; ≥ 15 % des dégâts : colis de sa zone amélioré ; les autres : colis de sa zone.
  - **V2 (DEV, a516, Cantin 27/11)** : 6 paliers de 25 s, **zone 6 au départ** puis 5, 4… 1 ; seuil fixe = 3 joueurs × 5 coups/s × 20 s × dégâts conseillés de la zone du palier (zone 6 : 600M) ; à la casse, **12 colis** de la zone du palier tombent au sol, ouvrables **par n'importe qui** (3 de la zone au-dessus, 5 aux chances des rayons, 4 améliorés ; chance ≥ ×3 ; `:153-182`). La progression est gardée d'un palier à l'autre (`CarryMax 0,999`).
- **Événements du samedi** (`LiveEvents.luau:78-95`) : Admin Abuse (×2 argent, camions toutes les 2-3 min), Luck ×3 sur les rayons, Sale Night (vitrines à moitié PV), Potion Rain, Item Rain, Training Weekend.

### 1.15 Le vol entre joueurs

`src/shared/Config/PvP.luau` : n'importe qui peut braquer n'importe qui (L-163). La porte d'une boutique se casse en **nombre de coups**, le même pour tous : 40 coups (+8 à +40 par l'arbre), 8 coups/s au plus, réparation après 3 s sans coup (`PvP.luau:23-30`) ; **la force du voleur ne compte pas**. Le voleur prend un objet exposé (1 s de maintien), repart à vitesse fixe (32 studs/s, 34 dans la zone safe) ; la victime a +25 % de vitesse (Adrénaline) et une batte. Ce que gagne le voleur : l'objet entier (avec son poids et sa mutation) ; ce que perd la victime : l'objet. Pas de bouclier pour les débutants sur leur boutique (seulement sur un colis porté pendant les 10 premières minutes). Avec le poids V2, **un seul objet lourd peut valoir plus que tout le reste d'une boutique** : un vol devient beaucoup plus coûteux qu'avant.

### 1.16 Ce qui se vend en Robux et touche l'économie

Boutique fermée partout aujourd'hui (`RobuxShop = false`). Offres codées (`Monetization.luau:189-267`) : ×2 Cash (299 R$), ×2 Training / ×4 (149), ×2 Speed (49), Auto Collect (99), Quick Lock (antivol 2× plus court, 99), +4 Displays (349), Starter Pack (99 : ×2 Cash 1 h + Hammer + 2,6K $, prix en argent identique dans les deux tables), packs de 10 min à 12 h de revenus (29 à 699 R$), Open Now (sauter l'antivol), ×3 Luck 30 min (79), Server Luck ×2/×4/×8 (149/399/999, non créés), caisse exclusive (99 / 249 / 799, chances affichées 30/30/25/10/4/1 %, `:357`). Cantin crée lui-même produits et gamepasses.

---

## 2. Les deux économies côte à côte

### 2.1 Comment le code choisit sa table

`src/shared/Config/Economy.luau` contient les deux tables. `versionFor` (`:355-363`) : table 2 si `Features.EconomyBT`, ou si `EconomyBTDev` et le jeu est DEV, TEST ou LAB ; sinon table 1. Le choix est fait **une fois au chargement du serveur** ; chaque module de Config applique la table 2 **par-dessus** ses propres nombres (`Economy.Override`), la table 1 étant les nombres écrits dans chaque module. Avec `WeightIncomeV2`, la table 2 est remplacée par la table 2 bis (`:371-379`). Un nombre de la table 2 se change dans `Economy.luau`, sans code.

### 2.2 Tous les paramètres

| Paramètre | Table 1 (PROD) | Table 2 (a497) | Table 2 bis (DEV : + poids V2, a513 v2) |
| --- | --- | --- | --- |
| Income par rareté | 1, 8, 60, 450, 3,5K, 25K, 150K, 750K | 1, 25, 625, 15,6K, 391K, 9,77M, 244M, 6,1B | = table 2 |
| Effet de la zone sur le revenu | +25 % par zone au-dessus de la 1re zone de la rareté | ×10 par zone de l'objet | = table 2 |
| SpeedRequired zones 1-6 | 0, 3K, 100K, 3M, 100M, 3B | 0, 15K, 1,6M, 170M, 19B, **30T** | = table 2 |
| Marche (WalkPerDecade, SpeedScale) | 4, 100 | 2,95, 140 | = |
| Tapis : gain niveau 1, niveaux | 1/s, 20 | 6/s, 25 | = |
| Tapis : cumul des prix | 48,1B | 1,38Qa (a497) | **6,9Qa** |
| Présentoirs 5e-8e / étage | 500-2,1K / 2,8K | 600-34K / 3,1M | 600-68K / 3,7M |
| Armes (Wrench → Grinder) | 300 → 69M | 400 → 1,2Qa | 400 → **6Qa** |
| Auras (Shine → Chained) | 100 → 110M | 130 → 1,2Qa | 130 → **6Qa** |
| Trails (Dust → Hyperspace) | 100 → 30M | 100 → 21T | 100 → 110T |
| Renaissances 1 → 10 | 170M → 76B | 120T → 55Qa | 600T → **280Qa** |
| Hors ligne | 100 %, 4 h (5 h) | 50 %, 2 h (3 h) | = |
| Speed donnée par l'étape « Train » du tuto | 10 | 60 | = |
| Classements | store d'origine, Speed rangée telle quelle | suffixe `_E2`, Speed rangée en logarithme | = |
| Poids | ×(kg/10)^(1/3), 10 000 kg à 1 sur 100 000 | idem | ×kg/10, 10 000 kg à 1 sur 500 |
| Store des profils DEV | `PlayerData_DEV_20261114` | `PlayerData_DEV_BT_20261126` | = (le PROD garde `PlayerData`, jamais changé) |

Règle de fabrication des prix de la table 2 bis (`Economy.luau:263-274`) : prix de la table 2 × un facteur par tranche (moins de 10K ×1 ; 10K-100K ×2 ; 100K-1M ×3,5 ; 1M-1B ×1,2 ; 1B-600B ×3 ; 600B et plus ×5), puis × un second facteur (100K-1M ×1,15 ; 10M-1B ×0,7 ; 1B-600B ×0,85), arrondi à 2 chiffres, pour **garder les mêmes temps d'entrée de zone** malgré des revenus ×9 à ×12 plus forts.

### 2.3 Ordres de grandeur

Revenu de base (rang 1 → dernier rang, avant poids et mutation), catalogue actif, sorti des vraies sources (mon script hors Studio sur `tools/ironix/commun/charge.luau`) :

| Zone | PROD : raretés et revenus | DEV : raretés et revenus |
| --- | --- | --- |
| 1 | Commun 1 → 2,8 | Commun 1 → 2,1 ; Peu commun 25 → 30 |
| 2 | Commun 1,2 → 2,4 ; Peu commun 8 → 15,5 | Commun 10 → 18 ; Peu commun 250 → 332 ; Rare 6,2K |
| 3 | Commun 1,5-2,1 ; Peu commun 10-15 ; Rare 60-80 | Commun 100-133 ; Peu commun 2,5K-3,6K ; Rare 62,5K-75,6K |
| 4 | … Épique 450-544 | Commun 1K ; … Rare 625K-756K ; Épique 15,6M-18,9M |
| 5 | … Légendaire 3,5K-4,2K | … Épique 156M-189M ; Légendaire 3,9B-4,7B |
| 6 | Rare 105 … Mythique 25K-30K ; Secret 150K | Rare 62,5M … Légendaire 39B-47B ; Mythique 976B-1T ; Secret 24,4T |

Objet moyen d'un braquage (note a497, avant poids et mutation) : table 2 = 2,2 ; 132 ; 2,8K ; 456K ; 113M ; 25,4B $/s (zones 1 à 6), soit des sauts de ×60, ×21, ×160, ×250, ×220. En DEV, × poids moyen ×11,6 et × mutation ×1,19.

Revenu du joueur moyen simulé à l'entrée de la zone 6 : ~57M $/s (table 2 avant a497), 38,8B $/s (a497). Argent possible après des mois (note a479, table 2 de l'époque) : 155T en 30 jours pour un joueur moyen de zone 6, 33Qi pour un très gros joueur, 266Sx en un an au plafond théorique.

### 2.4 La conversion des profils (`src/shared/EconomyProfile.luau`, `DataService`)

Quand un profil sauvegardé dans une table est chargé par un serveur de l'autre table, il est converti **au chargement, dans les deux sens**, une seule fois (le champ `Economy` du profil dit sa table ; `EconomyProfile.luau:1-34`). Règle de Cantin : « un joueur ne perd rien de ce qu'il a payé ou gagné, et peut faire tout de suite ce qu'il pouvait faire avant » :

- **Argent** (`Cash`, hors ligne en attente) : « courbe des armes » : les 6 armes payantes sont des repères ; entre deux, interpolation logarithmique ; au-dessus de la dernière, le rapport de celle-ci. Mon calcul avec les vraies tables (table 1 → table 2 bis) : 100 → 133 ; 1K → 31,4K ; 3,1K → 1,9M ; 88K → 210M ; 1M → 605B ; 69M → 6Qa ; **1B → 86,9Qa ; 1T → 86,9Qi** (au-delà de la dernière arme, ×8,7·10⁷). L'aller-retour rend exactement le montant de départ.
- **Speed** : « courbe des panneaux » (repères = Speed des zones 2 à 6), appliquée à la Speed affichée avec le meilleur trail : 3K → 15K ; 100K → 1,6M ; 3M → 170M ; 3B → 30T. Toute zone ouverte reste ouverte.
- **Meilleur revenu** (classements) : × le rapport des revenus des objets exposés dans les deux tables.
- **Rien d'autre** : objets, niveaux du tapis et des présentoirs, armes, auras, arbre, renaissances, index, achats Robux ne bougent pas ; les revenus des objets se recalculent tout seuls avec la nouvelle formule.
- **Retour exact** : `EconomyBackup` garde l'avant et l'après ; au retour, un champ qui n'a pas bougé reprend sa valeur d'avant.
- **Catalogue** : `ItemsV3` renomme les objets au chargement (`Items.V2ToV3`, même zone, même rareté, même rang ; une bijection, réversible).
- **Limites** : (1) la conversion ne connaît pas le poids V2 : un objet lourd de PROD (×10 à 10 000 kg) devient ×1 000 ; (2) basculer `WeightIncomeV2` change les prix de la table 2 sans aucune conversion (les profils restent « table 2 ») ; (3) les repères sont **les 6 armes payantes de la table 1, triées par prix** (`EconomyProfile.luau:52-63`), et le module s'arrête si leurs prix ne montent pas strictement dans chaque table (`:73-77`) : **ajouter les 14 armes de L-579 change ces repères** ; il faudra des prix dans les deux tables, croissants dans le même ordre, ou figer la liste des repères ; (4) la conversion se fait sur chaque serveur au chargement : un joueur qui passe d'un serveur table 1 à un serveur table 2 pendant la bascule est converti, puis reconverti s'il retombe sur un vieux serveur ; d'où la consigne de **fermer tous les serveurs** au moment de la bascule.

---

## 3. Tableaux par zone

### 3.1 PROD (table 1, catalogue v2, poids d'origine)

| Zone | Speed panneau | Marche au panneau (réel ; éch. 1) | Kit attendu (arme × aura) | Strength | PV vitrine | Casse seul / +potion / à 2 | Vigile V2 / V3 | Prix du kit | Raretés des colis | Revenu d'un objet (rang 1 → dernier, base) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 0 | 32 ; 16 | Fists | 1 | 15 | 3,3 / 2,1 / 1,6 s | règle V2 / 26,8 | 0 | C 100 | 1-2,8 |
| 2 | 3K | 43,9 ; 22 | Wrench 5 × Spark 2 | 10 | 272 | 6,5 / 4,1 / 3,0 s | V2 / 41,6 | 400 | C 98,4, U 1,6 | C 1,2-2,4 ; U 8-15,5 |
| 3 | 100K | 56 ; 28 | Crowbar 100 × Flame 3 | 300 | 8 159 | 6,5 / 4,1 / 3,0 s | V2 / 52,4 | 7,8K | C 33, U 65, R 2 | R 60-80 |
| 4 | 3M | 67,8 ; 33,9 | Hammer 2K × Lightning 5 | 10K | 271 967 | 6,5 / 4,1 / 3,0 s | V2 / 63,0 | 218K | C 38,5, U 37,5, R 21,2, E 2,8 | E 450-544 |
| 5 | 100M | 80 ; 40 | Sledgehammer 40K × Plasma 8 | 320K | 8 702 929 | 6,5 / 4,1 / 3,0 s | V2 / 74,0 | 3,1M | U 38,7, R 37,5, E 21, L 2,8 | L 3,5K-4,2K |
| 6 | 3B | 91,8 ; 45,9 | AngleGrinder 100K × Royal 20 | 2M (×2 joueurs) | 101 694 915 | 14,6 / 8,5 / 6,0 s | V2 / 84,6 | 179M | R 38,9, E 36,4, L 24,2, M 0,42, S 0,045 | M 25K-30K ; S 150K |

Temps pour entrer dans chaque zone, PROD (simulateur de la passe 4 d'a479, 25/11, sur la table 1 d'alors, 41 parties, médiane ; note `a479-economie-BT.md`, section 2.4 ; hors fourgon, camion, roue et vol) : **joueur moyen** (1 h 30 par jour en deux sessions, hors ligne compté) 11 min, 41 min, 1 h 11, 3 h 01, **6 h 54** ; joueur qui ne quitte jamais le jeu : 10 h 33 ; robot « meilleur objet à chaque magasin » : 2 h 46 ; robot sans chance particulière : 7 h 13. Ces temps sont antérieurs au `TapBonus` à 0 (28/11) et à la vitrine de la zone 6 à 6 s ; ils restent l'ordre de grandeur du PROD.

### 3.2 DEV (table 2 bis, catalogue v3, poids V2, chance R2 additive)

| Zone | Speed panneau | Marche au panneau (réel ; éch. 1) | Kit attendu | Strength | PV vitrine | Casse seul / +potion / à 2 | Vigile V3 / option A | Prix du kit | Raretés des colis | Revenu d'un objet (base) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 0 | 32 ; 16 | Fists | 1 | 15 | 3,3 / 2,1 / 1,6 s | 26,8 / 28,8 | 0 | C 97, U 3 | C 1-2,1 ; U 25-30 |
| 2 | 15K | 44 ; 22 | Wrench × Spark | 10 | 272 | 6,5 / 4,1 / 3,0 s | 41,6 / 39,6 | 530 | C 74, U 24,8, R 1,2 | C 10-18 ; U 250-332 ; R 6,2K |
| 3 | 1,6M | 55,9 ; 28 | Crowbar × Flame | 300 | 8 159 | 6,5 / 4,1 / 3,0 s | 52,4 / 50,35 | 3M | C 33, U 65, R 2 | U 2,5K-3,6K ; R 62,5K-75,6K |
| 4 | 170M | 67,9 ; 33,9 | Hammer × Lightning | 10K | 271 967 | 6,5 / 4,1 / 3,0 s | 63,2 / 61,1 | 420M | C 38,5, U 37,5, R 21,2, E 2,8 | R 625K-756K ; E 15,6M-18,9M |
| 5 | 19B | 80 ; 40 | Sledgehammer × Plasma | 320K | 8 702 929 | 6,5 / 4,1 / 3,0 s | 74,0 / 72,0 | 2,2T | U 38,7, R 37,5, E 21, L 2,8 | E 156M-189M ; L 3,9B-4,7B |
| 6 | 30T | **98,9 ; 49,4** | AngleGrinder × Royal | 2M (×2) | 101 694 915 | 14,6 / 8,5 / 6,0 s | 91,0 / 89,0 | **12Qa** | R 38,9, E 36,4, L 24,2, M 0,42, S 0,045 | M 976B-1T ; S 24,4T |

La marche au panneau de la zone 6 (49,4) sort de la suite régulière +6 par zone (22, 28, 34, 40, 46) : la zone 6 a été repoussée à 30T pour tenir 20 h (note a479). Les PV et les puissances sont **identiques** dans les deux tables ; seuls la Speed demandée, les revenus et les prix changent.

Temps pour entrer dans chaque zone, DEV (simulateur d'a513 v2, 101 parties, médiane, hors ligne 2 h ; `a513v2-rapport.md`) : **joueur moyen 9 min, 41 min, 1 h 51, 6 h 34, 22 h 31** (≈ 15 jours à 1 h 30 par jour). Écart très grand d'une partie à l'autre avec le poids V2 (zone 6 de 12 h 13 à 33 h 54 en a513 v1). Joueur avec ×3 Luck, serveur ×2 et arbre ×1,5 en permanence : 8 min, 21 min, 1 h 01, 3 h 33, **11 h 32**. Avant le poids V2 (a497, 41 parties) : 9 min, 41 min, 1 h 51, 6 h 01, 20 h 17 ; sans hors ligne : 35 h 13 ; joueur passif : 24 h 01 ; robot « meilleur objet » : 12 h 37. Temps pour la **vitesse** et pour la **force** de la zone 6 (a497) : 18 h 02 et 17 h 18 (avant a497 : 20 h 09 et 7 h 30).

### 3.3 Sorties des outils lancées pour ce dossier (01/12)

- `RAPPORT=v2 COURT=1 bash tools/ironix/equilibrage/run.sh` (25 parties) — **c'est la proposition v2 du 14/11, pas le jeu** : elle garde la zone 6 à **6,5 s / 108 786 611 PV** (`tools/ironix/equilibrage/proposition_v2.luau:101-102`) alors que la V0 validée est **6 s / 101 694 915**, et ses Speed de zone sont celles du 14/11. Résultat : joueur moyen 5 min, 23 min, 1 h 01, 2 h 41, 7 h 37 ; prudent 13 h 52 ; acharné 6 h 41.
- `COURT=1 bash tools/ironix/equilibrage/bt.sh` (25 parties) — **valeurs de la passe 4 d'a479 (25/11 : raretés ×60, anciens prix), pas la table 2 du jeu** : joueur moyen 8 min, 46 min, 2 h 05, 5 h 48, 22 h 24 ; sans hors ligne 39 h 47 ; robot ×10 de chance à chaque colis 20 h 42 ; robot « chance absolue » (Rainbow, 10 000 kg, bulles ×20 à chaque fois) 2 h 11.
- Les simulateurs qui ont produit les chiffres de la table 2 du jeu (a497, a513) sont restés dans les dossiers de session des agents (`a497/equilibrage`, `bt497.sh`), **pas dans le dépôt**. Aucun outil du dépôt ne simule aujourd'hui l'économie active.
- Aucun simulateur ne compte : le **fourgon**, le **camion**, la **Fortune Tower**, la **roue**, les **récompenses**, les **quêtes**, le **vol entre joueurs**, la **poursuite** (le joueur simulé n'est jamais attrapé) ni la **longueur réelle** des trajets.

---

## 4. Historique du rééquilibrage

| Date | Qui | Décision ou changement | Où |
| --- | --- | --- | --- |
| 06-11/11 | Clément, Ironix | Économie du MVP : banc (Force), tapis, colis Standard/Premium/Luxe, revenus par zone ; hors ligne 100 % 4 h (Clément, L-084, 08/11) ; mutations (L-084) ; Divin (L-106) | liaison, `Config/Offline.luau:11-13` |
| 12/11 | a102 (proposition v1) | Constat de Clément : « les stats ne comptent presque pas » (zone 6 en 2 h 09, marche au plafond en 29 min) ; proposition : zone 6 en 7 h 32, marche en log | `docs/claude/notes/equilibrage-proposition.md` (archivée) |
| 12-13/11 | Cantin | Chance tirée à l'ouverture (L-112, table ×1 à ×10) ; rareté de l'objet tirée dans la table de la caisse (L-122) | `ShelfOpen.luau` |
| 14/11 | Cantin | **Rééquilibrage v2** (« on va tout reprendre ») : plus de banc ; dégâts = arme × aura ; potion de force ×1,5 ; tapis 1/s ×2 par niveau, 20 niveaux ; zone 6 en ~7 h 30 ; zone 6 à deux minimum ; 5 coups/s ; chrono de police 13 → **8 s** ; chrono HEIST 6 s ; profils DEV remis à zéro | L-149, L-151, L-157 ; `reequilibrage-v2-decisions.md` ; commit `7d771b9e` (a134) |
| 14/11 | Cantin | Renaissances recalculées en V0 (L-158), coupées ; plus de bouclier, tout le monde vole tout le monde | `renaissance-proposition.md` |
| 15/11 | Cantin, Clément | **Poids** de 1 à 10 000 kg (taille et revenu, racine cubique) ; un seul colis par braquage ; cinématique d'ouverture | L-198, a203 |
| 15/11 | Clément | Renaissance : +50 % de revenus, tuiles de l'arbre, titre (L-173) ; récompense d'index = un objet (L-192) | `Rebirths.luau:5-16` |
| 16/11 | Cantin | Vitesse réelle ×2 (`RealSpeedScale`) ; zone 1 à 15 PV (vague 61, a198) ; bulles ×N (a214) | `Balance.luau:60-67` |
| 17/11 | Cantin | Marche des dégâts du panneau lissée : 1, 10, 300, 10K, 320K, 2M ; zone 6 « 2M ×2 players » (vague 68, a226) | `Zones.luau:9` |
| 19-20/11 | Cantin, Clément | **Raretés par zone**, fin des colis Standard/Premium/Luxe sur les rayons, revenus par rareté (1/8/60/450/3,5K/25K/150K), +25 %/zone, +10 %/rang, vraie cote « 1 IN N », `ShelfStepUp` 0,05, prix remis à l'échelle (Crowbar 3,1K, Hammer 88K…) | L-266, a262 |
| 21/11 | Cantin | Bulles deux fois moins souvent ; chrono HEIST 6 → 10 s ; Fortune Tower à 3 joueurs | `Bubbles.luau:33`, `Balance.luau:142` |
| 22/11 | Cantin | Cadeaux de 15 et 60 min et lots de la roue = colis de zone (meilleure zone ; zone suivante) | a309 |
| 23/11 | Cantin | Fourgon blindé V1 (V0) ; tout le contenu des MAJ se code maintenant | a409 ; mémoire `feedback-tout-maintenant` |
| 24/11 | Cantin | **Règle C2** ; catalogue v3 (a429) ; colis de zone partout (C1, a440) | liaison, `Features.luau` |
| 25/11 | Cantin | **Économie « B/T »** (a479, 4 passes) : raretés ×60, zone 6 à 30T en ~20 h, tapis 6 crédits/s et 25 niveaux avec grand saut par zone, chance R2 sans plafond, renaissance coupée, profils DEV neufs ; codée par a486 (`Config/Economy`, conversion des profils) | L-424, commits `4c69cf99` → `30938af4` |
| 25-26/11 | Cantin, Clément | Hors ligne **50 %** et prix du tapis calés sur l'argent gagné en jouant (L-413, a490) ; arbre : nœuds hors ligne (a481) | L-413 |
| 26/11 | Cantin | **a497** : revenus ×25 par rareté et ×10 par zone ; la force d'une zone arrive avec sa vitesse (kits beaucoup plus chers) ; raretés des zones 1-2 du v3 ; « aucun $/s n'a de décimales » (a493) | `a497-note-gains-zone.md`, commit `eacab990` |
| 26/11 → 27/11 | Cantin | Début du jeu jugé trop long (26/11), puis « pas si long » (27/11) : **ne pas toucher aux temps de zone** | mémoire `project-reequilibrage-debut` |
| 27/11 | Clément, Cantin | **Poids V2** : « 10 000 kg = ×1 000 » (L-444 b) ; paliers V2 et chance progressive (a513 v2) ; prix de la table 2 remis à l'échelle ; bonus de chance additionnés | `a513-page.md`, commits `aa450a0c`, `9d1c4fde` |
| 27/11 | Cantin | Hors ligne 2 h au plus en table 2 (a515) ; fourgon V2 (a516) | `Economy.luau:254-257` |
| 27/11 | Cantin | **Mis en attente** : fourgon blindé « +1 zone » (cause d'un testeur arrivé en zone 6 en deux courtes sessions : 5 fourgons gagnés ≈ 2 h 30 suffisent ; enquête a514) et « Rare Box » de la roue | mémoire `project-plus-tard` |
| 28/11 | Cantin | Vitrine zone 6 : 6,5 → **6 s** (101 694 915 PV) ; `TapBonus` 0,5 → **0** ; gains des coups sur le colis **purement visuels** ; chance et cote affichées par zone (variante B, **purement visuel**, L-441/L-538) ; taille ×160 à 10 000 kg (variante A) | commits `b0ca62ce`, `01d09607`, `b8efadfb` |
| 28/11 | Clément | Renaissance « seul l'argent part » (L-545) ; zone 1 pilote plus grande, plus de colis (L-543) | liaison |
| 29/11 | Cantin | **V1 : `EconomyBT` et `ItemsV3` à la sortie** ; renaissance décidée dans le tableau (L-545 de côté) ; boutique Robux par Cantin | `liste-lancement.md`, commit `c4eb389b` |
| 29/11 | Clément | Catalogue **v5.2** (72 objets, 2 raretés par zone, Secret en zone 6) : validé, pas codé (L-559) ; zones **×2,27 plus longues** (L-576) | liaison |
| 29/11 | Cantin | Poursuite **option A** : vigile de jour sur les talons, base = marche au panneau, portage compris (`PanelCarrySpeed`, `Chase.V3.PanelBase`) ; branche `poursuite-option-a`, à vérifier dans le LAB | passation, branche |
| 01/12 | Clément | J2 = caisse Épique, J5 = grosse arme (L-577) ; **21 armes au lieu de 7** (L-578, L-579), sans puissance ni prix | liaison |

---

## 5. Les contraintes

1. **Règle C2** : en PROD, seul ce qui a passé un test humain s'allume ; tout se rallume sans republier. Conséquence : chaque changement de valeur doit pouvoir vivre derrière une table ou un interrupteur, et la PROD reste la table 1 tant que `EconomyBT` n'est pas allumé.
2. **Argent en `number` Luau** (double) : entier exact jusqu'à **2^53 ≈ 9Qa**. Vérifié par le banc a486 (`tests.economie.luau`, contrôles R0 à R8 : +1 $ perdu à partir de 2^53 ; à 280Qa, un gain de 16 $ est perdu et un prix de 16 $ ne débite rien ; relecture exacte à 17 chiffres ; affichage « $9Qa », « $280Qa », « $1No ») : pertes **invisibles** pour le joueur. Mais la table 2 bis **dépasse 2^53 dans la Config elle-même** : kit de la zone 6 = 12Qa, Demon 2,1Qa, Chained 6Qa, renaissances 15Qa à 280Qa, cumul du tapis 6,9Qa. Les classements (OrderedDataStore, entiers seulement) rangent le revenu et la Speed en logarithme en table 2. Jamais de `%d` sur un montant. La borne de la commande d'admin est 1e30 en table 2.
3. **Règles Roblox sur les objets payants au hasard** : vraies chances affichées pour tout ce qui s'achète en Robux (roue payante, caisse exclusive, a511). Les affichages purement visuels (luck par zone, cote « 1 IN 5B ») ne concernent, d'après Cantin, que les colis gagnés en jeu ; mais la chance serveur **vendue** en Robux agit sur ces mêmes colis.
4. **Conversion des profils** : une seule fois, à la bascule, serveurs fermés ; réversible (`EconomyBackup`) ; elle ne touche ni objets ni niveaux.
5. **Classements** : séparés par table (`_E2`), pour ne pas comparer des valeurs d'échelles différentes.
6. **Durée visée** : zone 6 en ~20 h de jeu pour le joueur moyen (1 h 30 par jour, deux sessions), soit ~2 semaines ; Cantin n'a jamais fixé d'autre cible ; il a demandé de **ne pas toucher au début** (27/11). Les temps de zone actuels sont la référence de toute remise à l'échelle.
7. **6 joueurs par serveur** : la zone 6 et la Fortune Tower demandent 2 et 3 joueurs de niveau ; le fourgon V2 est calé sur 3 joueurs.
8. **Téléphone** : une bonne part des joueurs ; boutons ≥ 44 px ; 5 coups/s au plus pour tous (donc pas d'avantage au clic rapide) ; pas de calcul lourd côté client.
9. **Pas de dates imposées** : les dates des docs ne donnent que l'ordre des tâches.
10. **Valeurs** : on ne devine jamais une valeur ; elle se lit dans `Config`. Un banc ne recalcule jamais son attendu avec la formule du jeu (recommandation de l'audit externe du 28/11).

---

## 6. Ce qui va et ce qui ne va pas

### 6.1 Ce qui va

- **Une seule source par nombre** : la table active dans `Config/Economy`, appliquée par-dessus les modules ; les PV, la marche et la vitesse des vigiles se recalculent tout seuls à partir de la Speed et du kit de chaque zone.
- **Bascule réversible** : table 1 ↔ table 2 sans perte, profils convertis dans les deux sens, store DEV séparé.
- **La force est une barrière claire** (vitrine qui tombe ou non dans les 8 s ; zone 6 à deux par construction) et le panneau dit exactement ce qu'il faut.
- **Un rythme mesuré** : depuis a497, la force et la vitesse arrivent ensemble ; les temps de zone sont tenus d'une passe à l'autre (9 min, 41 min, 1 h 51, 6 h 34, 22 h 31).
- **Sorties de jeu en minutes de revenus** (roue, récompenses, quêtes, packs Robux) qui suivent toutes seules l'économie.
- **Grands nombres maîtrisés** : affichage jusqu'à 10³³, classements en logarithme, pertes au-delà de 2^53 sans effet visible.

### 6.2 Ce qui ne va pas, ou risque de ne pas aller

| # | Défaut | Cause | Effet sur le joueur |
| --- | --- | --- | --- |
| D1 | **Raccourcis vers les hautes zones par les lots en objets** | Fourgon V1 (PROD) : top 3 = colis de la zone **suivante** de la meilleure zone (`ArmoredVan.luau:53`) ; seul sur un serveur, on est premier ; 5 fourgons ≈ 2 h 30 → objets de zone 6 sans argent (enquête a514). Fourgon V2 (DEV) : 12 colis de **zone 6** au sol pour quiconque est présent quand des joueurs forts le cassent tôt. Roue « Rare Box » et palier de 60 min : zone suivante chaque jour. J7, coffre de la semaine, (et J2 si L-577) : un Épique tiré au moins **en zone 4** (`UnboxService.luau:1586`) | Un joueur de zone 2-3 reçoit un objet qui vaut 10³ à 10⁵ fois son revenu ; le revenu saute plusieurs zones ; le temps « 20 h » ne tient plus. Aucun simulateur ne le compte. Cantin a mis le fourgon et la roue « en réflexion » (27/11) |
| D2 | **La Speed n'est presque pas une barrière** | Marche en logarithme (×10 de Speed = +5,9 studs/s), arches qui ne bloquent pas, poursuite V2 qui n'attrape jamais au-dessus du panneau, option A qui tient l'écart au panneau ; modèle : à la moitié du panneau, on n'est pas attrapé (`modele-resume.txt`) | Le tapis (le plus gros poste de dépense : 6,9Qa) achète surtout un panneau vert et un classement ; un joueur peut braquer une zone avec 10 à 30 fois moins que la Speed affichée. Le simulateur suppose au contraire que la Speed est exigée |
| D3 | **Variance énorme du poids V2** | Revenu ×1 000 à 10 000 kg (1 sur 500 à ×1, 1 sur 11 à ×125 de chance), moyenne ×11,6 ; un seul objet lourd fait presque tout le revenu | Même joueur moyen : zone 6 entre 12 h et 34 h ; un vol coûte énormément ; la chance achetée (×3 Luck) pèse beaucoup plus (zone 6 en 11 h 32 au lieu de 22 h 31) |
| D4 | **Bouquet d'interrupteurs non décidé pour la V1** | `EconomyBT` = oui, mais `WeightIncomeV2`, `LuckModelV2`, `LuckAdditive`, `ZoneBoxEverywhere`, `ArmoredVanV2` = case vide ; les prix de la table 2 dépendent de `WeightIncomeV2` | Risque de sortir une combinaison jamais jouée (table 2 sans poids V2, ou fourgon V1 avec la table 2) |
| D5 | **Renaissance absente de la V1 si rien ne change** | `RebirthBT = false` ; montants de la table 2 jamais simulés (600T à 280Qa, au-delà de 2^53) ; temps de jeu du tableau de 14/11 (8 h 14 pour la 1re) ; L-545 de côté | Pas de « fin de partie » après la zone 6 à la sortie ; ou une renaissance non calibrée |
| D6 | **Rareté du contenu figée** | `ShelfStepUp = 0,05` : un colis donne presque toujours sa rareté ou moins (99,5 % de Communs pour un colis Commun) ; la chance multiplie des parts minuscules | Clément : « la boîte commune te donne forcément un commun » (L-444 a, toujours ouvert). La « luck » montrée monte jusqu'à des milliards (visuel) sans que l'objet change : écart entre la promesse et le résultat |
| D7 | **Affichage de chance et de cotes sans lien avec le tirage** | `UnboxHitLuck` et `ZoneLuckScale` sont purement visuels (cote zone 6 affichée « 1 IN 5B–500B » ; la vraie est de l'ordre de 1 sur 10² à 10⁵) | Lisibilité trompeuse ; question de conformité si de la chance vendue en Robux agit sur les mêmes colis (D-question 9.3) |
| D8 | **Outils de simulation pas à jour** | Le dépôt n'a que la passe 4 d'a479 (`bt.sh`) et la proposition v2 (6,5 s / 108 786 611 PV) ; les versions a497 et a513 sont hors dépôt ; aucun événement, lot, vol ni poursuite simulés | Chaque nouveau réglage (21 armes, v5.2, zones ×2,27) se fera sans outil fiable |
| D9 | **Valeurs « V0 proposé » jamais confirmées** | Dans `src/shared/Config` : **786 lignes « V0 proposé »**, 1 791 lignes qui mentionnent « V0 », 78 lignes « à confirmer / à valider / à régler / à resimuler / à revoir ». Les plus économiques : tables de raretés par zone (`Rarities.luau:269-273`), prix des armes et auras (`Tools.luau:64-68`, `Cosmetics.luau:92-98`), tapis et présentoirs (`Upgrades.luau:50-72`), renaissances (`Rebirths.luau:18-22`, « tout le tableau est V0 »), arbre (62 lignes V0), roue (21), quêtes (23), fourgon (37), camion (69), Fortune Tower (17), `ShelfStepUp`, `LuckBoost` (« en attente de la validation de Clément », `ShelfOpen.luau:87-89`), marche (`Balance.luau:79-80`) | Les « V0 » sont la règle, pas l'exception : peu de valeurs ont été choisies par un humain qui a joué |
| D10 | **Commentaires périmés** | `Balance.luau:119` (PV « 27, 272, 3 264, 40 795, 543 933 », anciens kits) ; `Offline.luau:104-108` (« table 2 = 1 tant que Clément n'a pas répondu ») ; `ShopGrowth.luau:89` (« 140K ») ; `Economy.luau:265` (« ×9 en moyenne ») ; `Rebirths.luau:129-217` (temps de jeu) ; `FortuneTower.luau:36` (« 108.8M ») | Erreurs de lecture pour qui reprend l'équilibrage |
| D11 | **Kits et marche de la zone 6 hors suite** | Zone 6 repoussée à 30T : marche 49,4 au lieu de 46 ; le kit (12Qa) dépasse 2^53 ; les kits nomment des auras retirées de la boutique (Spark, Flame, Lightning, Plasma, Royal) | Le panneau parle d'auras que le joueur ne voit pas dans la boutique (même multiplicateur que leurs remplaçantes) |
| D12 | **Contenu à venir sans valeurs** | 14 armes (L-579), catalogue v5.2 (L-559), zones ×2,27 (L-576), J5 arme (L-577) | Toute l'échelle de force, les repères de la conversion des profils et les temps de trajet vont bouger |
| D13 | **Zone 1 et poursuite** | Option A : vigile de zone 1 = porteur à Speed 0 (28,8) : personne n'est jamais rattrapé en ligne droite ; PROD V2 : Speed ≥ 10 suffit | Pas de tension de poursuite au début ; le tuto ne l'apprend pas |
| D14 | **Hors ligne sans plafond par jour** | Chaque retour paie une absence complète | Deux sessions par jour = deux absences ; le hors ligne paie jusqu'à 25 % des niveaux 19-25 du tapis d'un coup |
| D15 | **Testé par des bancs, très peu joué** | Les bancs vérifient les nombres ; les tests humains de rythme (T-242 : « 6 à 8 h pour la zone 6 », cible d'avant la table 2), de prix (T-241), de zone 6 à deux (T-052, T-499), d'économie B/T (T-365), de hors ligne (T-371) sont encore ouverts | Aucune durée de zone n'a été mesurée sur un vrai joueur |

---

## 7. Comment l'équilibrage est vérifié aujourd'hui

### 7.1 Les bancs (tests hors Studio, en Luau, sur les vraies sources)

Lancés par `tools/ironix/bancs/lanceur/bancs.sh` (plan, reçu par lancement, verdicts ; dernière suite complète sur `main` : 377 scénarios verts le 29/11, dossier `.lancements-bancs/20261128-235349-a705fc10`). Les sources des bancs sont dans les dossiers de session des agents (hors dépôt) ; `tools/ironix/bancs/notes/` en garde une partie.

| Banc | Ce qu'il vérifie |
| --- | --- |
| a25 | Prix de l'étage et des places (`ShopGrowth.Floor2`), ligne protégée |
| a134 | Rééquilibrage v2 : dégâts, marche, tapis, PV, casse seul et à deux, plafond de coups, potions, portes, camion, tour, et la proposition v2 champ par champ |
| a198 | Vitesse réelle ×2 (`RealSpeedScale`) et zone 1 à 15 PV, à k = 2 et à k = 1 |
| a226 | Marche des dégâts 1, 10, 300, 10K, 320K, 2M, prix des kits, zone 6 (seul 14,3 s, potion 8,3 s, à deux 5,8 s) ; réécrit le 28/11 pour la vitrine à 6 s |
| a262 | Raretés par zone, vraies parts des objets (repères de Cantin), `ShelfStepUp` |
| a486 | Économie B/T : la table 1 vaut les nombres des modules, table 2 appliquée, conversion des profils (aller-retour), classements en log, chance R2, grands nombres (R0-R8 : 2^53, ulp, relecture, affichage) |
| a490 | Hors ligne 50 % et prix du tapis 19-25 |
| a497 | Règle ×25 / ×10, raretés des zones 1-2 du v3, catalogue v3, revenus d'exemple |
| a513 | Poids V2 (paliers, chance progressive, prix de la table 2 bis) et chance additive ; 79 vérifications |
| a515 | Hors ligne 2 h et nœuds de l'arbre |
| a516 | Fourgon V2 : paliers, seuils fixes, fuite à 150 s, 12 colis, chance ≥ ×3 |
| a528a | Poids au-delà de 10 000 kg (étiquettes, plafond visuel, format K/M/B) |

**Règle de l'audit externe (28/11)** : un banc ne recalcule jamais son attendu avec la formule du jeu ; il sépare la valeur validée, la propriété de jeu et le bon branchement (a226 et a198 réécrits ainsi). **Limite** : un banc prouve que le code applique les nombres, jamais que les nombres sont bons.

### 7.2 Les tests humains ouverts sur l'économie (liaison, section « Tests à faire »)

Les plus importants : **T-052** et **T-499** (zone 6 à deux, impossible seul) ; **T-241** (prix ressentis zones 2-4) ; **T-242** (rythme ; sa cible « 6 à 8 h » est celle de la table 1) ; **T-243** (prix de l'arbre) ; **T-365** (économie B/T et chance R2 sur un profil DEV neuf) ; **T-371** (hors ligne 50 %, 2 h) ; **T-376** (jeu TEST, nouveautés de la table 2) ; **T-377** ($/s juste à la sécurisation) ; **T-284**, **T-316**, **T-397**, **T-445**, **T-465**, **T-475** (fourgon) ; **T-494** (colis « ZONE N ») ; **T-495** (luck par zone) ; **T-498** (tapis sans bonus au clic) ; **T-509** (renaissance L-545) ; **T-293** (télémétrie). 408 tests ouverts en tout, dont environ 90 citent prix, revenu, poids, hors ligne, renaissance, fourgon ou zone.

### 7.3 La télémétrie

`src/shared/Config/Telemetry.luau` : événements d'économie Roblox (`AnalyticsService`) : sources (revenus encaissés, hors ligne, dons, récompenses…) et dépenses (outils, auras, tapis, présentoirs, arbre, renaissances), agrégés par joueur. `src/shared/Config/Funnels.luau` : 7 entonnoirs, dont **Progression** (zones 1 à 6 atteintes) et **FirstSteps** (arrivée, tapis, 1re vitrine, 1er vol, 1re exposition, 1er encaissement, 1re amélioration). Non vérifié : que Roblox accepte des montants au-delà de 10¹⁸ (note a479, 6.3).

---

## 8. Ce que j'améliorerais, du plus simple au plus ambitieux

Tout ce qui change une sensation ou une valeur est **à arbitrer par Cantin**.

1. **Décider le bouquet V1 en une fois** : `EconomyBT` + `WeightIncomeV2` + `LuckModelV2` + `LuckAdditive` + `ZoneBoxEverywhere` + fourgon (V2 ou plafonné), soit exactement ce que le DEV joue depuis le 27/11. *Effet* : on sort ce qui a été testé. *Risque* : aucun. *À mesurer* : rien de plus. **À arbitrer par Cantin.**
2. **Remettre l'outil de simulation à jour dans le dépôt** (simulateur d'a497/a513 sur la vraie table active, plus fourgon, camion, roue, récompenses et Épique en zone 4). *Effet* : chaque réglage futur se chiffre. *Risque* : faible (outil). *À mesurer* : écart avec les entonnoirs réels après la sortie.
3. **Corriger les commentaires périmés** (D10). Aucun risque.
4. **Plafonner les lots en objets à la meilleure zone déjà braquée** (fourgon V1 top 3, roue, palier de 60 min, J2/J7, coffre) : la règle `ArmoredVanZoneCap` déjà proposée, ou « zone suivante une fois par jour ». *Effet* : le rythme de 20 h redevient vrai. *Risque* : lots moins excitants. *À mesurer* : temps des entonnoirs Progression avec et sans. **À arbitrer par Cantin.**
5. **Recaler les colis « Épique ou mieux »** sur la zone du joueur (un Épique de la meilleure zone où il en existe, ou une caisse « meilleure rareté de ta zone ») au lieu de la zone 4 d'office. **À arbitrer par Cantin.**
6. **Rendre la Speed lisible et utile** : soit afficher clairement « au-dessus du panneau, le vigile ne te rattrape pas » (option A) et accepter une Speed « confort », soit relier une vraie barrière à la Speed (vigile qui rattrape sous X % du panneau, ou bonus de revenu/chance lié à la Speed), à revoir avec les zones ×2,27. *Risque* : sensation de poursuite. *À mesurer* : taux de captures par zone, Speed des joueurs à l'entrée. **À arbitrer par Cantin.**
7. **Donner une vraie montée de rareté** (L-444 a) : `ShelfStepUp` 0,05 → 0,2 à 0,3, ou une table « autour de la caisse » ; combiné au catalogue v5.2 (deux raretés par zone), ce serait simple : la rareté haute de la zone à 10-25 % selon la chance. Puis relier la luck affichée à quelque chose de réel. *Risque* : revenus plus forts (à compenser par les prix). **À arbitrer par Cantin.**
8. **Réduire la variance du poids V2** sans perdre le « ×1 000 » : 10 000 kg à 1 sur 2 000, ou exposant 0,8, ou plafond de la chance sur les paliers lourds. *Effet* : une durée de zone 6 plus régulière ; un vol moins dévastateur. **À arbitrer par Cantin.**
9. **Calibrer les 21 armes** : garder la marche de force par zone (1, 10, 300, 10K, 320K, 2M) et placer les nouvelles armes en paliers intermédiaires (≈ ×1,5 à ×3 l'une de l'autre dans une zone), prix fixés par la règle d'a497 (« la force arrive avec la vitesse ») ; garder les 6 armes payantes actuelles comme repères de la conversion des profils, ou réécrire `EconomyProfile` pour une liste figée. **À arbitrer par Cantin** (valeurs).
10. **Renaissance de la table 2** : simuler, puis choisir entre la règle actuelle et L-545 (« seul l'argent part », qui demande des montants beaucoup plus hauts ou un bonus plus faible), et ramener les montants sous 2^53 en remontant le revenu de référence ou en exprimant les coûts en « heures de revenu ». **À arbitrer par Cantin.**
11. **Ramener toute l'économie sous 2^53** (option ambitieuse) : diviser la table 2 par une constante (par exemple 10³) ou réduire le ×10 par zone. *Effet* : pas de perte même théorique, nombres plus lisibles. *Risque* : refaire tous les bancs ; Cantin a voulu « des nombres beaucoup plus grands ». **À arbitrer par Cantin.**
12. **Re-simuler avec les zones ×2,27** (L-576) et la poursuite option A : le temps d'un braquage et le rôle de la Speed changent ; refixer la durée visée par zone.

---

## 9. Questions ouvertes

### 9.1 Pour l'IA conseillère

1. Pour un « Steal a … » à 6 joueurs, quelle durée jusqu'à la « dernière zone » marche le mieux (20 h actuelles, plus court avec renaissances, plus long) ? Quelle part du temps doit être du tapis (attente) et quelle part du braquage ?
2. Faut-il une barrière de Speed réelle, ou la Speed peut-elle rester une stat de confort et de prestige ?
3. Comment garder l'excitation des gros tirages (poids ×1 000, Secret à 24T $/s) sans que la durée de progression varie du simple au triple ?
4. Les lots en objets d'une zone supérieure (fourgon, roue, coffre) : bonne idée de rattrapage ou raccourci à fermer ?
5. Quelle forme pour la renaissance dans ce genre : remise à zéro large (aujourd'hui) ou « seul l'argent part » (L-545) ?
6. 21 armes : faut-il des paliers de force visibles par zone (plusieurs armes par zone) ou garder une arme « clé » par zone et des armes de confort ?
7. Les affichages de chance « purement visuels » (luck ×1T, cote 1 sur 500B) : bons pour l'engagement, ou risqués pour la confiance ?

### 9.2 Pour Cantin

1. Le bouquet V1 : `WeightIncomeV2`, `LuckModelV2`, `LuckAdditive`, `ZoneBoxEverywhere`, `ArmoredVanV2` sortent-ils avec `EconomyBT` ? (V0 proposée : oui, tous, comme le DEV.)
2. Le catalogue de la V1 est-il le v3 (décision du 29/11) ou le v5.2 (validé par Clément le 29/11, pas codé) ?
3. Fourgon et roue « +1 zone » : on plafonne avant la sortie ? (V0 : plafonner à la meilleure zone braquée.)
4. Renaissance en V1 : oui (avec quelle règle et quels montants) ou non ?
5. La Speed : barrière réelle ou confort ? (Lié à l'option A et aux zones plus longues.)
6. La cible de durée reste-t-elle « zone 6 en ~20 h » avec des zones 2,27 fois plus longues ?
7. Les montants au-delà de 2^53 (kit de zone 6, renaissances) : acceptés tels quels ?
8. La chance serveur vendue en Robux agit-elle aussi sur les colis dont la cote affichée est « visuelle » ? (Question de conformité avec les règles de Roblox.)
9. J2 Épique et J5 « grosse arme » (L-577) : un nouveau joueur en zone 2 recevrait un objet de zone 4 et une arme de zone 5 : est-ce voulu ?

---

## 10. Résumé d'une page

**L'économie aujourd'hui.** Un joueur monte deux stats : la **Speed** (tapis à gain ×2 par niveau, bulles, trails) qui donne une marche logarithmique, et la **Strength** (arme × aura) qui doit casser la vitrine d'un magasin PNJ en 8 s, régénération de 3 %/s comprise. Chaque zone fixe sa Speed conseillée et son kit ; les PV en découlent : un joueur au kit casse en 6,5 s, la zone 6 demande deux joueurs (101 694 915 PV, 6 s à deux). Un braquage donne un colis : rareté par zone, chance ×1 à ×10, rareté de l'objet tirée dans la table de la caisse, poids de 1 à 10 000 kg, mutation. L'objet exposé rapporte des $/s (rareté × zone × rang × poids × mutation × bonus), y compris hors ligne. On dépense dans le tapis (le plus gros poste), les présentoirs, les armes et auras, l'arbre et la renaissance. Deux économies coexistent : la **table 1** en PROD (revenus de 1 à 150K $/s, zone 6 à Speed 3B, ~7 h) et la **table 2** « B/T » en DEV (revenus ×25 par rareté et ×10 par zone, jusqu'à 24T $/s ; zone 6 à 30T ; ~22 h 30 pour le joueur moyen avec le poids V2 ×1 000 et des prix remis à l'échelle). **La V1 sortira la table 2 et le catalogue v3** (décision de Cantin du 29/11) ; les profils sont convertis au chargement, dans les deux sens.

**Les 5 plus gros problèmes.**
1. **Les lots en objets court-circuitent la progression** : fourgon (top 3 = zone suivante, ou 12 colis de zone 6 pour tous en V2), roue et palier de 60 min (zone suivante), caisse Épique tirée au moins en zone 4. Un joueur peut sauter plusieurs zones de revenu ; aucun simulateur ne le compte.
2. **La Speed n'est presque pas une barrière** : marche en logarithme, arches ouvertes, vigile qui ne rattrape pas au-dessus du panneau ; à la moitié de la Speed conseillée on n'est pas attrapé. Le tapis, premier poste de dépense, achète surtout un panneau vert.
3. **Le poids V2 rend la durée très aléatoire** (moyenne ×11,6, 10 000 kg = ×1 000 à 1 sur 500) : la zone 6 va de 12 h à 34 h pour le même joueur, et un vol peut tout emporter.
4. **La V1 n'est pas encore un ensemble cohérent** : interrupteurs liés non décidés (poids V2, chance R2, fourgon), renaissance coupée par la table 2 et jamais simulée, catalogue v5.2 et 21 armes validés sans valeurs, zones ×2,27 à venir, montants au-delà de 2^53.
5. **On vérifie les nombres, pas le jeu** : les bancs prouvent que le code applique la Config ; l'outil de simulation du dépôt est périmé (proposition v2 à 6,5 s, passe 4 d'a479) ; 786 lignes « V0 proposé » ; aucune durée de zone mesurée sur un vrai joueur.

**Les 3 pistes les plus prometteuses.**
1. **Figer le bouquet V1 tel que le DEV le joue** et **plafonner les lots en objets à la meilleure zone braquée** (fourgon, roue, coffre, caisse Épique) : le rythme de ~20 h redevient réel, sans toucher aux prix.
2. **Remettre un simulateur à jour dans le dépôt**, qui lise la table active et compte événements, lots et vols, puis l'utiliser pour calibrer les 21 armes, le catalogue v5.2, la renaissance et les zones plus longues, en gardant les temps de zone actuels comme référence.
3. **Clarifier le rôle de la Speed et de la chance** : soit une vraie barrière ou un vrai bonus lié à la Speed, soit l'assumer comme stat de prestige ; et donner une vraie montée de rareté aux colis (deux raretés par zone, `ShelfStepUp` relevé) pour que la luck affichée corresponde à quelque chose, avec une variance du poids un peu réduite.
