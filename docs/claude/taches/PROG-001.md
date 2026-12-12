# PROG-001 — Passage d'une zone à l'autre : 3 jeux comparés, modèle pour Steal a Shop
- **Statut** : READY_FOR_REVIEW
- **Owner** : da-benchmark (recherche) ; la décision de courbe revient au Chef de projet et à Clément
- **Priorité** : P1
- **Studio requis** : non
- **Liens** : `docs/claude/notes/2026-12-12_equilibrage-debut-v4.md` ; `src/shared/Config/Economy.luau` (table 2, `SpeedRequired`, ligne 227) ; conversation ChatGPT (GPT-6.3 Astra, Moyen, Work) : https://chatgpt.com/c/6b1da1da-f18c-83ed-86cd-dd4034ec4708

## Objectif
Comment Steal an Egg, Throw Food for Animals et Snipe for Animals gèrent le passage d'une zone à l'autre, et quel modèle convient à Steal a Shop en V1 puis ensuite, avec une courbe cible de temps d'entrée par zone.

## Méthode
Chiffres relevés d'abord par moi sur des pages publiques (12/12/2026), puis croisés avec ChatGPT. Toutes les sources sont des guides tiers ou des wikis de fans : aucun wiki officiel, et les guides se contredisent sur certains paliers. Rien n'a été joué en jeu. Ce qui n'est pas sourcé est marqué « supposé ».

## Résultat

### Tableau comparatif (SOURCÉ sauf mention)
| | Steal an Egg | Throw Food for Animals | Snipe for Animals |
|---|---|---|---|
| Ce qui débloque | Speed (tapis + trails). Pas de porte : on peut entrer à toute vitesse, le minimum compte quand on prend l'œuf et que le gardien poursuit ([games.gg](https://games.gg/roblox/guides/steal-an-egg-biomes-guide/)). Même mécanique que nous | Niveau de la barre de tractions, donc Throw Power ; la zone dépend de la distance où atterrit la nourriture, pas de porte ([ofzenandcomputing](https://www.ofzenandcomputing.com/throw-food-for-animals-zones-level-requirements-and-animals/), [eldorado](https://www.eldorado.gg/blog/?p=27510)) | Range (tir sur mannequin d'entraînement) ; minimum par zone ([Beebom](https://beebom.com/all-animals-in-snipe-for-animals/)) |
| Nombre de zones | 16 biomes (10/12), dont Tundra limitée ; +3 biomes de Noël à 2,5 M le 12/12 ([stealegg.com](https://www.stealegg.com/en/updates/wrath-of-krampus/)) | 20 zones (24/11) ; Titan Peaks ajoutée le 05/12, seuil non publié ([wiki](https://www.throwfoodforanimalswiki.com/zones/titan-peaks)) | 18 zones, Farm à Alien Planet (Beebom, 07/12) |
| Paliers | 0 ; 900 ; 10 K ; 40 K ; 170 K ; 700 K ; 2,5 M ; 18 M ; 150 M ; 700 M ; 2,5 B ; 7 B ; 20 B ; 50 B ; 150 B ; 300 B | Niveaux minimaux : 1 ; 28 ; 62 ; 96 ; 129 ; 164 ; 201 ; 245 ; 293 ; 345 ; 403 ; 470 ; 547 ; 644 ; 811 ; 1 027 ; 1 243 ; 1 589 ; 1 934 ; 2 281 (max 2 629 avant Titan Peaks) | 0 ; 25 ; 750 ; 3 K ; 15 K ; 50 K ; 200 K ; 750 K ; 2,5 M ; 10 M ; 40 M ; 200 M ; 750 M ; 3 B ; 15 B ; 75 B ; 300 B ; 2 T |
| Rapport d'une zone à l'autre (calculé) | ×11 au début, médiane ×3,8, fin ×2 à ×3 : décroissant | Niveaux : médiane ×1,22 (quasi linéaire ; +5 de puissance par niveau) | Médiane ×4 ; 14 rapports sur 16 entre ×3 et ×5 |
| Temps de jeu pour atteindre chaque zone | Introuvable (aucun chrono par biome). Temps moyen global Rolimon's : 13,2 min (ChatGPT) | Introuvable. Guides conseillés : zone 2 en moins de 10 min, parcours de 30 min jusqu'à Jungle (faible fiabilité). Ancien plafond en « une semaine » en gratuit | Introuvable. Guides conseillés : 15 premières minutes jusqu'à Savanna. Temps moyen global Rolimon's : 19,6 min (vérifié par moi) |
| 5 premières minutes | Œufs de Forest, tapis, premier trail à 100 $ (×1,5), coffre social +10 K Speed gratuit (= seuil de Desert) | Carotte gratuite, pomme 30 $, banane 150 $, barre de tractions, lancer parfait | 1er mannequin +1 Range par tir : 25 tirs pour Forest, amélioration 30 $ puis 1 500 $, objectif Savanna 750 |
| Zone 2 | À 900 Speed, minutes (supposé) | Dans les 10 premières minutes (guide) | 25 Range, quelques dizaines de secondes (supposé) |
| Ajout d'une zone par mise à jour | Mise à jour chaque samedi depuis le 22/08 ; un biome toutes les 1 à 3 semaines, le reste = événements et boss. Zone insérée au milieu (Stormlands). Noël (12/12) accessible dès 2,5 M | Zone ajoutée en bout de couloir (Titan Peaks 05/12) ; plafond relevé (13 158 puis environ 14 900, supposé) | Alien Planet ajoutée le 28/11 ; événements Winter (05/12) et Goblins (12/12) |
| Rattrapage | Alien abaissé de 250 B à 150 B (Update 15) ; Admin Abuse du samedi ; packs de Speed +150 K à +1 B ; coffre +10 K ; trails ×1,5 à ×25 | Admin Abuse du samedi ; Overcharge au plafond (ChatGPT, source wiki) | Coffre ×2 argent et ×2 Range 10 min ; passe ×2 Range 149 Robux (Rolimon's, vérifié) |
| Renaissance | Aucune trouvée (RBXpedia le dit) | Aucune (guide débutant) | Aucune trouvée |
| Affichage de l'objectif suivant | Panneaux de Speed à l'entrée des biomes ; pas de barre permanente trouvée | Niveau, jauge de lancer, chance qui monte le long du couloir | **Barre en haut de l'écran « NEXT: CIRCUS 39.1M / 40M »** (AllThingsHow, 07/12) ; « MAX RANGE » à la fin |

Points importants et leur fiabilité :
- Les temps de jeu par zone sont introuvables pour les trois jeux. Aucun chrono vérifiable (les vidéos « noob to pro en 1 heure » existent, sans horodatage lu). Ne pas les inventer.
- Le temps moyen Rolimon's est le temps de session de tous les joueurs, pas le temps jusqu'à la zone 2.
- Témoignages Steal an Egg (Reddit, ChatGPT) : « 100 M de Speed toutes les 15 min » après une semaine ; un joueur à 742 B toujours en difficulté dans la dernière zone ; un autre part avec moins de 2 B (blocage du milieu de jeu). Non vérifiés par moi.
- Désaccords : offline du tapis (ChatGPT : le tapis ne tourne pas hors ligne, les animaux rapportent hors ligne ; ma première recherche disait l'inverse), palier de Prehistoric (17 M ou 18 M), Robot City (5 B ou 15 B), plafond de Throw Food (2 629 ou 2 976).

### Avis de ChatGPT (GPT-6.3 Astra, Moyen, avec recherche web) — fidèle, chiffres tels quels
- **Diagnostic** : « zone 2 beaucoup trop tard » ; zone 6 = saut ×1 579 (« ×106,67, ×106,25, ×111,76 puis ×1 578,95 ») ; sans cette rupture la zone 6 serait environ à 2 T au lieu de 30 T. Il note que la renaissance demande de braquer la zone 6, donc le joueur bloqué en zone 6 ne peut pas s'en servir. Notes : début actuel 3/10, avec variante 7/10, milieu 5/10, fin 2/10, tenue d'une zone par semaine 3/10.
- **Temps pour 29 981 B de Speed en zone 6 (de 19 B à 30 T)** : 10 M/s = 833 h ; 100 M/s = 83 h 17 ; 1 B/s = 8 h 20 ; 10 B/s = 50 min.
- **4 modèles** : A palier à rapport constant ×10 (6/10) ; B rapports décroissants comme Steal an Egg (8/10, long terme) ; C exploration libre avec bonus intermédiaires (9/10, complément, on l'a déjà) ; D courbe calibrée en temps avec rattrapage hebdomadaire (9,5/10, retenu, combiné à B et C).
- **Courbe cible** (premier objet volé ramené dans la zone, jeu actif cumulé, joueur gratuit) : Z1 45 s ; Z2 5 min (4 à 6) ; Z3 20 min (15 à 25) ; Z4 1 h (45 à 75) ; Z5 2 h 30 (2 à 3) ; Z6 6 h (5 à 7) ; Z7 8 h (7 à 9).
- **Paliers de Speed proposés** (hypothèse V1) : 0 ; 15 K ; 1,6 M ; 170 M ; 19 B ; **Z6 à 2 T** (au lieu de 30 T, −93,33 %) ; **Z7 à 8 T** (×4). Joueurs qui ont déjà 8 T : on garde leur Speed et on les compense par des objectifs de collection.
- **Débit de Speed à tenir** (gain moyen sur tout le temps actif) : vers Z2 50/s ; Z3 1,76 K/s ; Z4 70,17 K/s ; Z5 3,49 M/s ; Z6 157,22 M/s ; Z7 833,33 M/s (si 40 % du temps sur le tapis : 125/s, 4,4 K/s, 175 K/s, 8,72 M/s, 393 M/s, 2,08 B/s).
- **Règle pour chaque zone ajoutée** : environ 120 minutes de plus (90 à 150). Rattrapage : une zone de retard 100 min, deux 80, trois 60, quatre 45, cinq 35, plancher 15 à 25 min ; en priorité en améliorant les anciens tapis et kits plutôt qu'en baissant les paliers. À 15 zones, parcours gratuit complet de 12 à 18 h. Overcharge au plafond (avance limitée à 20 à 30 % de l'effort de la prochaine zone). Chaque mise à jour garde une nouveauté jouable dès la zone 2 (comme Noël chez Steal an Egg).
- **Renaissance** : la garder facultative, la proposer après la zone 5 (pas la zone 6), +50 % de Speed et +25 % de revenus à la 1re, et un bonus de retour ×3 jusqu'au record précédent ; retour à la zone 5 en 45 à 75 min au lieu de 2 h 30.
- **Pourquoi 3 nouveaux joueurs sont partis** (hypothèses, il le dit lui-même : l'échantillon est trop faible) : premier vol trop long avant la première récompense (cibles : vitrine cassée à 5-15 s, objet à 15-25 s, premier objet exposé à 40-55 s, premier revenu avant 60 s) ; tapis obligatoire qui coupe le plaisir (8 à 15 s) ; objectif de Speed invisible (reprendre la barre « NEXT » de Snipe) ; nuit : avec un cycle de 10 min dont 2 de nuit, **70 %** de chances de croiser au moins une nuit dans les 5 premières minutes, d'où Z1 ouverte la nuit tant que le tutoriel n'est pas fini.
- **Collections** (inspirées de Snipe) : complétion d'une zone = +5 % à +12,5 % de revenus ou de Speed permanent, par paliers 25/50/75/100 %.
- **Monétisation** (hypothèses de test) : ×2 Speed 10 min à 19 R$ ; ×2 Speed permanent 149 R$ ; packs de Speed fixes à éviter (1 M vaut 66,7 fois le seuil de Z2 mais 0,0053 % de celui de Z5).
- **Mesures** : départs avant 60 s (objectif < 25 %, alerte > 35 %) ; rétention à 5 min (objectif 45 %) ; atteinte de la zone 2 en première session (35 à 45 %) ; médiane Z2 5 min, P75 < 8 min ; toujours associer le temps médian au taux d'atteinte (15 joueurs sur 100 en 4 min valent moins que 60 sur 100 en 6 min) ; 4 temps par zone : découverte, éligibilité, réussite, rentabilisation. Rétention J1 : < 10 % à investiguer, > 20 % ambitieux (hypothèses internes, il le précise).
- Il précise lui-même que sa courbe est une hypothèse à injecter dans notre simulateur, et non une médiane des concurrents.

### Où je ne suis pas d'accord avec ChatGPT, ou ce que je ne reprends pas
- Z6 à 2 T : cohérent avec ×107, mais notre note v4 montre que la zone 6 à ≈ 28 h bouge de moins de 5 % selon les variantes de tapis : c'est donc le palier (30 T) et le débit à ce stade qu'il faut régler, pas seulement le début. À tester au simulateur avant de changer `Economy.luau`.
- « Z4 en 1 h, Z5 en 2 h 30 » : notre simulateur donne Z4 à 1 h 44 – 2 h 23 même avec la variante 6b. Ces cibles demandent un travail d'économie plus large, pas une retouche.
- 45 s pour la première réussite : plausible mais non sourcé ; aucun des 3 jeux ne publie de chrono.
- Le 18 décembre est un vendredi (il l'a relevé) : la mise à jour du samedi serait le 19/12.
- Ses chiffres de rétention J1 sont des objectifs internes, pas des benchmarks Roblox.

## Ma recommandation (5 lignes)
1. Modèle : D (courbe calibrée en temps) en V1, avec C déjà en place (le vigile attrape tant que la Speed est sous le palier, comme Steal an Egg) ; B (rapports qui décroissent) seulement pour les zones 7 et suivantes, où nos ×107 ne sont plus tenables : les 3 jeux restent entre ×1,2 et ×11 par zone.
2. Courbe cible V1 à valider au simulateur : Z2 5 min, Z3 20-25 min, Z4 1 h 30, Z5 3 h, Z6 6 à 8 h (au lieu de 28 h), Z7 + 2 h ; chaque zone ajoutée + 2 h au plus, avec rattrapage (anciens tapis et kits plus généreux) dès 3 zones de retard.
3. Avant toute zone 7 : barre « NEXT : zone, Speed / palier » sur le tapis (modèle de Snipe), tutoriel protégé de la nuit, tapis du tutoriel à 15 s au plus (ce sont les causes probables des 3 départs, non prouvées).
4. Renaissance : la rendre accessible après la zone 5 (ou 4) et facultative ; aujourd'hui, elle est derrière la zone 6, donc inaccessible aux joueurs bloqués.
5. Mesurer d'abord : temps jusqu'à chaque zone et taux d'atteinte (pas seulement la médiane), départs avant 60 s ; rien de tout cela n'est publié par les concurrents, donc nos propres données priment.

## Sources vérifiées par moi (12/12/2026)
- games.gg Steal an Egg biomes | https://games.gg/roblox/guides/steal-an-egg-biomes-guide/ | 16 biomes, paliers, pas de porte, Update 15
- eldorado.gg Steal an Egg update log | https://www.eldorado.gg/blog/?p=26735 | mises à jour 1 à 15 avec dates
- stealegg.com Christmas World | https://www.stealegg.com/en/updates/wrath-of-krampus/ | 12/12, 3 biomes à 2,5 M, Part 2 le 19/12
- ofzenandcomputing Throw Food zones | https://www.ofzenandcomputing.com/throw-food-for-animals-zones-level-requirements-and-animals/ | 20 zones et niveaux
- eldorado.gg Throw Food maps | https://www.eldorado.gg/blog/?p=27510 | plafond 13 158 / niveau 2 629, Admin Abuse
- allthings.how Throw Food luck | https://allthings.how/throw-food-for-animals-luck-guide-biome-multipliers-explained/ | +5 par niveau, chance par biome
- throwfoodforanimalswiki.com Titan Peaks | https://www.throwfoodforanimalswiki.com/zones/titan-peaks | ajout le 05/12, seuil non publié
- Beebom Snipe | https://beebom.com/all-animals-in-snipe-for-animals/ | 18 zones, paliers de Range, trails
- rosenberryrooms Snipe Range | https://www.rosenberryrooms.com/snipe-for-animals-range-guide-range-train-faster/ | barre « 39,1 M / 40 M », mannequins, lancement mi-novembre
- Rolimon's Snipe | https://www.rolimons.com/game/134649509355224 | 19,63 min de jeu moyen, passes 149 R$
Les autres sources de ChatGPT (Rolimon's des deux autres jeux, Reddit, stealegg.com/updates, snipeforanimals.app, wikis de fans, vidéos NAOXO, MajyaTV, AlijaJohn) sont listées dans sa réponse ; je ne les ai pas rouvertes.

## Critères de validation
- [x] Tableau des 3 jeux avec chiffres et liens
- [x] Avis ChatGPT fidèle avec lien de la conversation
- [x] Recommandation en 5 lignes avec courbe cible
- [ ] Courbe testée dans le simulateur (non fait, hors de ma tâche)

## Tests
Aucun test en jeu. À mesurer en vrai : temps d'atteinte de chaque zone et taux d'atteinte sur les premiers joueurs.
