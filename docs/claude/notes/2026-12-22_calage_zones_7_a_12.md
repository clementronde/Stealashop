# Calage des zones 7 à 12 (réponse à L-978 et L-990)

Étude du 22/12, base `a51521b2`. **Rien n'est changé dans `src/`** : tout ce qui suit est une proposition.
Outil : `bash tools/ironix/equilibrage/sim-v1/etudes/zones712-2212/lance.sh` (vrais modules de `Config`, zones 8 à 12 ajoutées en mémoire).

**Changé par Cantin le 22/12 au soir** : pas de bonus ×3 par zone braquée ; les nouveaux tapis donnent cette Speed à sa place. Ce qui parle du ×3 plus bas est dépassé ; les tapis 26 et suivants sont recalculés dans le lot des zones 8 à 12.

**En bref**
- Les trois leviers de Speed suffisent, et le bonus ×3 est indispensable : sans lui, la zone 10 passe de 36 h à 105 h.
- Un joueur quitte la zone 6 avec **27 T $/s** (médiane), pas 3 T $/s : les prix du plan sont trop bas à partir de la zone 7.
- Le « Secret de zone » est faisable dès la zone 7, sans migration de sauvegarde.
- `BestHeistZone` n'est pas remis à zéro par la renaissance.
- Valeurs calées : zone 12 à **47 h 52** de jeu actif (cible : 45 à 48 h).
- Problème trouvé : avec le code d'aujourd'hui, un joueur **seul** équipé du kit conseillé ne casse aucune vitrine à partir de la zone 6.

## 1. Réponses aux 4 questions

### 1.1 Les trois leviers de Speed : d'accord, avec deux précisions

Ensemble, un niveau de tapis (×2), un trail (×1,6) et le bonus de zone braquée (×3) donnent environ ×10 par zone.

| Essai au simulateur, valeurs calées | Zone 7 | Zone 10 | Zone 12 |
| --- | --- | --- | --- |
| Avec les trois leviers | 23 h 11 | 36 h 03 | 47 h 52 |
| Sans le bonus ×3 | 25 h 54 | 105 h | jamais (400 h jouées) |

- **La zone 7 telle qu'elle est codée n'est pas atteignable** : 3,2 Qa de Speed (`src/shared/Config/Zones.luau:262-275`), sans niveau de tapis, trail ni bonus nouveaux. 0 partie sur 31 y arrive en 400 h. Il ne faut pas l'allumer avant le calage.
- **Tapis** : le niveau max est 24 (`src/shared/Config/Economy.luau:237`), affiché 25. Un modèle de tapis change tous les 2 niveaux (`src/shared/Config/Upgrades.luau:109`) : un nouveau tapis **par** niveau, de 26 à 31, demande une autre règle.
- **Bonus ×3** : l'accroche existe (`src/server/Services/TrainingService.luau:834`, déjà enveloppée par les boosts ×2). Il se multiplie avec les gamepasses de Speed.

### 1.2 Revenu en fin de zone 6 : 27 T $/s, pas 3 T $/s

Joueur moyen, 101 parties, Luck du jeu avec 3 réussites de crochetage sur 4. Premier braquage de la zone 6 à 19 h 31 (médiane), et non 22 h 30.

| Moment | P10 | 1er quart | **Médiane** | 3e quart | P90 |
| --- | --- | --- | --- | --- | --- |
| Entrée en zone 6 | 340 B | 400 B | **578 B** | 828 B | 2 T |
| + 1 h | 1,8 T | 2,8 T | **4,6 T** | 8,6 T | 20,2 T |
| + 2 h | 4,1 T | 6,6 T | **10 T** | 19,5 T | 39,8 T |
| + 3 h | 8,4 T | 11,8 T | **19,1 T** | 38,1 T | 85 T |
| + 6 h | 17,4 T | 25,9 T | **40 T** | 92,4 T | 147 T |
| **Départ pour la zone 7** (3 h 40 après, valeurs calées) | – | 15,3 T | **27 T** | 47,3 T | – |

- Les 3 T $/s du plan correspondent à moins d'une heure de zone 6.
- L'écart entre joueurs est grand : un facteur 3 entre le 1er et le 3e quart, un facteur 10 entre P10 et P90 à + 3 h.
- Un crochetage toujours raté donne 13,1 T à + 3 h, toujours réussi 21,6 T. La conclusion ne change pas.

**Effet sur le plan** : ses prix ne pèsent que 1 à 13 % des gains de l'étape. L'argent ne compte donc plus. La zone 12 tombe bien à 48 h 43, mais mal répartie : 2 h 30 à 4 h 30 par zone, puis 13 h pour la dernière.

### 1.3 « Secret de zone » : oui, dès la zone 7

Aujourd'hui, le renard est rangé avec les Secrets « toutes zones ». Zone 7 allumée, il sortirait aussi en zone 6 (48 % des Secrets) et les Toilettes en or en zone 7 (52 %). Il rapporterait 26,9 T $/s, comme un objet de zone 6.

Prototype essayé sur les vrais modules (`MODE=secret`, 100 000 tirages par zone) :

| | Avant | Après |
| --- | --- | --- |
| Secret tiré en zone 6 | Toilettes 52 %, renard 48 % | Toilettes 100 % |
| Secret tiré en zone 7 | Toilettes 52 %, renard 48 % | Renard 100 % |
| Revenu du renard | 26,9 T $/s | **244 T $/s** |
| Cote affichée du renard | 1 in 7,600 | 1 in 240 |
| Cote affichée des Toilettes | 1 in 6,900 | 1 in 3,600 (celle du jeu sans la zone 7) |

**Changement exact**

| Fichier | Changement |
| --- | --- |
| `src/shared/Config/Items.luau:126` | Ajouter `Secret` et `Divine` à `ZONE_RARITIES` |
| `Items.luau:1100-1115, 1222` | Ranger le renard dans `JAPAN_V3`, plus dans `SECRETS` |
| `Items.luau:1329` | Permettre une zone sans Secret à elle (la zone 6) |
| `Items.luau:1431` (`pick`) | Chercher d'abord dans la zone, puis dans « toutes zones » |
| `src/shared/ItemOdds.luau:54` et `src/shared/ChanceDetails.luau:430` (`poolOf`) | Même règle, sinon les cotes affichées seraient fausses |
| `src/shared/Config/Index.luau:204` (`IsZoneComplete`) | Ne pas exiger le gros lot |

**Effets**
- **Revenu** : rien à coder, `src/shared/Config/Formulas.luau:76` prend déjà la zone de l'objet quand il en a une.
- **Index** : le renard passe dans l'onglet de la zone 7 (12 objets) et quitte les Secrets ; le total reste à 85. Sans la dernière ligne du tableau, compléter la zone demanderait un objet à 0,465 %. V0 : zone complète à 11 sur 11, gros lot montré en plus.
- **Cotes affichées et conformité** : justes si `ItemOdds` et `ChanceDetails` changent dans le même commit que `pick`. Un banc doit comparer le tirage et l'affichage.
- **Mutations** : aucun effet, elles ne dépendent pas de la zone.
- **Statues** : aucun effet, elles montrent l'avatar du n° 1 (`src/server/Services/LeaderboardStatueService.luau`).
- **Sauvegardes** : aucune migration, le profil garde l'ItemId et le revenu est recalculé. En PROD, personne n'a le renard. En DEV, ceux qui existent passent de 26,9 à 244 T $/s.

### 1.4 `BestHeistZone` et la renaissance : le record reste

- `src/server/Services/RebirthService.luau` lit le champ (l. 196 et 537) et ne l'écrit jamais. Ni `commit` (l. 358) ni `commitKeepAll` (l. 439) n'y touchent.
- Il ne monte qu'en rapportant un objet d'un magasin PNJ (`src/server/Services/UnboxService.luau:660-685`). Il est initialisé une seule fois pour les anciens profils (`src/server/Services/RewardService.luau:1316-1353`).
- Le bonus ×3 peut donc lire ce champ sans nouvelle donnée : ×3 puissance (record − 5) dès la zone 6.
- **À savoir** : le jour de l'allumage, tous ceux qui ont déjà braqué la zone 6 reçoivent ×3. Pour un ancien profil, le record vient parfois d'une preuve indirecte (zone atteinte). Un reset admin complet l'effacerait.

## 2. Tableau calé, zones 7 à 12

Joueur moyen, 101 parties. Toutes les valeurs sont des V0. Les objets rapportent la base de la rareté ×10 par zone ; le poids, la mutation et le rang s'y ajoutent.

**Vitesse et prix**

| Zone | Speed du panneau | Marche réelle (studs/s) | Tapis | Trail | Arme du kit (avec l'aura Royal) |
| --- | --- | --- | --- | --- | --- |
| 7 Japon | **120 T** | 143 | niv. 26 : 13 Qa | ×40 : 20 Qa | Magma Hammer, 200K : 90 Qa (inchangé) |
| 8 Animalerie | **800 T** | 150 | niv. 27 : 2,5 Qi | ×64 : 3,5 Qi | nouvelle, 800K : 6 Qi |
| 9 Viking | **6 Qa** | 157 | niv. 28 : 75 Qi | ×100 : 110 Qi | nouvelle, 3,2M : 200 Qi |
| 10 Égypte | **60 Qa** | 166 | niv. 29 : 850 Qi | ×160 : 1,3 Sx | nouvelle, 12,8M : 2 Sx |
| 11 Chevalier | **900 Qa** | 175 | niv. 30 : 8,5 Sx | ×250 : 13 Sx | nouvelle, 51,2M : 20 Sx |
| 12 Atlantide | **8 Qi** | 183 | niv. 31 : 90 Sx | ×400 : 140 Sx | nouvelle, 204,8M : 225 Sx |

**Revenu de base par rareté ($/s)**

| Zone | Épique | Légendaire | Mythique | Gros lot |
| --- | --- | --- | --- | --- |
| 7 | 15,6 B | 391 B | 9,77 T | Secret 244 T |
| 8 | 156 B | 3,91 T | 97,7 T | Secret 2,44 Qa |
| 9 | 1,56 T | 39,1 T | 977 T | Secret 24,4 Qa |
| 10 | 15,6 T | 391 T | 9,77 Qa | Secret 244 Qa |
| 11 | 156 T | 3,91 Qa | 97,7 Qa | Secret 2,44 Qi |
| 12 | 1,56 Qa | 39,1 Qa | 977 Qa | Divin 610 Qi |

**Temps de jeu actif jusqu'au premier braquage**

| Zone | Médiane | P10 à P90 | Étape | Revenu à l'entrée (1er à 3e quart) | Plus long creux de l'étape (médiane, P90) |
| --- | --- | --- | --- | --- | --- |
| 6 (actuelle) | 19 h 31 | 15 h 01 à 24 h 05 | 13 h 29 | 522 B (376 B à 782 B) | 2 h 56, 4 h 00 |
| 7 | **23 h 11** | 19 h 21 à 27 h 47 | 3 h 40 | 27 T (15,3 T à 47,3 T) | 1 h 25, 2 h 29 |
| 8 | **26 h 36** | 22 h 12 à 31 h 21 | 3 h 18 | 3,4 Qa (2 à 7,7 Qa) | 1 h 09, 1 h 55 |
| 9 | **31 h 01** | 26 h 21 à 35 h 21 | 4 h 33 | 62,9 Qa (41,9 à 108 Qa) | 1 h 33, 2 h 17 |
| 10 | **36 h 03** | 31 h 11 à 40 h 33 | 5 h 20 | 657 Qa (392 Qa à 1,4 Qi) | 1 h 51, 2 h 35 |
| 11 | **41 h 17** | 36 h 11 à 45 h 42 | 5 h 26 | 6,6 Qi (3,9 à 9,9 Qi) | 1 h 45, 3 h 00 |
| 12 | **47 h 52** | 42 h 42 à 52 h 33 | 6 h 40 | 72,3 Qi (46 à 148 Qi) | 3 h 03, 4 h 49 |

Un creux est le temps sans achat important, ni première d'un objet, ni revenu en hausse de 25 %, ni zone ouverte. Par partie, le plus long creux des zones 7 à 12 a une médiane de **3 h 07** (P90 4 h 49). C'est le niveau de la zone 6 d'aujourd'hui, et il tombe surtout avant la zone 12.

**Solidité du calage** (zone 12, médiane)

| Hypothèse changée | Zone 7 | Zone 12 |
| --- | --- | --- |
| Crochetage toujours raté | 25 h 21 | 51 h 12 |
| Trajets réels aussi dans les zones 1 à 6 | 26 h 51 | 51 h 22 |
| Le joueur achète l'arme avant le tapis et le trail | 23 h 41 | 50 h 12 |
| Vitrines à deux, partenaire toujours là | 23 h 11 | 47 h 42 |
| **Joueur débutant** | 37 h 13 | **84 h 14** |
| Une zone toutes les 7 h de jeu, la zone 7 ouvrant à 30 h | 30 h (à l'ouverture) | 65 h (à l'ouverture) |

- Avec les trajets réels partout, le total dépasse la cible de 3 h 30 ; tout ce retard se prend avant la zone 7.
- À 7 h de jeu par semaine, le joueur moyen est prêt avant chaque sortie du samedi.

### Ce que le simulateur ne modélise pas
- La poursuite : capture, chute, objet perdu. Le temps réel sera donc plus long.
- Les autres sources de revenu et de Speed : camion, fourgon, tour, roue, récompenses, quêtes, Index, renaissance, vol entre joueurs, boosts et gamepasses. Le temps réel sera donc plus court.
- L'absence de partenaire quand il en faut un, et un joueur qui part avant d'avoir la Speed du panneau.
- Les trajets réels des zones 1 à 6 dans le calage principal (ligne à part ci-dessus).

### Limites vérifiées

| Limite | Résultat |
| --- | --- |
| Nombres au-delà de 2^53 (9 Qa) | La Speed les dépasse dès la zone 10, l'argent bien avant. Le double garde 16 chiffres et les petits restes sont conservés (`StatsService.luau:119`, `DataService.luau:140`). Rien à changer. |
| Affichage | Testé jusqu'à 900 Dc (`src/shared/Format.luau`). Le plus haut total de l'étude est de l'ordre du Sp. Au-delà de 1e36 : notation scientifique. |
| Plafond de marche | 196 studs/s, atteint à 282 Qi de Speed. La zone 12 est à 183. **Une zone 13 à ×10 y serait presque.** |
| Antitriche | Il suit la vitesse donnée par le serveur : rien à changer jusqu'à la zone 12 (lu, pas joué). |
| Classements (OrderedDataStore) | Speed et revenu rangés en logarithme : 1,9e14 pour 8 Qi, 3,6e14 au plus, sous 2^53 (`src/shared/Config/Leaderboard.luau:38`). Même codage par semaine. |

## 3. Zone 9 : les 7 objets publiés

ItemId, noms et raretés de Clément confirmés comme V0, dossier `ReplicatedStorage/Assets/Items/Zone_9`. Il peut poser : les modèles inconnus du catalogue ne sont pas lus tant que la zone 9 n'est pas codée. Le ContractChecker peut les signaler d'ici là.

L'ordre dans la rareté donne +10 % de revenu par rang. La revente est la règle du jeu, 120 × le revenu (`src/shared/Config/Pawn.luau:14`). Valeurs sans poids ni mutation.

| ItemId | Nom | Rareté | Rang | Revenu | Revente |
| --- | --- | --- | --- | --- | --- |
| `Z9_ChopeDHydromel` | Mead Tankard | Épique | 1 | 1,56 T $/s | 188 T |
| `Z9_CorneABoire` | Drinking Horn | Épique | 2 | 1,72 T $/s | 206 T |
| `Z9_PierreRunique` | Rune Stone | Épique | 3 | 1,89 T $/s | 227 T |
| `Z9_BouclierRond` | Round Shield | Épique | 4 | 2,08 T $/s | 250 T |
| `Z9_CasqueViking` | Viking Helmet | Légendaire | 1 | 39,1 T $/s | 4,69 Qa |
| `Z9_Hache` | Bearded Axe | Légendaire | 2 | 43,0 T $/s | 5,16 Qa |
| `Z9_Drakkar` | Longship | Mythique | 1 | 977 T $/s | 117 Qa |

**Il manque 5 objets sur les 12 du plan** : Corbeau d'Odin et Serpent de mer (Légendaires), Loup géant et Valkyrie (Mythiques, la Valkyrie n'est pas publiée), Marteau de Thor (Secret). Le code refuse une zone de moins de 8 objets (`Items.luau:933`), et la zone 9 a besoin d'un Secret.

## 4. Ce qu'il faudra coder

Effort : S = quelques lignes et un banc ; M = plusieurs fichiers ; L = plusieurs systèmes, relecture indépendante.

**Une seule fois, avant la zone 7**

| Ordre | Travail | Effort |
| --- | --- | --- |
| 1 | Secret de zone (1.3), avec banc tirage contre cotes affichées | M |
| 2 | Bonus ×3 de zone braquée, et son texte sur le bandeau | M |
| 3 | Tapis, trail et Speed de la zone 7 ; règle « un modèle de tapis par niveau » à partir de 26 | M |
| 4 | Vitrines cassables seul dès la zone 7 (si Cantin dit oui) : `Zones.luau:278, 348` **et** `AdvicePanel.luau:70` | S |
| 5 | Seuil des annonces : il vaut un Mythique de zone 6 (977 B $/s, `src/shared/Config/Announce.luau:144-151`). Dès la zone 8 un Légendaire, dès la zone 9 un Épique serait annoncé à tous les serveurs. V0 : le Mythique de la dernière zone ouverte | S |

**Une seule fois, avant la zone 8** (effort M) : le code connaît une zone 7, pas davantage.
- Un interrupteur par zone au lieu de `Zone7` seul (`Rarities.luau:50, 294`, `Zones.luau:262`).
- `src/shared/BoxModel.luau` : caisses par zone et compte bloqué à 7.
- `src/shared/Net/Definitions.luau`, fin du fichier : zone 7 au plus dans `RevealPick`, `RevealStarted` et `Disguise`.
- `Index.luau:140-150` : une récompense par zone, sinon le jeu ne charge pas.
- `src/client/Controllers/IndexController.luau:2151-2158` : couleurs d'en-tête données pour 6 zones (couleurs à demander à Clément).

**Par zone**

| Zone | Travail propre | Effort |
| --- | --- | --- |
| 7 | Allumer avec les valeurs calées ; objets déjà au catalogue | S |
| 8, 9, 11 | Catalogue de 12 objets, cotes, Speed, kit, tapis, trail, arme, récompense d'Index | M chacune |
| 10 | Comme les autres, plus `Items.luau:1262` : il lit 3 caractères et refuse `Z10_` (trouvé par l'étude) | M |
| 12 | Premier Divin : tirage, cotes, Index, annonces, ouverture. Exclure aussi `Divine` des colis « zone suivante » (`Rewards.luau:225`, `WeeklyLeaderboard.luau:81-82`, `ArmoredVan.luau:76` ; `FortuneTower.luau:118` le fait déjà), sinon ils le donnent à **10 %** et plus | L |

**À garder en tête** : la renaissance est éteinte. Ses 10 prix (250 Qa à 300 Qi) seraient tous payables avant la fin de la zone 9 : à recaler si on la rallume.

## 5. À trancher par Cantin

1. **Bonus ×3 de Speed par zone braquée, dès la zone 6, gardé à vie même après une renaissance ?** Recommandé : oui. Sans lui, les zones 10 à 12 ne sont pas atteignables avec ces valeurs.
2. **Vitrines des zones 7 à 12 cassables seul ?** Aujourd'hui, la règle « à deux » de la zone 6 s'applique à toutes les suivantes. Seul au kit, il faut 14,6 s et la police referme à 8 s : impossible. Recommandé : seul dès la zone 7 (6,4 s au kit), et la zone 6 ne change pas.
3. **Armes : 5 nouvelles (zones 8 à 12), chacune ×4 ?** Recommandé : oui, et la Chainsaw (23 Qa) et le Magma Hammer (90 Qa) gardent leurs prix et leur puissance. Le plan de Clément les réutilise pour les zones 7 et 8 avec 4 armes neuves, mais ils sont trop proches (140K et 200K) pour faire ×4 : il faudrait les renforcer, ce qui rendrait la zone 6 trop facile. Coût : un modèle d'arme de plus pour Clément.
