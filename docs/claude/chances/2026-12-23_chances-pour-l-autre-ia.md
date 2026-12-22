# Steal a Shop : la chance (« Luck ») sur la meilleure caisse, et la caisse exclusive

Document autonome pour une IA qui ne connaît ni le jeu ni son code. Mesures de la nuit du 22 au 23/12 sur le vrai code du jeu. Rien n'a été modifié. Les questions sont en section 8.

## 0. À lire d'abord : le problème posé le 18/12 à midi n'existe plus

La question de départ était : « sur la meilleure caisse d'une zone, ×3 Luck, Server Luck et ×2 permanent ne changent que le poids, pas la rareté ; et la caisse exclusive plafonne dès ×2,5 ».

- **C'était vrai le 18/12 à midi.** Zone 3, caisse Rare : 66,8 % de Rare, avec ou sans achat.
- **Ce n'est plus vrai depuis le 18/12 au soir.** Cantin, qui décide du jeu, a validé une nouvelle règle de Luck, en ligne depuis. Même caisse avec ×3 Luck : **77,7 %**.
- **Mesuré** : 21 caisses × 7 combinaisons d'achats × 5 résultats de crochetage = 735 cas, **aucun sans effet sur la rareté**, et la chance d'avoir mieux ne baisse jamais.
- **La caisse exclusive n'a plus de plafond.** À ×5, son meilleur objet passe de 1 % à 5 %.

Il reste donc deux questions de réglage : l'effet sur la meilleure caisse est-il assez fort, et la caisse exclusive est-elle devenue trop généreuse ?

## 1. Le jeu en 15 lignes

1. Jeu Roblox à 6 joueurs par serveur, où l'on braque des magasins.
2. Le joueur s'entraîne sur un tapis (vitesse) et achète des armes (dégâts) avec l'argent du jeu.
3. Il casse la vitrine d'un magasin et ouvre **une** caisse du rayon. Il en sort un objet.
4. Il échappe au vigile, expose l'objet dans sa boutique et touche de l'argent chaque seconde.
5. Il y a 6 zones de magasins, de plus en plus dures et riches.
6. Raretés, dans l'ordre : Commun, Peu commun, Rare, Épique, Légendaire, Mythique, Secret, Divin.
7. Chaque zone n'a que certaines raretés : zone 1 Commun et Peu commun ; zones 2 et 3 jusqu'à Rare ; zone 4 jusqu'à Épique ; zone 5 de Peu commun à Légendaire ; zone 6 de Rare à Secret.
8. La **caisse** a elle-même une rareté, visible sur le rayon. Une caisse Rare donne surtout du Rare, parfois moins, parfois plus.
9. La **meilleure caisse** d'une zone est celle de sa plus haute rareté. Aucun objet de la zone n'est au-dessus d'elle.
10. L'objet a un poids tiré au hasard : 100 kg rapporte 10 fois plus que 10 kg.
11. Il peut avoir une mutation (Shiny, Gold… Rainbow) qui multiplie aussi son revenu.
12. Un cran de rareté vaut ×25 en revenu, une zone de plus vaut ×10.
13. Pendant l'ouverture, un mini-jeu de **crochetage** donne 0 à 4 réussites. Il améliore les chances ; sans la compétence, c'est 0/4.
14. La **Luck** améliore la rareté, le poids et les mutations. Elle s'achète en Robux (R$).
15. La **caisse exclusive** est un produit Robux à part (99 R$, 249 les 3, 799 les 10) : objets introuvables ailleurs, à tirage au hasard.

## 2. Les règles exactes

### 2.1 Les sources de Luck

| Source | Valeur | Prix et durée | Agit sur |
| --- | --- | --- | --- |
| ×2 Luck | 2 | 199 R$, pour toujours | l'acheteur |
| ×3 Luck | 3 | 79 R$, 30 min ; un rachat ajoute du temps, pas de force | l'acheteur |
| Server Luck ×2, ×4, ×8 | 2, 4 ou 8 | 19, 49, 99 R$, 30 min | tout le serveur, et aussi la rareté des caisses mises en rayon |

**S = la somme des sources actives** (×2 et ×3 = 5 ; avec Server ×8 = 13), ou 1 sans rien. Rien ne se multiplie et il n'y a pas de plafond.

Les offres Server Luck sont retirées de la vente dans la prochaine mise à jour (décidé le 22/12). Une Server Luck déjà payée est servie. **Le maximum achetable sera alors S = 5.** Un événement gratuit, Luck Rush, ajoute parfois 3 pour les caisses des rayons ; un administrateur peut aussi ajouter un bonus.

### 2.2 Rareté de l'objet dans une caisse de rayon

Luck utile : **x = (S − 1) + c**, avec c = 0,6 / 0,7 / 0,8 / 0,9 / 1 pour 0 à 4 réussites au crochetage. Un joueur gratuit à 4/4 a x = 1 : c'est la référence d'équilibrage.

Poids de base (ligne = caisse, colonne = objet) :

| Caisse | Commun | Peu commun | Rare | Épique | Légendaire | Mythique | Secret |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Commun | 88,841 | 9 | 1,8 | 0,3 | 0,05 | 0,008 | 0,001 |
| Peu commun | 23 | 64,29 | 10 | 2,3 | 0,34 | 0,06 | 0,01 |
| Rare | 8,3 | 21 | 58,94 | 9,3 | 2,1 | 0,31 | 0,05 |
| Épique | 3 | 8 | 20 | 57,6 | 9,1 | 2 | 0,3 |
| Légendaire | 2 | 3 | 8 | 20 | 56 | 9 | 2 |
| Mythique | 1 | 2 | 3 | 8 | 20 | 57 | 9 |
| Secret | 0,5 | 1 | 2 | 3,5 | 8,5 | 22 | 62,5 |

1. Une rareté absente de la zone passe à 0.
2. Au-dessus de la caisse : poids × 1,66 × x, puis × 0,05 par cran.
3. **Sous la caisse : poids × x^(−0,5).** C'est la règle ajoutée le 18/12 au soir. Sur la meilleure caisse, elle est la seule à agir.
4. On ramène le total à 100 %.

Exemple, caisse Rare de la zone 3, ×3 Luck à 4/4 (x = 3) : Commun 8,3 ÷ √3 = 4,79 ; Peu commun 21 ÷ √3 = 12,12 ; Rare 58,94. Total 75,86, donc 77,7 % de Rare.

### 2.3 Poids et mutations

La Luck agit aussi sur eux, sur toutes les caisses :

| À 4/4 | Sans achat | Avec ×3 Luck |
| --- | --- | --- |
| Objet de 250 kg ou plus | 6,4 % | 11,2 % |
| Objet avec une mutation | 14,2 % | 42,6 % |

## 3. Ce que l'achat change sur la meilleure caisse

### 3.1 Chance d'obtenir la rareté de la caisse

| Zone | Meilleure caisse | Fréquence en rayon | 0/4, rien | 0/4, ×2 | 0/4, ×3 | 0/4, ×2 et ×3 | 4/4, rien | 4/4, ×2 | 4/4, ×3 | 4/4, ×2 et ×3 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Peu commun | 1 sur 33 | 68,4 % | 78,0 % | 81,8 % | 85,7 % | 73,7 % | 79,8 % | 82,9 % | 86,2 % |
| 2 | Rare | 1 sur 83 | 60,9 % | 71,8 % | 76,4 % | 81,2 % | 66,8 % | 74,0 % | 77,7 % | 81,8 % |
| 3 | Rare | 1 sur 50 | 60,9 % | 71,8 % | 76,4 % | 81,2 % | 66,8 % | 74,0 % | 77,7 % | 81,8 % |
| 4 | Épique | 1 sur 36 | 59,0 % | 70,2 % | 75,0 % | 79,9 % | 65,0 % | 72,4 % | 76,3 % | 80,6 % |
| 5 | Légendaire | 1 sur 36 | 58,3 % | 69,6 % | 74,4 % | 79,5 % | 64,4 % | 71,9 % | 75,8 % | 80,2 % |
| 6 | Secret | 1 sur 2 222 | 57,4 % | 68,7 % | 73,7 % | 78,8 % | 63,5 % | 71,1 % | 75,0 % | 79,5 % |

- ×3 Luck ajoute 9 à 12 points à 4/4, et 13 à 16 points à 0/4.
- La meilleure caisse est rare en rayon : 3 % des caisses au plus, et 1 sur 2 222 en zone 6.
- Pour le contenu d'une caisse, Server ×2 donne exactement la même chose que ×2 Luck. Toutes les caisses et toutes les sommes sont en annexe.

### 3.2 Revenu moyen de l'objet sorti (en $ par seconde, à 4/4)

| Zone | Sans achat | Avec ×3 Luck | Gain total | dont rareté | dont poids et mutations | Revenu médian |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 558 | 1,81 k | ×3,25 | ×1,10 | ×2,94 | 40 → 66 |
| 2 | 107 k | 364 k | ×3,40 | ×1,15 | ×2,94 | 7,04 k → 12,4 k |
| 3 | 1,07 M | 3,64 M | ×3,40 | ×1,15 | ×2,94 | 70,4 k → 124 k |
| 4 | 227 M | 778 M | ×3,43 | ×1,17 | ×2,94 | 14,5 M → 26,1 M |
| 5 | 56,2 G | 193 G | ×3,44 | ×1,17 | ×2,94 | 3,55 G → 6,45 G |
| 6 | 346 T | 1,20 Qa | ×3,46 | ×1,18 | ×2,94 | 21,2 T → 39,5 T |

k = millier, M = million, G = milliard, T = billion, Qa = billiard. Le gain total est la rareté multipliée par le reste.

**L'essentiel du gain vient du poids et des mutations, pas de la rareté.** Les moyennes sont tirées par quelques objets énormes : le revenu médian, plus proche de ce que vit un joueur, monte de 64 à 86 %.

### 3.3 Où l'achat ne change rien à la rareté

- **Caisses de rayon : nulle part.**
- **Caisses d'événement** (camion, fourgon blindé, tour) : la rareté de la caisse y est un minimum garanti. Une caisse Secret donne donc déjà 100 % de Secret selon le tirage de base, et la Luck n'y change que le poids et les mutations.
- **×3 Luck racheté pendant qu'il tourne** : 30 min de plus, aucune chance de plus.

### 3.4 Ce que l'écran affiche

Avant l'achat, le bouton « Odds » ouvre deux colonnes, WITHOUT et WITH (sans et avec ce boost). Pour ×3 Luck, zone 3, caisse Rare, onglet « Lockpick 4/4 » :

| Ligne | WITHOUT | WITH |
| --- | --- | --- |
| Rare | 66.7948% | 77.6998% |
| Uncommon | 23.799% | 15.983% |
| Common | 9.4062% | 6.3172% |

- L'onglet ouvert par défaut est 0/4 : 60.91% puis 76.4356%.
- L'écran montre aussi les mutations, les classes de poids et la somme (« Luck bonuses add up: ×1 without → ×3 with »).
- Il utilise les mêmes fonctions que le tirage du serveur. J'ai refait 1 800 000 tirages de rareté avec la fonction du serveur sur les six meilleures caisses : écart maximal 0,2 point, soit le bruit normal.
- Règle Roblox pour les objets payants au hasard : chances exactes montrées avant l'achat, effet chiffré des boosts expliqué, chances à jour quand un boost est actif. Pour ces chances-là, l'écran suit cette règle.
- À part : à l'ouverture, la mention « 1 IN N » donne la rareté de l'objet **à la référence**, sans les boosts du joueur. À S = 5, un Golden Planet affiche 1 sur 100 alors que l'acheteur avait 1 chance sur 20. C'est un choix du jeu, mais il peut prêter à confusion.

## 4. La caisse exclusive

Règle actuelle : chaque case au-dessus de la plus basse est multipliée par S, et ce gain est pris sur la rareté la plus basse. Quand elle est vide, on prend sur la suivante. Ni le crochetage ni les événements ne comptent. La Luck n'y change pas le poids.

| Objet | Rareté | S = 1 | S = 2 | S = 3 | S = 5 | S = 13 |
| --- | --- | --- | --- | --- | --- | --- |
| Disco Ball | Épique | 30 % | 10 % | 0 % | 0 % | 0 % |
| Golden Gramophone | Épique | 30 % | 10 % | 0 % | 0 % | 0 % |
| Golden Rocket | Légendaire | 25 % | 50 % | 55 % | 25 % | 0 % |
| Crystal Skull | Mythique | 10 % | 20 % | 30 % | 50 % | 35 % |
| Neon Jukebox | Secret | 4 % | 8 % | 12 % | 20 % | 52 % |
| Golden Planet | Divin | 1 % | 2 % | 3 % | 5 % | 13 % |
| **Revenu moyen à 10 kg** | | 2,27 T | 4,55 T | 6,82 T | 11,4 T | 29,2 T |

- **La valeur moyenne d'une caisse suit S exactement** : ×2, ×3, ×5. Avant le 18/12 au soir, elle s'arrêtait à ×2,5.
- Les deux Épiques ne sortent plus dès ×2,5. C'était déjà le cas avant ; c'est favorable à l'acheteur.
- Avec les 10 caisses à 799 R$, un Golden Planet coûte en moyenne 7 990 R$ sans Luck, 2 663 R$ à ×3 et 1 598 R$ à ×5, sans compter le prix de la Luck.
- **Conséquence** : une dose ×3 à 79 R$ triple la valeur de toutes les caisses achetées pendant 30 min.
- À 10 kg, même l'objet le plus faible rapporte 494 M par seconde, contre 10 M en moyenne pour la meilleure caisse de la zone 4. La caisse dépasse donc déjà les quatre premières zones, avec ou sans Luck.
- Une version à 5 objets est prête mais éteinte : Disco Ball 60, Golden Gramophone (devenu Légendaire) 25, puis 10 / 4 / 1. Elle donne le même revenu moyen et les mêmes chances par rareté.

## 5. Les options

Les options A, B et C portent sur la meilleure caisse et s'excluent. L'option D porte sur la caisse exclusive et peut s'ajouter à l'une d'elles.

- **A. Garder** la règle actuelle.
- **B. Renforcer** : sur la meilleure caisse, pour x au-dessus de 1, les raretés du dessous sont multipliées par x^(−1) au lieu de x^(−0,5).
- **C. Dépasser la zone** : avec un achat seulement, la meilleure caisse peut donner la rareté juste au-dessus (poids de la table × 0,05 × 1,66 × (S − 1)). L'objet vient de la première zone où cette rareté existe. Sans effet en zone 6, car il n'existe aucun objet Divin de rayon.
- **D. Adoucir la caisse exclusive** : chaque case × S^(0,3 × nombre de crans au-dessus d'Épique). Plus aucune case ne tombe à 0.

### 5.1 Meilleure caisse, joueur à 4/4 avec ×3 Luck

| Zone | Rareté : gratuit | A | B | C | Revenu moyen : gratuit | A | B | C |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 73,7 % | 82,9 % | 89,3 % | 81,1 % + 2,10 % au-dessus | 558 | 1,81 k | 1,93 k | 11,5 k |
| 2 | 66,8 % | 77,7 % | 85,8 % | 76,2 % + 2,00 % au-dessus | 107 k | 364 k | 400 k | 20,5 M |
| 3 | 66,8 % | 77,7 % | 85,8 % | 76,2 % + 2,00 % au-dessus | 1,07 M | 3,64 M | 4,00 M | 23,7 M |
| 4 | 65,0 % | 76,3 % | 84,8 % | 74,8 % + 1,96 % au-dessus | 227 M | 778 M | 861 M | 5,72 G |
| 5 | 64,4 % | 75,8 % | 84,4 % | 74,3 % + 1,98 % au-dessus | 56,2 G | 193 G | 214 G | 1,44 T |
| 6 | 63,5 % | 75,0 % | 83,9 % | 75,0 % + 0,00 % au-dessus | 346 T | 1,20 Qa | 1,33 Qa | 1,20 Qa |

### 5.2 Revenu moyen d'une caisse prise au hasard en rayon, à 4/4

A est comparée au joueur gratuit ; B et C sont l'écart avec A.

| Zone | Gratuit | ×3 : A | ×3 : B | ×3 : C | ×2 et ×3 : A | ×2 et ×3 : B | ×2 et ×3 : C |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 113 | ×3,25 | +1,0 % | +79 % | ×6,56 | +1,0 % | +149 % |
| 2 | 3,69 k | ×3,95 | +3,0 % | +1 660 % | ×8,92 | +2,8 % | +2 828 % |
| 3 | 71,0 k | ×4,15 | +2,5 % | +136 % | ×9,62 | +2,2 % | +226 % |
| 4 | 9,45 M | ×3,89 | +6,4 % | +377 % | ×8,52 | +6,2 % | +663 % |
| 5 | 2,33 G | ×3,90 | +6,5 % | +384 % | ×8,56 | +6,3 % | +676 % |
| 6 | 461 G | ×4,57 | +2,9 % | 0 | ×11,13 | +2,6 % | 0 |

Les fortes hausses de C viennent d'un gros lot très rare : avec ×3 Luck, une caisse de rayon sur 2 500 en zone 3, une sur 4 200 en zone 2.

### 5.3 Durée pour finir chaque zone

Simulateur du projet, joueur moyen, 101 parties, temps médian de jeu. « Finir » une zone = réussir le premier braquage de la suivante. Pour la zone 6 : acheter tout l'arbre de compétences.

| Joueur | Option | Zone 1 | Zone 2 | Zone 3 | Zone 4 | Zone 5 | Zone 6 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Sans Robux | A, B, C | 4 min | 11 min | 34 min | 5 h 00 | 14 h 14 | 105 h |
| ×2 Luck | A | 4 min | 9 min | 31 min | 3 h 46 | 10 h 46 | 47 h |
| | B | 4 min | 9 min | 31 min | 3 h 45 | 10 h 30 | 48 h |
| | C | 4 min | 9 min | 31 min | 3 h 44 | 10 h 30 | 47 h |
| ×3 Luck en continu | A | 4 min | 8 min | 31 min | 3 h 34 | 8 h 45 | 21 h 35 |
| | B | 4 min | 8 min | 31 min | 3 h 34 | 8 h 35 | 20 h 23 |
| | C | 4 min | 8 min | 31 min | 3 h 31 | 8 h 40 | 21 h 35 |
| ×2 et ×3 en continu | A | 5 min | 7 min | 30 min | 2 h 55 | 6 h 20 | 9 h 56 |
| | B | 5 min | 7 min | 30 min | 2 h 50 | 6 h 13 | 10 h 17 |
| | C | 5 min | 7 min | 30 min | 2 h 53 | 6 h 13 | 10 h 08 |

**Les écarts entre A, B et C sont dans le bruit du simulateur** : la meilleure caisse est trop rare pour changer le rythme d'une partie. La caisse exclusive n'est pas simulée, donc D n'a pas de durée.

### 5.4 Caisse exclusive : D comparée au reste

Six chances dans l'ordre du tableau de la section 4.

| Règle | S = 2 | S = 3 | S = 5 | Revenu moyen à S = 5 |
| --- | --- | --- | --- | --- |
| Actuelle | 10 / 10 / 50 / 20 / 8 / 2 | 0 / 0 / 55 / 30 / 12 / 3 | 0 / 0 / 25 / 50 / 20 / 5 | 11,4 T |
| Avant le 18/12 au soir (plafond ×2,5) | 10 / 10 / 50 / 20 / 8 / 2 | 0 / 0 / 62,5 / 25 / 10 / 2,5 | comme S = 3 | 5,68 T |
| D, adoucie | 25,9 / 25,9 / 26,6 / 13,1 / 6,5 / 2,0 | 23,3 / 23,3 / 27,0 / 15,0 / 8,4 / 2,9 | 19,9 / 19,9 / 26,9 / 17,4 / 11,3 / 4,6 | 9,76 T |

D garde presque la même chance de Divin, mais redonne 40 à 47 % d'Épiques à un acheteur à ×3 ou ×5, qui n'en reçoit aucun aujourd'hui. C'est une baisse nette d'une offre déjà vendue.

### 5.5 Bilan

| | A. Garder | B. Renforcer | C. Dépasser la zone | D. Adoucir l'exclusive |
| --- | --- | --- | --- | --- |
| Joueur sans Robux | inchangé | inchangé | inchangé, mais voit une chance qu'il n'a pas | inchangé |
| Effet pour l'acheteur | +9 à +12 points (×3, 4/4) | +16 à +20 points | un gros lot très rare | moins bon à ×2 et plus |
| Achat trop fort ? | non : à ×3 en continu, zone 6 atteinte en 12 h 46 au lieu de 19 h 54 (médianes) | risque faible : 1 à 7 % de revenu moyen en plus avec ×3 | risque élevé : un objet valant 250 à 2 500 fois ceux de la meilleure caisse, réservé aux payeurs | réduit le cumul Luck et caisse |
| Textes à changer | aucun pour le joueur | aucun ; l'écran Odds se recalcule | carte ×3 Luck, carte ×2 Luck, écran Odds, règle des raretés par zone | cases de la caisse (recalculées) et annonce aux acheteurs |
| Travail | aucun | une règle, tests à adapter | règle, écran, cote, tests | une règle, tests à adapter |

## 6. Recommandation de l'auteur

**A, et garder la caisse exclusive telle quelle.**

- La règle du 18/12 au soir a corrigé les deux défauts. Il n'y a plus rien de cassé.
- B et C ne changent pas le rythme du jeu de façon mesurable ; D n'est pas simulée.
- Cantin a écrit le 18/12 vouloir un système où « chaque bonus supplémentaire apporte un véritable avantage », sans plafond artificiel, et accepte qu'un gros acheteur obtienne des objets hors norme.
- D reprendrait de la valeur à des achats déjà faits, dont ×2 Luck, vendu « pour toujours ».

**Si les joueurs ne sentent pas l'effet : B.** Il ne touche pas les joueurs gratuits et coûte peu. **C est à écarter.**

À surveiller avec les ventes réelles : la part des caisses exclusives achetées pendant une dose ×3, et le nombre de Golden Planet en circulation.

## 7. Ce qui ne se rediscute pas

- Les sources de Luck s'additionnent, sans multiplication ni plafond.
- Un joueur gratuit à 4/4 garde exactement ses chances actuelles.
- Une rareté absente d'une zone n'y sort pas d'une caisse de rayon (l'option C demanderait de lever cette règle).
- Les chances affichées doivent être celles du tirage.
- Un achat déjà vendu ne perd pas de valeur sans l'accord explicite de Cantin.

## 8. Questions

1. Le gain de rareté de la meilleure caisse (66,8 % → 77,7 % en zone 3 avec ×3) est-il assez visible pour un joueur, sachant que l'essentiel du gain vient du poids et des mutations ?
2. Entre A et B, laquelle choisis-tu ? Si B, quel exposant entre 0,5 et 1, et faut-il l'appliquer à toutes les caisses ou seulement à la meilleure ?
3. Vois-tu une erreur dans la règle x = (S − 1) + c, ou un cas où un achat donnerait moins que son étiquette ?
4. La caisse exclusive dont la valeur moyenne suit exactement S est-elle saine, alors qu'une dose à 79 R$ triple des caisses à 799 R$ ? Garder, adoucir (D), ou autre règle qui ne retire rien aux acheteurs actuels ?
5. Faut-il montrer à l'ouverture la vraie chance de l'acheteur, en plus ou à la place du « 1 IN N » de référence ?
6. L'écran Odds s'ouvre sur « 0/4 » au crochetage. Est-ce le bon choix, ou faut-il ouvrir sur le niveau habituel du joueur ?
7. Quelles deux ou trois mesures suivre en vrai pour savoir si la Luck est trop forte ou trop faible ?

Réponds avec des nombres dès que possible, et signale toute hypothèse.

## 9. Limites de ces mesures

- Chances et revenus sont calculés exactement avec les vrais modules du jeu, hors de Roblox Studio. Les tirages du serveur n'ont été rejoués que sur les meilleures caisses et la caisse exclusive.
- Les options B, C et D sont des calculs ajoutés par-dessus : elles ne sont pas codées.
- Durées : un simulateur, pas de vrais joueurs. Le crochetage y suit une hypothèse (85, 70, 50 et 30 % de réussite aux quatre tests). Server Luck n'y est pas simulée. Dans quelques parties, une zone est franchie sans braquage ; son heure d'ouverture est alors prise.
- Non vérifiés : les descriptions écrites sur le site de Roblox, l'écran en jeu, un éventuel réglage à distance sur les serveurs en ligne, et toute donnée de vente ou d'usage.

## Annexe 1. Toutes les caisses, crochetage 4/4 (en %)

Colonnes = S, la somme des sources actives. ×2 : ×2 Luck ou Server ×2. ×3 : ×3 Luck. ×4 : Server ×4 (ou ×2 Luck et Server ×2). ×5 : ×2 et ×3 Luck. ×8 : Server ×8. ×10 : ×2 Luck et Server ×8. ×11 : ×3 Luck et Server ×8. ×13 : les trois. Les autres sommes se calculent avec la règle 2.2.

| Zone et caisse | Rareté de l'objet | ×1 (rien) | ×2 | ×3 | ×4 | ×5 | ×8 | ×10 | ×11 | ×13 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Z1 · caisse Peu commun (3,00 % du rayon) | Peu commun | 73,7 | 79,8 | 82,9 | 84,8 | 86,2 | 88,8 | 89,8 | 90,3 | 91,0 |
|  | Commun | 26,3 | 20,2 | 17,1 | 15,2 | 13,8 | 11,2 | 10,2 | 9,74 | 9,03 |
| Z1 · caisse Commun (97,0 % du rayon) | Peu commun | 0,834 | 1,65 | 2,46 | 3,25 | 4,03 | 6,30 | 7,76 | 8,47 | 9,85 |
|  | Commun | 99,2 | 98,3 | 97,5 | 96,7 | 96,0 | 93,7 | 92,2 | 91,5 | 90,1 |
| Z2 · caisse Rare (1,20 % du rayon) | Rare | 66,8 | 74,0 | 77,7 | 80,1 | 81,8 | 85,1 | 86,4 | 87,0 | 87,9 |
|  | Peu commun | 23,8 | 18,6 | 16,0 | 14,3 | 13,0 | 10,7 | 9,74 | 9,34 | 8,68 |
|  | Commun | 9,41 | 7,37 | 6,32 | 5,64 | 5,15 | 4,23 | 3,85 | 3,69 | 3,43 |
| Z2 · caisse Peu commun (24,8 % du rayon) | Rare | 0,942 | 2,02 | 3,11 | 4,20 | 5,27 | 8,40 | 10,4 | 11,4 | 13,2 |
|  | Peu commun | 73,0 | 78,2 | 80,3 | 81,3 | 81,7 | 81,3 | 80,5 | 80,0 | 78,9 |
|  | Commun | 26,1 | 19,8 | 16,6 | 14,5 | 13,1 | 10,3 | 9,11 | 8,63 | 7,83 |
| Z2 · caisse Commun (74,0 % du rayon) | Rare | 0,008 | 0,017 | 0,025 | 0,033 | 0,040 | 0,063 | 0,078 | 0,085 | 0,098 |
|  | Peu commun | 0,834 | 1,65 | 2,46 | 3,25 | 4,03 | 6,30 | 7,75 | 8,46 | 9,84 |
|  | Commun | 99,2 | 98,3 | 97,5 | 96,7 | 95,9 | 93,6 | 92,2 | 91,5 | 90,1 |
| Z3 · caisse Rare (2,00 % du rayon) | Rare | 66,8 | 74,0 | 77,7 | 80,1 | 81,8 | 85,1 | 86,4 | 87,0 | 87,9 |
|  | Peu commun | 23,8 | 18,6 | 16,0 | 14,3 | 13,0 | 10,7 | 9,74 | 9,34 | 8,68 |
|  | Commun | 9,41 | 7,37 | 6,32 | 5,64 | 5,15 | 4,23 | 3,85 | 3,69 | 3,43 |
| Z3 · caisse Peu commun (65,0 % du rayon) | Rare | 0,942 | 2,02 | 3,11 | 4,20 | 5,27 | 8,40 | 10,4 | 11,4 | 13,2 |
|  | Peu commun | 73,0 | 78,2 | 80,3 | 81,3 | 81,7 | 81,3 | 80,5 | 80,0 | 78,9 |
|  | Commun | 26,1 | 19,8 | 16,6 | 14,5 | 13,1 | 10,3 | 9,11 | 8,63 | 7,83 |
| Z3 · caisse Commun (33,0 % du rayon) | Rare | 0,008 | 0,017 | 0,025 | 0,033 | 0,040 | 0,063 | 0,078 | 0,085 | 0,098 |
|  | Peu commun | 0,834 | 1,65 | 2,46 | 3,25 | 4,03 | 6,30 | 7,75 | 8,46 | 9,84 |
|  | Commun | 99,2 | 98,3 | 97,5 | 96,7 | 95,9 | 93,6 | 92,2 | 91,5 | 90,1 |
| Z4 · caisse Épique (2,80 % du rayon) | Épique | 65,0 | 72,4 | 76,3 | 78,8 | 80,6 | 84,0 | 85,5 | 86,0 | 87,0 |
|  | Rare | 22,6 | 17,8 | 15,3 | 13,7 | 12,5 | 10,3 | 9,38 | 9,01 | 8,38 |
|  | Peu commun | 9,03 | 7,11 | 6,12 | 5,47 | 5,01 | 4,13 | 3,75 | 3,60 | 3,35 |
|  | Commun | 3,39 | 2,67 | 2,29 | 2,05 | 1,88 | 1,55 | 1,41 | 1,35 | 1,26 |
| Z4 · caisse Rare (21,2 % du rayon) | Épique | 0,867 | 1,90 | 2,96 | 4,03 | 5,08 | 8,18 | 10,2 | 11,1 | 13,0 |
|  | Rare | 66,2 | 72,6 | 75,4 | 76,9 | 77,7 | 78,1 | 77,6 | 77,3 | 76,4 |
|  | Peu commun | 23,6 | 18,3 | 15,5 | 13,7 | 12,4 | 9,84 | 8,75 | 8,30 | 7,55 |
|  | Commun | 9,32 | 7,23 | 6,13 | 5,41 | 4,89 | 3,89 | 3,46 | 3,28 | 2,99 |
| Z4 · caisse Peu commun (37,5 % du rayon) | Épique | 0,011 | 0,023 | 0,036 | 0,048 | 0,061 | 0,096 | 0,119 | 0,130 | 0,152 |
|  | Rare | 0,942 | 2,02 | 3,11 | 4,19 | 5,27 | 8,39 | 10,4 | 11,3 | 13,2 |
|  | Peu commun | 72,9 | 78,2 | 80,3 | 81,2 | 81,6 | 81,2 | 80,4 | 79,9 | 78,8 |
|  | Commun | 26,1 | 19,8 | 16,6 | 14,5 | 13,1 | 10,3 | 9,10 | 8,62 | 7,82 |
| Z4 · caisse Commun (38,5 % du rayon) | Épique | 0,000 | 0,000 | 0,000 | 0,000 | 0,000 | 0,001 | 0,001 | 0,001 | 0,001 |
|  | Rare | 0,008 | 0,017 | 0,025 | 0,033 | 0,040 | 0,063 | 0,078 | 0,085 | 0,098 |
|  | Peu commun | 0,834 | 1,65 | 2,46 | 3,25 | 4,03 | 6,30 | 7,75 | 8,46 | 9,84 |
|  | Commun | 99,2 | 98,3 | 97,5 | 96,7 | 95,9 | 93,6 | 92,2 | 91,5 | 90,1 |
| Z5 · caisse Légendaire (2,80 % du rayon) | Légendaire | 64,4 | 71,9 | 75,8 | 78,3 | 80,2 | 83,6 | 85,1 | 85,7 | 86,7 |
|  | Épique | 23,0 | 18,1 | 15,6 | 14,0 | 12,8 | 10,6 | 9,61 | 9,23 | 8,59 |
|  | Rare | 9,20 | 7,26 | 6,25 | 5,59 | 5,12 | 4,22 | 3,84 | 3,69 | 3,43 |
|  | Peu commun | 3,45 | 2,72 | 2,34 | 2,10 | 1,92 | 1,58 | 1,44 | 1,38 | 1,29 |
| Z5 · caisse Épique (21,0 % du rayon) | Légendaire | 0,875 | 1,91 | 2,98 | 4,05 | 5,11 | 8,22 | 10,2 | 11,2 | 13,1 |
|  | Épique | 66,7 | 73,0 | 75,8 | 77,2 | 77,9 | 78,3 | 77,8 | 77,5 | 76,6 |
|  | Rare | 23,2 | 17,9 | 15,2 | 13,4 | 12,1 | 9,62 | 8,55 | 8,11 | 7,38 |
|  | Peu commun | 9,26 | 7,17 | 6,07 | 5,36 | 4,84 | 3,85 | 3,42 | 3,24 | 2,95 |
| Z5 · caisse Rare (37,5 % du rayon) | Légendaire | 0,011 | 0,023 | 0,036 | 0,048 | 0,060 | 0,096 | 0,119 | 0,130 | 0,151 |
|  | Épique | 0,956 | 2,05 | 3,15 | 4,26 | 5,34 | 8,50 | 10,5 | 11,5 | 13,4 |
|  | Rare | 73,0 | 78,2 | 80,3 | 81,2 | 81,6 | 81,2 | 80,3 | 79,8 | 78,7 |
|  | Peu commun | 26,0 | 19,7 | 16,5 | 14,5 | 13,0 | 10,2 | 9,05 | 8,57 | 7,77 |
| Z5 · caisse Peu commun (38,7 % du rayon) | Légendaire | 0,000 | 0,000 | 0,000 | 0,000 | 0,001 | 0,001 | 0,001 | 0,001 | 0,001 |
|  | Épique | 0,015 | 0,029 | 0,043 | 0,056 | 0,070 | 0,108 | 0,131 | 0,143 | 0,165 |
|  | Rare | 1,27 | 2,52 | 3,73 | 4,91 | 6,06 | 9,35 | 11,4 | 12,4 | 14,3 |
|  | Peu commun | 98,7 | 97,5 | 96,2 | 95,0 | 93,9 | 90,5 | 88,4 | 87,4 | 85,5 |
| Z6 · caisse Secret (0,045 % du rayon) | Secret | 63,5 | 71,1 | 75,0 | 77,6 | 79,5 | 83,1 | 84,6 | 85,2 | 86,2 |
|  | Mythique | 22,3 | 17,7 | 15,3 | 13,7 | 12,5 | 10,3 | 9,42 | 9,04 | 8,42 |
|  | Légendaire | 8,63 | 6,83 | 5,89 | 5,28 | 4,84 | 3,99 | 3,64 | 3,49 | 3,25 |
|  | Épique | 3,55 | 2,81 | 2,43 | 2,17 | 1,99 | 1,64 | 1,50 | 1,44 | 1,34 |
|  | Rare | 2,03 | 1,61 | 1,39 | 1,24 | 1,14 | 0,940 | 0,856 | 0,822 | 0,765 |
| Z6 · caisse Mythique (0,420 % du rayon) | Secret | 0,842 | 1,86 | 2,91 | 3,96 | 5,01 | 8,08 | 10,1 | 11,0 | 12,9 |
|  | Mythique | 64,2 | 70,9 | 73,9 | 75,5 | 76,4 | 77,1 | 76,7 | 76,4 | 75,7 |
|  | Légendaire | 22,5 | 17,6 | 15,0 | 13,2 | 12,0 | 9,56 | 8,52 | 8,09 | 7,37 |
|  | Épique | 9,01 | 7,03 | 5,99 | 5,30 | 4,80 | 3,83 | 3,41 | 3,23 | 2,95 |
|  | Rare | 3,38 | 2,64 | 2,25 | 1,99 | 1,80 | 1,43 | 1,28 | 1,21 | 1,10 |
| Z6 · caisse Légendaire (24,2 % du rayon) | Secret | 0,010 | 0,021 | 0,033 | 0,045 | 0,057 | 0,092 | 0,115 | 0,125 | 0,147 |
|  | Mythique | 0,881 | 1,93 | 3,01 | 4,09 | 5,17 | 8,31 | 10,3 | 11,3 | 13,2 |
|  | Légendaire | 66,1 | 72,4 | 75,2 | 76,7 | 77,5 | 77,8 | 77,3 | 77,0 | 76,1 |
|  | Épique | 23,6 | 18,3 | 15,5 | 13,7 | 12,4 | 9,83 | 8,73 | 8,29 | 7,54 |
|  | Rare | 9,44 | 7,32 | 6,21 | 5,48 | 4,95 | 3,93 | 3,49 | 3,32 | 3,02 |
| Z6 · caisse Épique (36,4 % du rayon) | Secret | 0,000 | 0,000 | 0,000 | 0,000 | 0,000 | 0,001 | 0,001 | 0,001 | 0,001 |
|  | Mythique | 0,011 | 0,023 | 0,035 | 0,047 | 0,059 | 0,094 | 0,116 | 0,127 | 0,148 |
|  | Légendaire | 0,964 | 2,06 | 3,17 | 4,28 | 5,37 | 8,54 | 10,6 | 11,5 | 13,4 |
|  | Épique | 73,5 | 78,6 | 80,6 | 81,5 | 81,9 | 81,4 | 80,5 | 80,0 | 78,8 |
|  | Rare | 25,5 | 19,3 | 16,2 | 14,2 | 12,7 | 9,99 | 8,84 | 8,37 | 7,59 |
| Z6 · caisse Rare (38,9 % du rayon) | Secret | 0,000 | 0,000 | 0,000 | 0,000 | 0,000 | 0,000 | 0,000 | 0,000 | 0,000 |
|  | Mythique | 0,000 | 0,000 | 0,000 | 0,000 | 0,001 | 0,001 | 0,001 | 0,001 | 0,001 |
|  | Légendaire | 0,015 | 0,029 | 0,043 | 0,056 | 0,069 | 0,107 | 0,131 | 0,142 | 0,164 |
|  | Épique | 1,29 | 2,55 | 3,78 | 4,97 | 6,14 | 9,47 | 11,6 | 12,6 | 14,5 |
|  | Rare | 98,7 | 97,4 | 96,2 | 95,0 | 93,8 | 90,4 | 88,3 | 87,3 | 85,3 |

## Annexe 2. Toutes les caisses, crochetage 0/4 ou sans la compétence (en %)

| Zone et caisse | Rareté de l'objet | ×1 (rien) | ×2 | ×3 | ×4 | ×5 | ×8 | ×10 | ×11 | ×13 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Z1 · caisse Peu commun (3,00 % du rayon) | Peu commun | 68,4 | 78,0 | 81,8 | 84,1 | 85,7 | 88,5 | 89,6 | 90,1 | 90,8 |
|  | Commun | 31,6 | 22,0 | 18,2 | 15,9 | 14,3 | 11,5 | 10,4 | 9,90 | 9,16 |
| Z1 · caisse Commun (97,0 % du rayon) | Peu commun | 0,502 | 1,33 | 2,14 | 2,94 | 3,72 | 6,01 | 7,47 | 8,18 | 9,58 |
|  | Commun | 99,5 | 98,7 | 97,9 | 97,1 | 96,3 | 94,0 | 92,5 | 91,8 | 90,4 |
| Z2 · caisse Rare (1,20 % du rayon) | Rare | 60,9 | 71,8 | 76,4 | 79,2 | 81,2 | 84,7 | 86,2 | 86,8 | 87,7 |
|  | Peu commun | 28,0 | 20,2 | 16,9 | 14,9 | 13,5 | 10,9 | 9,91 | 9,49 | 8,80 |
|  | Commun | 11,1 | 7,99 | 6,68 | 5,88 | 5,33 | 4,33 | 3,92 | 3,75 | 3,48 |
| Z2 · caisse Peu commun (24,8 % du rayon) | Rare | 0,527 | 1,58 | 2,67 | 3,76 | 4,84 | 7,99 | 10,00 | 11,0 | 12,9 |
|  | Peu commun | 68,0 | 76,7 | 79,7 | 81,0 | 81,6 | 81,4 | 80,7 | 80,2 | 79,1 |
|  | Commun | 31,4 | 21,7 | 17,7 | 15,3 | 13,6 | 10,6 | 9,32 | 8,81 | 7,98 |
| Z2 · caisse Commun (74,0 % du rayon) | Rare | 0,005 | 0,013 | 0,021 | 0,029 | 0,037 | 0,060 | 0,075 | 0,082 | 0,096 |
|  | Peu commun | 0,502 | 1,33 | 2,14 | 2,94 | 3,72 | 6,00 | 7,46 | 8,18 | 9,57 |
|  | Commun | 99,5 | 98,7 | 97,8 | 97,0 | 96,2 | 93,9 | 92,5 | 91,7 | 90,3 |
| Z3 · caisse Rare (2,00 % du rayon) | Rare | 60,9 | 71,8 | 76,4 | 79,2 | 81,2 | 84,7 | 86,2 | 86,8 | 87,7 |
|  | Peu commun | 28,0 | 20,2 | 16,9 | 14,9 | 13,5 | 10,9 | 9,91 | 9,49 | 8,80 |
|  | Commun | 11,1 | 7,99 | 6,68 | 5,88 | 5,33 | 4,33 | 3,92 | 3,75 | 3,48 |
| Z3 · caisse Peu commun (65,0 % du rayon) | Rare | 0,527 | 1,58 | 2,67 | 3,76 | 4,84 | 7,99 | 10,00 | 11,0 | 12,9 |
|  | Peu commun | 68,0 | 76,7 | 79,7 | 81,0 | 81,6 | 81,4 | 80,7 | 80,2 | 79,1 |
|  | Commun | 31,4 | 21,7 | 17,7 | 15,3 | 13,6 | 10,6 | 9,32 | 8,81 | 7,98 |
| Z3 · caisse Commun (33,0 % du rayon) | Rare | 0,005 | 0,013 | 0,021 | 0,029 | 0,037 | 0,060 | 0,075 | 0,082 | 0,096 |
|  | Peu commun | 0,502 | 1,33 | 2,14 | 2,94 | 3,72 | 6,00 | 7,46 | 8,18 | 9,57 |
|  | Commun | 99,5 | 98,7 | 97,8 | 97,0 | 96,2 | 93,9 | 92,5 | 91,7 | 90,3 |
| Z4 · caisse Épique (2,80 % du rayon) | Épique | 59,0 | 70,2 | 75,0 | 77,9 | 79,9 | 83,7 | 85,2 | 85,8 | 86,8 |
|  | Rare | 26,4 | 19,3 | 16,1 | 14,3 | 12,9 | 10,5 | 9,55 | 9,15 | 8,49 |
|  | Peu commun | 10,6 | 7,70 | 6,46 | 5,70 | 5,18 | 4,22 | 3,82 | 3,66 | 3,40 |
|  | Commun | 3,97 | 2,89 | 2,42 | 2,14 | 1,94 | 1,58 | 1,43 | 1,37 | 1,27 |
| Z4 · caisse Rare (21,2 % du rayon) | Épique | 0,476 | 1,48 | 2,54 | 3,60 | 4,66 | 7,78 | 9,78 | 10,7 | 12,6 |
|  | Rare | 60,6 | 70,7 | 74,5 | 76,4 | 77,4 | 78,1 | 77,8 | 77,4 | 76,6 |
|  | Peu commun | 27,9 | 19,9 | 16,5 | 14,3 | 12,9 | 10,1 | 8,94 | 8,47 | 7,69 |
|  | Commun | 11,0 | 7,87 | 6,51 | 5,67 | 5,08 | 3,99 | 3,53 | 3,35 | 3,04 |
| Z4 · caisse Peu commun (37,5 % du rayon) | Épique | 0,006 | 0,018 | 0,031 | 0,043 | 0,056 | 0,092 | 0,115 | 0,126 | 0,148 |
|  | Rare | 0,527 | 1,58 | 2,67 | 3,76 | 4,84 | 7,98 | 9,99 | 11,0 | 12,9 |
|  | Peu commun | 68,0 | 76,7 | 79,6 | 80,9 | 81,5 | 81,4 | 80,6 | 80,1 | 79,0 |
|  | Commun | 31,4 | 21,7 | 17,7 | 15,3 | 13,6 | 10,6 | 9,31 | 8,80 | 7,97 |
| Z4 · caisse Commun (38,5 % du rayon) | Épique | 0,000 | 0,000 | 0,000 | 0,000 | 0,000 | 0,001 | 0,001 | 0,001 | 0,001 |
|  | Rare | 0,005 | 0,013 | 0,021 | 0,029 | 0,037 | 0,060 | 0,075 | 0,082 | 0,096 |
|  | Peu commun | 0,502 | 1,33 | 2,14 | 2,94 | 3,72 | 6,00 | 7,46 | 8,18 | 9,57 |
|  | Commun | 99,5 | 98,7 | 97,8 | 97,0 | 96,2 | 93,9 | 92,5 | 91,7 | 90,3 |
| Z5 · caisse Légendaire (2,80 % du rayon) | Légendaire | 58,3 | 69,6 | 74,4 | 77,4 | 79,5 | 83,3 | 84,8 | 85,5 | 86,5 |
|  | Épique | 26,9 | 19,6 | 16,5 | 14,6 | 13,2 | 10,8 | 9,78 | 9,38 | 8,70 |
|  | Rare | 10,8 | 7,86 | 6,60 | 5,83 | 5,29 | 4,32 | 3,91 | 3,75 | 3,48 |
|  | Peu commun | 4,03 | 2,95 | 2,47 | 2,19 | 1,99 | 1,62 | 1,47 | 1,41 | 1,31 |
| Z5 · caisse Épique (21,0 % du rayon) | Légendaire | 0,481 | 1,49 | 2,55 | 3,62 | 4,69 | 7,81 | 9,81 | 10,8 | 12,7 |
|  | Épique | 61,1 | 71,2 | 74,9 | 76,7 | 77,7 | 78,4 | 78,0 | 77,6 | 76,8 |
|  | Rare | 27,4 | 19,5 | 16,1 | 14,0 | 12,6 | 9,87 | 8,74 | 8,28 | 7,51 |
|  | Peu commun | 11,0 | 7,81 | 6,45 | 5,62 | 5,03 | 3,95 | 3,49 | 3,31 | 3,00 |
| Z5 · caisse Rare (37,5 % du rayon) | Légendaire | 0,006 | 0,018 | 0,031 | 0,043 | 0,055 | 0,091 | 0,114 | 0,125 | 0,147 |
|  | Épique | 0,535 | 1,61 | 2,71 | 3,82 | 4,91 | 8,09 | 10,1 | 11,1 | 13,0 |
|  | Rare | 68,1 | 76,8 | 79,7 | 80,9 | 81,5 | 81,3 | 80,5 | 80,0 | 78,9 |
|  | Peu commun | 31,3 | 21,6 | 17,6 | 15,2 | 13,5 | 10,5 | 9,26 | 8,76 | 7,92 |
| Z5 · caisse Peu commun (38,7 % du rayon) | Légendaire | 0,000 | 0,000 | 0,000 | 0,000 | 0,000 | 0,001 | 0,001 | 0,001 | 0,001 |
|  | Épique | 0,009 | 0,023 | 0,037 | 0,051 | 0,064 | 0,103 | 0,127 | 0,138 | 0,161 |
|  | Rare | 0,769 | 2,02 | 3,25 | 4,44 | 5,60 | 8,93 | 11,0 | 12,0 | 14,0 |
|  | Peu commun | 99,2 | 98,0 | 96,7 | 95,5 | 94,3 | 91,0 | 88,9 | 87,8 | 85,9 |
| Z6 · caisse Secret (0,045 % du rayon) | Secret | 57,4 | 68,7 | 73,7 | 76,7 | 78,8 | 82,7 | 84,3 | 85,0 | 86,0 |
|  | Mythique | 26,1 | 19,1 | 16,1 | 14,2 | 12,9 | 10,6 | 9,58 | 9,19 | 8,53 |
|  | Légendaire | 10,1 | 7,39 | 6,21 | 5,50 | 5,00 | 4,08 | 3,70 | 3,55 | 3,30 |
|  | Épique | 4,15 | 3,04 | 2,56 | 2,26 | 2,06 | 1,68 | 1,52 | 1,46 | 1,36 |
|  | Rare | 2,37 | 1,74 | 1,46 | 1,29 | 1,18 | 0,960 | 0,871 | 0,835 | 0,776 |
| Z6 · caisse Mythique (0,420 % du rayon) | Secret | 0,460 | 1,45 | 2,48 | 3,54 | 4,59 | 7,68 | 9,67 | 10,6 | 12,5 |
|  | Mythique | 58,5 | 68,9 | 72,9 | 75,0 | 76,1 | 77,1 | 76,8 | 76,6 | 75,9 |
|  | Légendaire | 26,5 | 19,1 | 15,9 | 13,9 | 12,5 | 9,81 | 8,70 | 8,25 | 7,50 |
|  | Épique | 10,6 | 7,65 | 6,35 | 5,55 | 4,98 | 3,93 | 3,48 | 3,30 | 3,00 |
|  | Rare | 3,97 | 2,87 | 2,38 | 2,08 | 1,87 | 1,47 | 1,31 | 1,24 | 1,12 |
| Z6 · caisse Légendaire (24,2 % du rayon) | Secret | 0,005 | 0,017 | 0,029 | 0,041 | 0,053 | 0,088 | 0,110 | 0,121 | 0,142 |
|  | Mythique | 0,484 | 1,51 | 2,58 | 3,66 | 4,74 | 7,90 | 9,92 | 10,9 | 12,8 |
|  | Légendaire | 60,5 | 70,6 | 74,3 | 76,2 | 77,2 | 77,9 | 77,5 | 77,1 | 76,3 |
|  | Épique | 27,9 | 19,9 | 16,5 | 14,3 | 12,9 | 10,1 | 8,93 | 8,46 | 7,68 |
|  | Rare | 11,2 | 7,97 | 6,59 | 5,74 | 5,14 | 4,04 | 3,57 | 3,38 | 3,07 |
| Z6 · caisse Épique (36,4 % du rayon) | Secret | 0,000 | 0,000 | 0,000 | 0,000 | 0,000 | 0,001 | 0,001 | 0,001 | 0,001 |
|  | Mythique | 0,006 | 0,018 | 0,030 | 0,042 | 0,054 | 0,089 | 0,112 | 0,122 | 0,144 |
|  | Légendaire | 0,540 | 1,62 | 2,73 | 3,84 | 4,93 | 8,12 | 10,2 | 11,1 | 13,1 |
|  | Épique | 68,7 | 77,2 | 80,0 | 81,3 | 81,8 | 81,5 | 80,7 | 80,2 | 79,1 |
|  | Rare | 30,8 | 21,2 | 17,2 | 14,9 | 13,2 | 10,3 | 9,04 | 8,55 | 7,73 |
| Z6 · caisse Rare (38,9 % du rayon) | Secret | 0,000 | 0,000 | 0,000 | 0,000 | 0,000 | 0,000 | 0,000 | 0,000 | 0,000 |
|  | Mythique | 0,000 | 0,000 | 0,000 | 0,000 | 0,000 | 0,001 | 0,001 | 0,001 | 0,001 |
|  | Légendaire | 0,009 | 0,023 | 0,037 | 0,051 | 0,064 | 0,102 | 0,126 | 0,137 | 0,160 |
|  | Épique | 0,780 | 2,05 | 3,29 | 4,50 | 5,68 | 9,04 | 11,2 | 12,2 | 14,1 |
|  | Rare | 99,2 | 97,9 | 96,7 | 95,4 | 94,3 | 90,9 | 88,7 | 87,7 | 85,7 |

## Annexe 3. Rareté des caisses en rayon selon la Server Luck (en %)

×2 Luck et ×3 Luck n'y changent rien : ils agissent sur le contenu, pas sur le rayon.

| Zone | Server Luck | Caisses en rayon |
| --- | --- | --- |
| 1 | aucune | Commun 97,0 / Peu commun 3,00 |
| 1 | ×2 | Commun 93,8 / Peu commun 6,22 |
| 1 | ×4 | Commun 87,6 / Peu commun 12,4 |
| 1 | ×8 | Commun 76,7 / Peu commun 23,3 |
| 2 | aucune | Commun 74,0 / Peu commun 24,8 / Rare 1,20 |
| 2 | ×2 | Commun 55,8 / Peu commun 40,1 / Rare 4,16 |
| 2 | ×4 | Commun 34,7 / Peu commun 53,4 / Rare 11,9 |
| 2 | ×8 | Commun 17,0 / Peu commun 56,2 / Rare 26,8 |
| 3 | aucune | Commun 33,0 / Peu commun 65,0 / Rare 2,00 |
| 3 | ×2 | Commun 18,2 / Peu commun 76,8 / Rare 5,06 |
| 3 | ×4 | Commun 8,83 / Peu commun 79,9 / Rare 11,3 |
| 3 | ×8 | Commun 3,81 / Peu commun 73,8 / Rare 22,4 |
| 4 | aucune | Commun 38,5 / Peu commun 37,5 / Rare 21,2 / Épique 2,80 |
| 4 | ×2 | Commun 16,8 / Peu commun 35,1 / Rare 42,5 / Épique 5,61 |
| 4 | ×4 | Commun 5,37 / Peu commun 24,0 / Rare 62,4 / Épique 8,24 |
| 4 | ×8 | Commun 1,41 / Peu commun 13,5 / Rare 75,2 / Épique 9,93 |
| 5 | aucune | Peu commun 38,7 / Rare 37,5 / Épique 21,0 / Légendaire 2,80 |
| 5 | ×2 | Peu commun 16,9 / Rare 35,2 / Épique 42,2 / Légendaire 5,63 |
| 5 | ×4 | Peu commun 5,42 / Rare 24,2 / Épique 62,1 / Légendaire 8,29 |
| 5 | ×8 | Peu commun 1,42 / Rare 13,6 / Épique 75,0 / Légendaire 10,00 |
| 6 | aucune | Rare 38,9 / Épique 36,4 / Légendaire 24,2 / Mythique 0,420 / Secret 0,045 |
| 6 | ×2 | Rare 16,9 / Épique 33,9 / Légendaire 48,3 / Mythique 0,838 / Secret 0,090 |
| 6 | ×4 | Rare 5,35 / Épique 23,0 / Légendaire 70,3 / Mythique 1,22 / Secret 0,131 |
| 6 | ×8 | Rare 1,39 / Épique 12,8 / Légendaire 84,2 / Mythique 1,46 / Secret 0,156 |
