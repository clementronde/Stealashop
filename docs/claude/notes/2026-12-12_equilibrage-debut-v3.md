# Équilibrage du début de partie, v3 : les périodes creuses et la 5e variante (L-770, partie 3)

Suite de [2026-12-12_equilibrage-debut-v2.md](2026-12-12_equilibrage-debut-v2.md), demandée par Cantin le 12/12. Lecture et simulation seulement : rien n'a changé dans `src/`, rien n'est poussé. Code lu : `main` à `a4a0e207`. Mêmes 101 parties (graines 1 à 101), profil débutant sans Robux, comme la v2.

Fichiers de travail (hors dépôt) : `C:\Users\ironi\AppData\Local\Temp\claude\s\028555139077\scratchpad\sim\` (`variantes.luau`, `diag2b.luau`, `diag3.luau`, `joueur.luau`, copie d'avant `joueur.luau.avant-v3`, sorties `v3_*.txt`).

## 1. Ce que le simulateur compte comme progrès

- **Progrès significatif**, un des événements suivants :
  - un niveau de tapis acheté (chaque niveau double le gain) ;
  - un présentoir acheté ;
  - l'arme d'un kit de zone ;
  - un trail qui multiplie la Speed affichée par 1,25 au moins par rapport au trail porté ;
  - un niveau de l'arbre ;
  - un revenu total en hausse de 25 % au moins depuis la dernière hausse comptée (un objet exposé qui rapporte nettement plus) ;
  - depuis cette v3 : une arme intermédiaire qui frappe au moins 1,5 fois plus fort (voir 2).
- **Pas un progrès** : un trail à moins de ×1,25 (Sand ×2,8 puis Wind ×3, par exemple), une hausse de revenu de moins de 25 %, la Speed qui monte au tapis, une bulle attrapée.
- **L'entraînement volontaire compte comme une période creuse.** Courir sur le tapis sans rien acheter, c'est du temps « sans progrès », même si la Speed monte. Le simulateur ne voit pas les bulles, les cadeaux du temps de jeu, la roue, le camion ni le fourgon. Il voit donc plus de creux qu'un vrai joueur, surtout entre 15 et 25 min. Compter aussi l'entrée dans une zone ne change rien : elle tombe déjà avec l'achat du kit.
- **Période creuse** : le plus long écart entre deux progrès dans les 30 premières minutes. Le critère est « plus de 5 min ».

## 2. Une correction du simulateur : les armes intermédiaires

Le joueur simulé de la v1 et de la v2 partait aux poings et n'achetait que l'arme du kit de la zone suivante. Le jeu fait autrement :
- le tuto v3 fait acheter la ventouse (Plunger, 110 $) ;
- la boutique d'armes vend des armes intermédiaires, à prix inchangés dans toutes les variantes ;
- depuis le retrait des auras (L-645), une arme de la zone z frappe ×M(z) : ×2 en zone 2, ×3 en zone 3.

Ce que ces armes apportent vraiment, pour un braquage de zone 2 (débutant, trajets ×2,27) :

| Arme | Prix | Vitrine de zone 2 cassée en | Trajet complet |
| --- | --- | --- | --- |
| Clé à molette (kit) | 400 $ (+ 130 $) | 6,4 s | 63 s |
| Machette | 2,7K | 2,6 s | 55 s (−13 %) |
| Tiki Club | 28K | 1,2 s | 52 s (−17 %) |
| Hache de pierre | 210K | 0,4 s | 50 s (−21 %) |

En zone 1 (vitrine de 15 PV), la ventouse et la poêle divisent le nombre de coups par 2 à 3.

Leur intérêt est donc réel mais modéré : la vitrine casse visiblement plus vite, et le joueur gagne du temps de tapis. Elles comptent aussi en PvP, ce que le simulateur ne voit pas.

**Joueur v3** : il achète la moins chère des armes plus fortes utilisables dans sa zone, dès qu'elle coûte au plus 5 min de revenu, la même règle que pour l'arbre. Tous les résultats ci-dessous utilisent ce joueur. Les résultats de la v2 (joueur sans armes) sont rappelés en 4.

## 3. Pourquoi la petite proposition avait moins de creux (joueur v2)

Lecture des 101 parties, achat par achat (moment médian du premier achat ; part des parties qui l'ont fait avant 30 min) :

| | Petite | 4e lissée |
| --- | --- | --- |
| Tapis 5 / 6 / 7 | 18,0 / 21,4 / 24,9 min | 10,5 / 15,1 / 19,2 min |
| Présentoirs 3 / 4 | 18,4 / 23,0 min | 11,2 / 16,4 min |
| Arbre niveau 2 (Door Repair, Box Luck) | 18,8 / 24,7 min | 17,2 / 24,6 min |
| Progrès entre 0 et 15 min (moyenne par partie) | 16,9 | 19,9 |
| Progrès entre 20 et 30 min | 5,9 | 4,4 |

**L'explication** : la petite garde les prix actuels du tapis et des présentoirs, avec un revenu plus faible. Ses achats sont étalés jusqu'à 25 min, alors que la 4e lissée a tout acheté vers 16 min. Ensuite, la 4e lissée ne propose plus que les tapis 8 à 10 (450K, 900K, 1,6M), et tout le reste est trop loin :
- le présentoir suivant est l'étage : 3,7M, plus 6,2M pour sa première place, soit **9,9M pour un présentoir de plus** ;
- l'arbre de niveau 3 coûte 7,7M et 11M.

Dans la 4e lissée, 29 trous sur 38 commencent à un achat de tapis. 11 durent jusqu'à la 30e minute : le joueur économise pour le kit et le tapis de la zone 3.

La petite ne fait donc pas mieux sur le fond. Elle est plus lente, et sa lenteur étale les mêmes achats (zone 2 à 15 min, zone 3 à 52 min).

## 4. Les achats entre 10 et 30 minutes

| Catégorie | Ce qui existe (4e lissée) | Achetable entre 10 et 30 min ? | Intérêt |
| --- | --- | --- | --- |
| Tapis | niveaux 5 à 10 : 25K, 60K, 200K, 450K, 900K, 1,6M | oui, c'est la colonne vertébrale (un niveau toutes les 3 à 4 min) | fort : ×2 au gain |
| Présentoirs | 3 et 4 : 12K, 40K ; puis étage 3,7M + 6,2M | 3 et 4 avant 16 min ; l'étage jamais avant 30 min | fort, mais **la marche de 40K à 9,9M est le trou principal** |
| Armes intermédiaires | Machette 2,7K, Tiki Club 28K, Hache de pierre 210K | oui (10, 14, 21 min) | réel, modéré (−13 à −21 % de trajet, PvP) ; **ignoré du simulateur jusqu'ici** |
| Trails | Sand 28K ×2,8, Wind 74K ×3, Snow 180K ×3,3, Footprints 720K ×3,7, Candy Cane 1,4M ×4, Aurora 1,8M ×4,5, Turbo 2,4M ×5 | oui, mais 20 à 50 % des joueurs seulement en achètent | **faible** : +7 à +12 % de Speed par marche, pour 2 à 4 fois le prix. Le tapis rapporte plus. Ils restent des cosmétiques |
| Arbre | niveaux 2 : 15K (×2 tuiles), 60K, 400K ; niveaux 3 : 7,7M, 11M ; Offline Time 10M | niveaux 2 oui ; niveaux 3 et Offline Time non | Box Luck : fort (chance des colis) ; Reinforced Door et Door Breaker : PvP, faible pour un joueur seul ; Door Repair : défense ; **les effets de l'arbre ne sont pas simulés** |
| Kit de la zone 3 | 1,75M | après 30 min pour environ 3 joueurs sur 4 | passage obligé |

**Achetables mais trop peu intéressants** : les trails intermédiaires, une fois le tapis disponible ; Reinforced Door et Door Breaker 2 pour un joueur qui ne fait pas de PvP ; les armes de zone 3 (Shovel 4,7M, Cactus Club 7,6M) avant d'avoir la Speed de la zone 3.

**Ce qui fait attendre** : après 16 min, le joueur n'a plus qu'un objectif cher, la Speed de 1,6M (tapis plus kit de 1,75M). Chaque niveau de tapis demande 3 à 5 min d'économies, et il n'y a rien entre deux.

## 5. La 5e variante

**Contenu** : la 4e lissée (kit de la zone 3 à 1,75M), plus deux prix.

| Clé (`src/shared/Config/Economy.luau`, `WEIGHT_V2_PRICES`) | Aujourd'hui | 4e lissée | **5e** |
| --- | --- | --- | --- |
| `Floor2Cost` (étage de la boutique) | 3,7M | 3,7M | **900K** |
| `Floor2Costs[1]` (1re place de l'étage) | 6,2M | 6,2M | **1,6M** |
| `SkillPrices.BoxLuck[2]` | 4,6M | 400K | **250K** |

Rappel du reste de la 4e lissée :
- `Income` : Commun 3, Peu commun 30 ;
- arbre de la petite ;
- `OfflineTime1` : 10M ;
- tapis, niveaux 4 à 10 : 6K, 25K, 60K, 200K, 450K, 900K, 1,6M ;
- présentoirs 3 et 4 : 12K et 40K ;
- paliers de poids (2, 8 et 34 %) ;
- Crowbar 1,1M et Fire/Flame 650K.

Speeds des panneaux et vigiles : inchangés.

**Pourquoi ces deux prix** :
- L'étage devient l'objectif de la fin de la zone 2, un vrai cap visible (« ma boutique prend un étage »). Il coûte 2,5M pour une place de plus, entre le tapis 10 (1,6M) et la Shovel (4,7M). Les places suivantes de l'étage ne bougent pas (7M, puis 8,4B).
- Box Luck 2 tombe un peu plus tôt (vers 21 min).
- Les briques essayées sans les retenir : l'arbre de niveau 3 moins cher (1,5M et 2,5M) gagne 2 à 5 points de creux mais retarde la zone 3 d'une minute, et les tuiles PvP ne sont pas un progrès ressenti ; le présentoir 4 remis à 68K ne gagne rien ; l'étage à 500K + 1M donne les mêmes creux (19 %) que 900K + 1,6M, mais un étage presque donné.

## 6. Résultats (débutant, joueur v3, 101 parties, mêmes graines)

| Variante | Zone 2 (cible 10 à 13) | Zone 3 (cible 40 à 48) | Zone 3 avant 60 min (cible ≥ 95 %) | Creux > 5 min (cible < 25 %) | +25 % en 2 braquages de zone 2 (cible ≈ 80 %) | Revenu à 15 / 30 min |
| --- | --- | --- | --- | --- | --- | --- |
| Actuelle | 14,0 [12,5 ; 15,3] | 51,7 [45,5 ; 57,6 ; P90 64] | 79 % | 43 % | 69 % (84 % à +10 %) | 168 / 3,1K |
| Petite | 14,1 | 48,4 [41,8 ; 52,8] | 91 % | 19 % | 73 % | 297 / 4,3K |
| Moyenne | 11,5 | 46,8 | 96 % | 29 % | 76 % | 756 / 5,4K |
| 4e lissée | 11,5 [11,4 ; 12,6] | 43,3 [33,1 ; 47,4] | 100 % | 24 % | 77 % | 756 / 5,4K |
| **5e** | **11,5 [11,4 ; 12,6 ; P90 14,2]** | **43,1 [34,6 ; 47,6 ; P90 51,7]** | **100 %** | **17 %** | **77 % (87 % à +10 %)** | **756 / 5,4K** |
| Forte (pour mémoire) | 11,4 | 37,9 | 100 % | 19 % | 74 % | 909 / 5,5K |

Autres mesures de la 5e : premier objet exposé à 1,3 min ; premier achat significatif à 1,3 min ; première hausse de revenu de 25 % à 3,8 min [2,6 ; 6,1 ; P90 12,5] ; première compétence à 1,3 min ; revenu ×4,5 à 15 min et ×1,7 à 30 min par rapport à l'actuelle ; plus long creux médian 3,8 min [3,3 ; 4,6 ; P90 6,0].

**Zones 4 à 6** (premier braquage, médiane) :

| Variante | Débutant : zone 4 / 5 / 6 | Joueur moyen : zone 4 / 5 / 6 | Durées z4→z5 et z5→z6 (débutant ; moyen) |
| --- | --- | --- | --- |
| Actuelle | 2h47 / 9h03 / 28h32 | 1h41 / 5h56 / 20h46 | 6h02, 19h30 ; 4h08, 14h29 |
| 5e | 2h23 / 9h02 / 30h02 | 1h28 / 5h28 / 20h17 | 6h20, 20h00 ; 4h04, 14h47 |

Les écarts vont de −2 à +5 %. C'est le niveau de bruit du simulateur sur ces durées : l'actuelle avec et sans armes intermédiaires diffère déjà de 6 % sur z4→z5, alors que rien ne change au-delà de la zone 3. Aucune valeur au-delà de 10M ne bouge.

## 7. Les cibles : atteintes, ou compromis

- **Zone 2 vers 10 à 13 min** : oui (11,5).
- **Zone 3 vers 40 à 48 min** : oui (43,1 ; Q3 47,6).
- **≥ 95 % en zone 3 avant 60 min** : oui (100 %).
- **< 25 % de creux de plus de 5 min** : oui (17 %).
- **Zones 4 à 6 à moins de 5 %** : oui, au bruit près.
- **≈ 80 % à +25 % en deux braquages de zone 2** : 77 %, **non atteint**. Aucune variante ne passe 77 % sans tordre le jeu.
  - Ce qui le limite : pour un quart des joueurs, l'objet du tuto rapporte beaucoup (Q3 166 $/s, poids lourd). Un Commun ou un Peu commun de zone 2 n'ajoute alors pas 25 % au total.
  - Pour l'atteindre, il faudrait affaiblir l'objet du tuto (moins de chance de poids) ou rendre les Communs de zone 2 plus forts. Les deux abîment la hiérarchie des raretés, ou le moment fort du tuto.
  - À +10 %, la cible est tenue (87 %), et 100 % des joueurs voient leur revenu monter.

**Prudence** : le joueur v3, celui qui achète ses armes, compte beaucoup. Avec le joueur v2, la 5e fait zone 2 à 13,0, zone 3 à 47,8, 98 % en zone 3 avant 60 min, 28 % de creux et 78 % à +25 % : les zones restent dans les cibles (de justesse), mais pas les creux. La vérité est entre les deux : un vrai débutant achète ses armes, mais pas aussi bien qu'un simulateur. C'est pourquoi les données réelles (9) restent nécessaires.

## 8. Vérifications demandées

### Les 91 % et les 65 %
Les deux chiffres sont justes, mais ils ne parlent pas de la même chose :
- 65 % = le jeu actuel ;
- 91 % = la moyenne, avant tout changement du kit ;
- 96 à 98 % = la 4e, avec le kit à 1,5M, 1,75M ou 2M.

Dans mon message, « de 91 % à 96–98 % » mesurait l'effet du kit seul, et « 97 % contre 65 % aujourd'hui » l'effet de toute la 4e lissée. Le grand saut, de 65 % à 91 %, vient des prix du début (tapis, présentoirs, arbre) et des Communs ×3. Le kit n'ajoute que le dernier palier.

Avec le joueur v3 : 79 % aujourd'hui, 96 % pour la moyenne, 100 % pour la 4e lissée et la 5e.

Il y a aussi un effet de séance : le simulateur joue des séances de 45 min. Le joueur qui n'a pas la zone 3 à la fin de la première revient avec l'argent du hors ligne, et beaucoup l'ouvrent alors entre 46 et 53 min.

### Les Communs ×3 et les raretés supérieures
La 5e reprend les revenus de la moyenne. La vérification de la v2 (section 4) vaut donc telle quelle :
- dans une même zone, la rareté supérieure bat l'inférieure 9 fois sur 10 ;
- un Commun de zone z+1 vaut un Peu commun de zone z (50 %, contre 32 % aujourd'hui) ;
- les Rares et au-dessus ne changent pas. Un Rare de zone 2 (6 250 $/s à 10 kg) vaut toujours 208 Communs de zone 2 (30 $/s) ;
- l'écart Commun → Peu commun passe de ×25 à ×10, le même écart que d'une zone à la suivante.

Les raretés supérieures ne sont pas dévalorisées : seul le bas de l'échelle remonte.

### Compatibilité avec les profils existants
- Les trois nouveaux prix (étage, première place de l'étage, Box Luck 2) ne servent pas de repère à la conversion des profils (`EconomyProfile` ne lit que les prix des armes de kit et `SpeedRequired`).
- Les niveaux achetés restent valables. Un joueur qui a payé l'étage 3,7M n'est pas remboursé.
- Le reste est la conclusion de la v2 (section 6) : aucune conversion n'est déclenchée, le prix de la Crowbar change (bancs de conversion a486 à relancer), les objets déjà exposés rapportent plus dès le chargement, et rien n'approche 2^53.

## 9. Données réelles : ZoneReached et HeistSecured (définitions lues dans le code)

| | ZoneReached | HeistSecured |
| --- | --- | --- |
| Où | `TelemetryService.checkZone` | `RewardService.onItemStowed` (`Features.HeistSecuredEvent = true`) |
| Quand | première **présence** d'un profil au-delà d'une arche de zone : position relevée toutes les 0,5 s, jamais dans une zone safe. Une zone sautée entre deux relevés compte avec le même temps. Une fois par zone et par profil (`ZonesReached`) | à **chaque objet volé** dans un magasin PNJ et rangé sous antivol. Ni camion, ni fourgon, ni Fortune Tower, ni pluie ; rayon d'événement exclu |
| Valeur | temps de jeu cumulé, en s | aucune durée |
| Champs | `Zone` | `Day` (jours calendaires depuis la première visite, « 14+ » au-delà), `Zone` (du magasin), `Gift` |
| Ce qu'elle mesure | quand le joueur **met les pieds** dans la zone. L'arche ne bloque personne : un joueur peut y entrer pour voir, avant d'avoir la Speed ou l'arme | combien de **braquages réussis** par zone, et quel jour |

**Comment les croiser** :
- ZoneReached de la zone z donne une **borne basse** du temps de jeu pour l'atteindre (souvent plus tôt que le simulateur, qui compte le premier braquage) ;
- HeistSecured donne, pour chaque zone, la part des joueurs qui y braquent vraiment, et à partir de quel jour (Day 0 = le jour de la première visite) ;
- l'écart entre les deux montre les joueurs qui vont voir la zone sans pouvoir y braquer ;
- le funnel Progression (Zone1 à Zone6) suit lui aussi ZonesReached : c'est une mesure de présence, pas de braquage.

**Limite** : aucune mesure ne donne « temps de jeu au premier braquage réussi de la zone z ». Pour comparer exactement au simulateur, il faudrait ajouter le temps de jeu à HeistSecured, ou un événement « premier braquage de la zone ». C'est un petit ajout de code, à décider : je ne l'ai pas fait.

**À exporter du Creator Hub (PROD, période et nombre de joueurs)** :
- répartition de ZoneReached par zone (médiane et quartiles du temps, zones 2 et 3) ;
- HeistSecured compté par Zone et par Day ;
- funnels Onboarding, FirstSteps et Progression.

Je n'ai accès à aucun de ces tableaux.

## 10. Recommandation finale (pour validation avec Clément)

**La 5e variante.** C'est la 4e lissée, avec le kit de la zone 3 à 1,75M, plus l'étage de la boutique à 900K + 1,6M et Box Luck 2 à 250K. Avec le joueur v3, elle atteint les cibles de rythme :
- zone 2 à 11,5 min ;
- zone 3 à 43 min ;
- 100 % des joueurs en zone 3 avant 60 min ;
- 17 % seulement de creux de plus de 5 min ;
- fin du jeu inchangée.

Elle garde les Speeds et les vigiles. Elle ne touche que des prix et le revenu des deux premières raretés.

**Compromis à accepter** :
1. Le seuil de 80 % à +25 % est manqué (77 %). Le corriger demanderait d'affaiblir l'objet du tuto ou de tordre la hiérarchie des raretés : je ne le propose pas.
2. Les creux passent sous 25 % avec un joueur qui achète ses armes intermédiaires. Avec le joueur de la v2 : zone 2 à 13 min et zone 3 à 48 min (encore dans les cibles, de justesse), mais 28 % de creux.
3. Le simulateur reste optimiste (il achète au mieux), et il ne voit ni les effets de l'arbre, ni les bulles, ni les cadeaux : les écarts entre variantes sont plus sûrs que les temps absolus.
4. L'étage à 900K est un changement visible pour Clément (la boutique prend un étage dès la fin de la zone 2). Il doit le valider.

**Ensuite** : comparer la 5e aux données ZoneReached et HeistSecured de la PROD dès que Cantin les a exportées, avant de toucher aux Speeds.
