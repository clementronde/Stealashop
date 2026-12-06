# Renaissance avec la table 2 : montants pour la règle « seul l'argent part » (proposition du 06/12)

Demande de Cantin (06/12). Pour l'économie V1 (table 2 du poids V2 : `EconomyBT`, `ItemsV3`, `WeightIncomeV2`, décision du 29/11) et la règle L-545 (« seul l'argent part », `RebirthKeepAll`), il faut les montants des renaissances 1 à 10. **Rien n'est allumé en PROD.** Les valeurs de la variante A sont prêtes sur la branche, derrière `RebirthBTDev` (jeu DEV et TEST seulement).

## 1. Ce que fait la renaissance aujourd'hui (lu dans le code)

| Point | Valeur | Où |
| --- | --- | --- |
| Ce qui part | tout l'argent (plaques encaissées d'abord) et l'objet demandé (la copie qui rapporte le moins) | `RebirthService.commitKeepAll` |
| Ce qui reste | objets, colis, présentoirs, Speed, améliorations, outils, auras, trails, gains hors ligne | idem |
| Condition | argent (avec les plaques) ≥ coût, et l'objet demandé dans l'inventaire ou sur un présentoir. **Aucune condition de zone.** | `RebirthService.Request` |
| Bonus | +50 % par renaissance, additionnés (×1,5, ×2… ×6 à la 10e) | `Config/Rebirths.IncomeBonus` |
| Ce que multiplie le bonus | le revenu des présentoirs (`DisplayService.GetIncomeMultiplier`), donc aussi le hors ligne. **Pas** le receleur ni le tapis. | `RebirthService`, accroche de `GetIncomeMultiplier` |
| Au-delà de la 10e | même objet que la 10e, coût ×1,3 par renaissance | `Rebirths.CashGrowth` |
| Récompenses en plus | tuiles de l'arbre (1re : Lock, 2e : Potion Time, 3e : Door Guard, 4e : Traps) et titre « REBIRTH n » | `Config/SkillTree`, `Rebirths.Title` |
| Montants lus pour la table 2 | `Config/Economy`, `RebirthCash` de la table 2 du poids V2 | `Config/Rebirths` |

Les objets demandés ne changent pas dans cette proposition : c'est la liste que Clément a validée (L-158, question 7), passée au catalogue v3 par `Items.V2ToV3` et le repli d'a497.

| Rang | Objet demandé (ItemId v3) | Rareté, zone | Chance par colis volé dans sa zone (sim, 100 000 colis) | Revenu de base |
| --- | --- | --- | --- | --- |
| 1 | `Z6_CouronneCosmique` (Cosmic Crown) | Légendaire, zone 6 | 6,0 % (1 sur 17) | 39B/s |
| 2 | `Z6_BilletQuiCourt` (Running Million Bill) | Légendaire, zone 6 | 5,0 % (1 sur 20) | 47,2B/s |
| 3 | `Z6_DragonDeDiamant` (Diamond Dragon) | Mythique, zone 6 | 0,26 % (1 sur 380) | 976B/s |
| 4 | `Z2_BlasterAMousse` (Foam Blaster) | Peu commun, zone 2 | 4,1 % (1 sur 25) | 333/s |
| 5 | `Z4_TropheeDeStar` (Star Trophy) | Rare, zone 3 | 0,60 % (1 sur 168) | 75,6K/s |
| 6 | `Z4_GuitareNeon` (Neon Guitar) | Épique, zone 4 | 0,67 % (1 sur 149) | 17,1M/s |
| 7 | `Z5_OeufDeDragon` (Dragon Egg) | Légendaire, zone 5 | 0,66 % (1 sur 152) | 4,2B/s |
| 8, 9, 10 | `Z6_PigeonEnOr` (Golden Pigeon), 3 copies | Mythique, zone 6 | 0,23 % (1 sur 433) | 1T/s |

## 2. Méthode

- **Simulateur** : sim-v1 (branche `simulateur-v1`, `tools/ironix/equilibrage/sim-v1`), lancé sur les sources de cette branche. Il charge les vrais modules de `Config` : table 2 du poids V2, catalogue v3, tirage des colis, poids, mutations, hors ligne, receleur. Le joueur est le « joueur moyen » d'a479, a497 et a513 : 2 sessions de 45 min par jour, soit 1 h 30 de jeu par jour. 101 parties, graines 1 à 101. Zone 6 au premier braquage : médiane 22 h 51 (Q1 19 h 52, Q3 27 h 02), comme la note sim-v1.
- **Ajout pour la renaissance** (fichiers de travail, hors dépôt, dans le dossier temporaire de la session : `C:\Users\ironi\AppData\Local\Temp\claude\s\511040417278\scratchpad\sim\tools\ironix\equilibrage\sim-v1\joueur_rb.luau` et `rapport_rb.luau`, à côté d'une copie de sim-v1). Pour relancer : `RACINE=<dépôt> RAPPORT_LUAU=<ce dossier>/rapport_rb.luau MODE=mesureA bash <ce dossier>/sim.sh`. Les modes sont `calibreA`, `calibreB`, `mesureA`, `mesureB`, `mesureJeu`, `raccourci` et `items`. Le contenu de cet ajout :
  - le joueur continue après la zone 6 et renaît dès qu'il a l'argent et l'objet ;
  - à la renaissance, l'argent tombe à 0 et l'objet part (la réserve d'abord, sinon le présentoir qui rapporte le moins) ;
  - le revenu des présentoirs est × (1 + 0,5 × renaissances).
- **Hypothèses du joueur après la zone 6 (supposé)** :
  - il ne dépense rien d'autre que la renaissance : ni Chainsaw, ni Magma Hammer, ni aura Chained, ni arbre. Les temps sont donc **des minimums** : un joueur qui achète ces objets renaît plus tard ;
  - il garde dans son inventaire un objet tiré qui servira à une renaissance à venir ;
  - pour un objet d'une zone d'avant (rangs 4 à 7), il retourne dans cette zone juste après la renaissance précédente et y prend la moitié des colis de chaque nuit ;
  - pas de vol entre joueurs, pas d'événement (fourgon, camion, roue, récompenses) ;
  - aucune chance achetée (sauf le profil « chanceux » de la section 4, point 4).
- **Calage des montants** : pour chaque rang n, les rangs précédents sont fixés et le simulateur relève l'argent du joueur un écart donné après la renaissance n − 1 (ou après le premier braquage de la zone 6 pour la 1re). Le montant retenu est cette médiane sur 101 parties, arrondie à 2 chiffres. Les temps des tableaux sont **mesurés ensuite**, avec les objets demandés : c'est pour cela qu'ils s'écartent un peu des écarts visés.
- **Ce qui ressort du simulateur** : après la zone 6, le revenu monte très vite. Les objets de zone 6 sont lourds, et le revenu suit le poids (×kg/10). Le revenu médian (101 parties) passe de 366B/s au premier braquage de la zone 6 (Q1 254B, Q3 625B) à 19,6T/s juste avant la 1re renaissance de A, environ 3 h plus tard (Q1 13,5T, Q3 39,5T, bonus non compris). C'est environ ×50. Les montants doivent donc grimper fort, de la centaine de Qa à la centaine de Qi.

## 3. Les deux variantes (joueur moyen, 101 parties)

Écarts visés entre deux renaissances, en heures de jeu (la 1re est comptée depuis le premier braquage de la zone 6) :

- **A, prudente** : 3, 4, 5, 6, 7, 8, 9, 10, 11 et 12 h ;
- **B, généreuse** : 1, 1,5, 2, 2,5, 3, 3,5, 4, 4,5, 5 et 5,5 h.

Le bonus reste +50 % par renaissance dans les deux variantes (décision de Clément, L-173).

### Variante A (prudente) : recommandée

| Rang | Coût | Objet demandé | Bonus après (revenu des présentoirs) | Atteinte : temps de jeu (médiane) | Q1 – Q3 | Écart avec la précédente (méd.) | Jours (à 1 h 30 par jour) | Revenu après (méd.) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | **250Qa** (2,5e17) | Cosmic Crown (Légendaire, z6) | ×1,5 | **27 h 00** | 22 h 26 – 30 h 44 | 2 h 59 après la zone 6 | 18 | 29,4T/s |
| 2 | **2,1Qi** (2,1e18) | Running Million Bill (Légendaire, z6) | ×2 | **30 h 46** | 26 h 16 – 35 h 24 | 4 h 02 | 20,5 | 109T/s |
| 3 | **6,3Qi** | Diamond Dragon (Mythique, z6) | ×2,5 | **37 h 39** | 31 h 30 – 42 h 34 | 5 h 16 | 25 | 237T/s |
| 4 | **15Qi** | Foam Blaster (Peu commun, z2) | ×3 | **44 h 58** | 38 h 16 – 50 h 16 | 6 h 00 | 29,5 | 456T/s |
| 5 | **29Qi** | Star Trophy (Rare, z3) | ×3,5 | **53 h 45** | 45 h 46 – 59 h 16 | 8 h 06 | 35,5 | 653T/s |
| 6 | **50Qi** | Neon Guitar (Épique, z4) | ×4 | **62 h 16** | 53 h 21 – 69 h 00 | 8 h 46 | 41,5 | 934T/s |
| 7 | **82Qi** | Dragon Egg (Légendaire, z5) | ×4,5 | **70 h 30** | 62 h 16 – 79 h 30 | 9 h 00 | 47 | 1,3Qa/s |
| 8 | **140Qi** | Golden Pigeon (Mythique, z6) | ×5 | **82 h 30** | 69 h 46 – 91 h 30 | 10 h 05 | 55 | 1,9Qa/s |
| 9 | **210Qi** | Golden Pigeon (Mythique, z6) | ×5,5 | **93 h 00** | 79 h 13 – 102 h 51 | 10 h 52 | 62 | 2,7Qa/s |
| 10 et + | **300Qi**, puis ×1,3 | Golden Pigeon (Mythique, z6) | ×6, puis +0,5 | **105 h 10** | 90 h 58 – 116 h 19 | 12 h 18 | 70 | 3,3Qa/s |

### Variante B (généreuse)

| Rang | Coût | Atteinte (médiane) | Q1 – Q3 | Écart (méd.) | Jours |
| --- | --- | --- | --- | --- | --- |
| 1 | 19Qa | 23 h 53 | 20 h 39 – 27 h 46 | 1 h 01 après la zone 6 | 15,5 |
| 2 | 180Qa | 25 h 58 | 21 h 46 – 29 h 16 | 1 h 30 | 17 |
| 3 | 770Qa | 31 h 12 | 26 h 16 – 36 h 46 | 3 h 00 | 20,5 |
| 4 | 2,6Qi | 34 h 30 | 29 h 16 – 40 h 30 | 2 h 32 | 23 |
| 5 | 5,2Qi | 40 h 30 | 34 h 30 – 47 h 55 | 5 h 20 | 27 |
| 6 | 8,7Qi | 45 h 46 | 39 h 05 – 55 h 05 | 5 h 14 | 30,5 |
| 7 | 15Qi | 50 h 16 | 44 h 06 – 58 h 30 | 4 h 07 | 33,5 |
| 8 | 25Qi | 54 h 46 | 49 h 35 – 63 h 46 | 4 h 32 | 36,5 |
| 9 | 40Qi | 61 h 30 | 54 h 24 – 69 h 00 | 5 h 14 | 41 |
| 10 | 60Qi | 67 h 59 | 60 h 00 – 76 h 05 | 6 h 00 | 45 |

Objets et bonus : les mêmes que dans A.

### Pour comparer : les montants d'attente qui sont aujourd'hui dans le jeu (600T à 280Qa)

Ces montants viennent de la règle a513, qui n'a pas été simulée :

- la 1re renaissance arrive 17 min après la zone 6 (22 h 57) et la 2e 40 min après (23 h 42) ;
- ensuite, c'est le hasard des objets qui fixe le rythme : la 10e arrive à 55 h 18, avec des écarts de 12 min à 5 h.

**L'argent n'y sert plus de barrière** : il faut les changer.

## 4. La renaissance ne casse pas la progression des zones (chiffres)

1. **Le joueur moyen ne renaît jamais avant la zone 6.** Dans A comme dans B, aucune des 101 parties ne renaît avant son premier braquage de la zone 6 : il faut un objet de zone 6. Les temps des zones sont donc ceux de la table 2 sans renaissance, à la minute :
   - zones 2 à 6 : 11 min, 41 min, 1 h 57, 6 h 47, 22 h 51 ;
   - la règle du 27/11 de Cantin (garder les temps de zone actuels) tient.
2. **Pas d'enchaînement.** Avec « seul l'argent part », le joueur garde tout, mais l'écart entre deux renaissances grandit à chaque rang :
   - A : 3 h, puis de 4 h à 12 h ;
   - B : 1 h, puis de 1 h 30 à 6 h.

   Le +50 % ne rattrape pas la hausse des coûts : chaque renaissance coûte de 1,4 à 8,4 fois la précédente (A), contre un bonus qui passe de ×n à ×(n + 0,5).
3. **Le seul raccourci possible : un objet de zone 6 obtenu avant d'y être.** Le joueur peut le voler à un autre joueur ou le recevoir en cadeau. Le code ne demande aucune zone pour renaître. Pire cas mesuré : le bonus est donné d'office, gratuitement, sans perte d'argent.

| Barrière de Speed du simulateur | Cas | Zone 5 (méd.) | Zone 6 (méd.) | Écart sur la zone 6 |
| --- | --- | --- | --- | --- |
| panneau (hypothèse habituelle) | sans renaissance | 6 h 47 | 22 h 51 | — |
| panneau | ×1,5 dès la zone 5 | 6 h 47 | 21 h 17 | −1 h 34 (−7 %) |
| panneau | ×2,5 dès la zone 5 | 6 h 47 | 19 h 54 | −2 h 57 (−13 %) |
| panneau | ×1,5 dès la zone 3 | 6 h 26 | 20 h 39 | −2 h 12 |
| aucune | sans renaissance | 3 h 08 | 13 h 22 | — |
| aucune | ×1,5 dès la zone 5 | 3 h 08 | 11 h 17 | −2 h 05 |

   Pour que ce raccourci reste théorique, la 1re renaissance doit coûter plus que l'argent qu'un joueur tient avant la zone 6. Le joueur moyen garde beaucoup d'argent en fin de zone 5 : il attend sa Speed. Le plus haut avant la zone 6 vaut 12,6Qa en médiane, 19,8Qa au Q3 et 1,4Qi au maximum.
   - **A (250Qa)** : 3 parties sur 101 ont eu ce montant avant la zone 6 ;
   - **B (19Qa)** : 27 parties sur 101. B ouvre donc le raccourci à un joueur sur quatre qui volerait une Légendaire de zone 6.
4. **Profil chanceux** (×3 Luck, serveur ×2 et arbre ×1,5 en permanence), variante A :
   - zone 6 à 14 h 05 ;
   - 1re renaissance à 14 h 47 et 10e à 30 h 33 : la chance alourdit les objets, et le revenu monte bien plus vite ;
   - 50 parties sur 101 ont 250Qa avant la zone 6 ;
   - avec B, les 101 parties ont les 19Qa de la 1re avant la zone 6 (1re à 14 h 12, 10e à 23 h 42).

   Pour les gros acheteurs de chance, seul un verrou de zone dans le code ferme le raccourci (question 2).

## 5. Recommandation : variante A

- **Le raccourci reste fermé** pour le joueur moyen : 3 % des parties, contre 27 % avec B.
- **Elle fait durer l'après-zone 6** :
  - 1re renaissance 3 h après la zone 6 ;
  - 10e vers 105 h de jeu, soit environ 70 jours à 1 h 30 par jour ;
  - c'est le contenu qui occupe entre les mises à jour du samedi.
- **Baisser plus tard est facile, monter ne l'est pas** : un joueur accepte une renaissance qui devient moins chère, pas l'inverse.
- **B** donne la 1re une heure après la zone 6 et la 10e vers 68 h, soit 45 jours. Elle convient si Cantin veut que la renaissance arrive vite après la zone 6. Dans ce cas, il faut un verrou de zone (question 2).

Les deux variantes restent des minimums : le joueur simulé ne dépense rien d'autre après la zone 6.

## 6. Ce qui est prêt sur la branche (sans rien allumer en PROD)

- `Config/Economy`, table 2 du poids V2 (`WEIGHT_V2_PRICES.RebirthCash`) : les 10 montants de A, à la place de 600T … 280Qa.
- `Config/Features.RebirthBTDev = true` (nouveau) : la renaissance de la table 2 s'allume dans le jeu DEV (et TEST, comme `EconomyBTDev`). `Economy.RebirthAllowed` le lit. `RebirthBT` reste à `false`.
- Coupé (PROD, ou `RebirthBTDev = false`), le comportement d'aujourd'hui est inchangé :
  - la renaissance reste coupée avec la table 2 ;
  - la table 1 n'est pas touchée.
- **Pas changé** : la table 2 sans poids V2 (`TABLE_2.RebirthCash`, encore la V0 d'attente, non simulée). À recaler si `WeightIncomeV2` ne sort pas en V1.

## 7. Questions

1. **Cantin : A ou B**, ou des écarts entre les deux ? V0 : A.
2. **Cantin : faut-il un verrou de zone ?** La renaissance demanderait d'avoir déjà braqué la zone 6, en plus de l'argent et de l'objet.
   - Le bon repère est le record `BestHeistZone` du profil : la zone du meilleur braquage, noté par `UnboxService` (a598).
   - `ZonesReached` ne convient pas : il note la simple entrée dans une zone, et les arches ne bloquent personne.
   - C'est un petit changement de code dans `RebirthService.Request`, derrière un interrupteur.
   - Il ferme le raccourci du vol entre joueurs et celui des acheteurs de chance (section 4, points 3 et 4).

   V0 : oui.
3. **Clément : les objets des rangs 5 à 10.**
   - Rangs 5 et 6 (Star Trophy, Neon Guitar) : il faut retourner dans la zone 3 ou 4 pour environ 150 colis (1 sur 149 à 168).
     - C'est environ 5 h de chasse chacun, mesuré avec les montants d'aujourd'hui, où l'argent ne freine plus (4 h 50 et 5 h 01).
     - Avec A, cette chasse se fait pendant que l'argent monte.
   - Rang 7 (Dragon Egg) : souvent déjà en main. La Légendaire de zone 5 est gardée quand un objet de zone 6 la remplace sur son présentoir (écart médian de 12 min avec les montants d'aujourd'hui).
   - Rangs 8 à 10 : il faut trois Golden Pigeon (Mythique, 1 sur 433 colis de zone 6).

   Garder tel quel (V0, sa liste du 14/11), ou varier les rangs 8 à 10 ?

À noter :

- tous les montants dépassent 2^53 (9Qa). Ce risque est déjà sur la liste de sortie. Une comparaison « argent ≥ coût » reste juste en nombre flottant : seuls les derniers dollars se perdent ;
- `PlayTimeMinutes` de `Config/Rebirths` garde les temps de la table 1 : aucun code ne le lit.
