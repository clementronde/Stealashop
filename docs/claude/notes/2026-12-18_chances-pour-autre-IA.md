# Steal a Shop : comment la chance (« luck ») change vraiment les tirages

Document écrit le 18/12 pour une IA extérieure qui doit revoir l'équilibrage et n'a pas accès au code. Il contient tout : les règles réelles, les valeurs, des tableaux chiffrés et les points qui peuvent sembler étranges. Rien ici n'est une proposition de changement.

- Code de référence : branche `main`, commit `e1510c9c` (version publiée en PROD le 18/12 ; DEV et PROD ont les mêmes réglages).
- Demande de Cantin (décideur du jeu) : « tu prends une zone, un colis, et tu compares une personne sans luck et une personne avec luck ; les items qui sortent avec leur pourcentage et leur nouveau pourcentage avec la chance. J'ai l'impression qu'avec la luck, ça augmente bien la luck, mais le pourcentage est bizarre. »
- Méthode des chiffres : section 3.1.

## 0. Résumé en dix lignes

1. Un joueur casse la vitrine d'un magasin, ouvre UN colis du rayon, et trois tirages suivent : la rareté de l'objet, l'objet dans cette rareté, son poids. La chance agit sur le premier et le troisième, jamais sur le deuxième.
2. La chance d'une ouverture = un « ×N » tiré au hasard (×1 à ×10, moyenne ×1,67) × l'événement en cours × la somme des boosts achetés. Sans plafond : jusqu'à ×110 avec ×3 Luck et Server Luck ×8.
3. Sur la rareté, la chance ne multiplie que les raretés AU-DESSUS de celle du colis, et un colis ne sort que des raretés de sa zone. Conséquence : dans le meilleur colis d'une zone, la chance ne change aucune rareté (0 point d'écart entre ×1 et ×110).
4. Monter d'un cran de rareté au-dessus du colis est en plus divisé par 20 sur les rayons (`ShelfStepUp = 0,05`). La chance multiplie donc un nombre très petit : dans le colis le plus courant de la zone 3, Rare passe de 0,94 % (sans rien) à 3,19 % avec ×3 Luck. Le rapport est bon (×3,4), l'écart en points est faible (+2,2 points).
5. Les objets d'une même rareté gardent toujours les mêmes parts entre eux (28,7 % / 26,1 % / 23,7 % / 21,6 %), quelle que soit la chance.
6. Sur le poids, la chance agit partout, même dans le meilleur colis : poids moyen ×2,3 avec ×3 Luck, ×7,2 avec ×3 Luck + Server Luck ×8. Le revenu d'un objet est proportionnel à son poids : dans le colis le plus courant de la zone 3, ×3 Luck multiplie le revenu moyen de l'objet par 4,2, dont ×1,6 vient de la rareté et le reste du poids.
7. Le crochetage (mini-jeu pendant l'ouverture, débloqué dans l'arbre de compétences) ajoute +1,5 de chance AFFICHÉE par réussite (4 au plus), mais le tirage est « recalé » : 4 réussites sur 4 = exactement le tirage d'un joueur sans crochetage ; moins de réussites = moins bien que sans crochetage (Rare 0,26 % au lieu de 0,94 % avec 0 réussite).
8. La Server Luck change aussi la rareté des colis MIS en rayon, avec un plafond atteint très tôt : en zone 3, ×1,5 suffit, donc ×2, ×4 et ×8 donnent le même rayon.
9. La caisse exclusive (achat Robux) suit la chance du joueur avec un plafond à ×2,5 : au-delà, plus rien ne bouge (×3 Luck seul la sature déjà).
10. Le nombre « ×N LUCK » montré à l'écran est remis à une échelle par zone (zone 3 : ×1 réel s'affiche « ×10K », ×40 réel « ×1M ») et, sans crochetage, gonflé par des gains purement visuels. Le joueur voit donc la luck grimper beaucoup plus que les pourcentages.

## 1. Vocabulaire

| Mot | Sens |
| --- | --- |
| Zone | Un des 6 tronçons de la rue des magasins, du plus facile (1) au plus dur (6). Chaque zone n'a que certaines raretés. |
| Colis (ou caisse) | Boîte posée sur un rayon de magasin. Elle a une rareté (tirée quand elle est mise en rayon). On l'ouvre sur place. |
| Rareté | Commun, Peu commun, Rare, Épique, Légendaire, Mythique, Secret, Divin (ordre 1 à 8). |
| Objet | Ce qui sort du colis. Il a une rareté, un poids (kg) et rapporte de l'argent par seconde une fois exposé. |
| ×N tiré | Chance tirée au hasard par le serveur à chaque ouverture (table de la section 2.1). |
| Chance achetée | Somme des boosts payants actifs du joueur (section 2.2). |
| Crochetage | Mini-jeu de précision (une aiguille, 4 tests de plus en plus durs) joué pendant l'ouverture par les joueurs qui ont acheté la compétence. La série s'arrête au premier test raté. |
| Caisse exclusive | Produit Robux (99 R$) qui donne un objet exclusif parmi 6. Rien à voir avec les colis de rayon. |

Revenu d'un objet (pour juger ce que vaut un tirage ; `Config/Formulas.ItemIncome`, table 2 de `Config/Economy`) : 25^(cran de rareté) (Commun 1, Peu commun 25, Rare 625, Épique 15 625…) × 10 par zone au-dessus de la zone 1 × 1,1 par rang dans sa rareté × (poids ÷ 10 kg). Un cran de rareté vaut donc ×25 ; un objet de 10 kg vaut ×1, 100 kg ×10, 10 000 kg ×1 000 (`Config/Weight.IncomeExponentV2 = 1`). Objets de la zone 3 à 10 kg : Communs 100 à 133 $/s, Peu communs 2 500 à 3 328 $/s, Rares 62 500 à 83 188 $/s.

## 2. Les règles réelles

Tout est calculé par le serveur. Fichiers cités : `src/shared/…` et `src/server/Services/StoreHeistService.luau`.

### 2.1 Le ×N tiré (`Config/ShelfOpen.LuckTable`, `StoreHeistService.drawLuck`)

À chaque ouverture d'un colis de rayon, le serveur tire un ×N :

| ×N | ×1 | ×1,5 | ×2 | ×3 | ×5 | ×8 | ×10 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Poids (sur 100) | 55 | 20 | 12 | 7 | 4 | 1,5 | 0,5 |

Moyenne : ×1,67. Le temps passé ou l'adresse du joueur ne comptent pas.

### 2.2 Les boosts et leur combinaison (`OpenLuck.Combine`, `OpenLuck.Bought`, `StoreHeistService.drawLuckV2`)

Interrupteurs en vigueur : `LuckModelV2 = true` (modèle « R2, sans plafond ») et `LuckAdditive = true` (boosts additionnés).

| Source | Valeur | Où elle entre |
| --- | --- | --- |
| ×3 Luck (produit Robux, dose de 30 min, pour le joueur seul) | ×3 | chance personnelle |
| ×2 Luck permanent (gamepass 199 R$, pour le joueur seul) | ×2 | chance personnelle, MULTIPLIÉE avec la dose ×3 : les deux ensemble = ×6 (`OpenLuck.PersonalFactorOf`) |
| Server Luck (produit Robux, 30 min, tout le serveur ; 19 / 49 / 99 R$ ; le ×4 ne s'achète que si un ×2 tourne, le ×8 que si un ×4 tourne) | ×2, ×4 ou ×8 | chance du serveur |
| Compétence « Box Luck » de l'arbre | ×1 aujourd'hui | devenue le crochetage (section 2.6) ; son ancien bonus ×1,1 à ×1,5 ne s'applique plus |
| VIP (gamepass) | aucun effet sur la chance | +15 % de revenus et de vitesse seulement |
| Événement live « LUCK ×3 » (15 min) et boost Luck de l'« admin abuse » | ×3 (ou ×N choisi par un admin) | part « événement » |
| Cadeau du groupe Roblox | ×2 pendant 30 min pour ceux qui l'avaient déjà pris ; depuis le 14/12 le cadeau donne un objet à la place | multiplie tout le reste |
| Méga tirage d'un admin, 2e colis du tutoriel (chance imposée ×10) | cas spéciaux | hors équilibrage courant |

Formules exactes :

- **Chance achetée** = somme des boosts actifs parmi { chance du serveur, compétence, chance personnelle } ; ×1 s'il n'y en a aucun ; un seul boost : sa valeur. Exemples : ×3 Luck seul = ×3 ; Server ×8 seul = ×8 ; ×3 Luck + Server ×8 = ×11 ; ×3 Luck + ×2 permanent = ×6 (produit, car les deux sont « personnels ») ; ×3 + ×2 permanent + Server ×8 = ×14.
- **Table du ×N modifiée** (`OpenLuck.LuckTable`, `ShelfOpen.LuckV2.BoostedMinLuck = 8`) : dès qu'une chance achetée > ×1 existe, les poids des lignes ×8 et ×10 sont multipliés par la chance achetée, et la hausse est retirée de la ligne ×1 (jamais sous 0). Le total reste 100.
- **Chance de l'ouverture** = ×N tiré × événement × chance achetée × cadeau du groupe. Aucun plafond.

Les boosts achetés comptent donc DEUX fois : ils rendent les ×8 et ×10 plus fréquents, puis ils multiplient le ×N tiré.

Table du ×N selon la chance achetée (probabilité de chaque ligne, et chance de l'ouverture obtenue) :

| Chance achetée | ×1 | ×1,5 | ×2 | ×3 | ×5 | ×8 | ×10 | Chance moyenne de l'ouverture |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| ×1 (aucun boost) | 55 % → ×1 | 20 % → ×1,5 | 12 % → ×2 | 7 % → ×3 | 4 % → ×5 | 1,5 % → ×8 | 0,5 % → ×10 | ×1,67 |
| ×2 (×2 permanent, ou Server ×2) | 53 % → ×2 | 20 % → ×3 | 12 % → ×4 | 7 % → ×6 | 4 % → ×10 | 3 % → ×16 | 1 % → ×20 | ×3,64 |
| ×3 (×3 Luck) | 51 % → ×3 | 20 % → ×4,5 | 12 % → ×6 | 7 % → ×9 | 4 % → ×15 | 4,5 % → ×24 | 1,5 % → ×30 | ×5,91 |
| ×4 (Server ×4) | 49 % → ×4 | 20 % → ×6 | 12 % → ×8 | 7 % → ×12 | 4 % → ×20 | 6 % → ×32 | 2 % → ×40 | ×8,48 |
| ×6 (×3 + ×2 permanent) | 45 % → ×6 | 20 % → ×9 | 12 % → ×12 | 7 % → ×18 | 4 % → ×30 | 9 % → ×48 | 3 % → ×60 | ×14,52 |
| ×8 (Server ×8) | 41 % → ×8 | 20 % → ×12 | 12 % → ×16 | 7 % → ×24 | 4 % → ×40 | 12 % → ×64 | 4 % → ×80 | ×21,76 |
| ×11 (×3 + Server ×8) | 35 % → ×11 | 20 % → ×16,5 | 12 % → ×22 | 7 % → ×33 | 4 % → ×55 | 16,5 % → ×88 | 5,5 % → ×110 | ×34,87 |
| ×1 avec l'événement LUCK ×3 | 55 % → ×3 | 20 % → ×4,5 | 12 % → ×6 | 7 % → ×9 | 4 % → ×15 | 1,5 % → ×24 | 0,5 % → ×30 | ×5,01 |

L'événement multiplie la chance sans toucher la table (dernière ligne) : à valeur égale (×3), il donne un peu moins que le ×3 Luck acheté (×5,01 contre ×5,91 en moyenne).

### 2.3 De la chance à la rareté de l'objet (`Config/ShelfBoxes.ContentWeights`, `Config/ShelfOpen.BoxRarityOdds`, `LuckBoost = "AboveBox"`, `ShelfStepUp = 0,05`)

Chaque rareté de colis a une table de contenu (poids relatifs ; ligne = rareté du colis, colonne = rareté de l'objet) :

| Colis | Commun | Peu commun | Rare | Épique | Légendaire | Mythique | Secret |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Commun | 88,841 | 9 | 1,8 | 0,3 | 0,05 | 0,008 | 0,001 |
| Peu commun | 23 | 64,29 | 10 | 2,3 | 0,34 | 0,06 | 0,01 |
| Rare | 8,3 | 21 | 58,94 | 9,3 | 2,1 | 0,31 | 0,05 |
| Épique | 3 | 8 | 20 | 57,6 | 9,1 | 2 | 0,3 |
| Légendaire | 2 | 3 | 8 | 20 | 56 | 9 | 2 |
| Mythique | 1 | 2 | 3 | 8 | 20 | 57 | 9 |
| Secret | 0,5 | 1 | 2 | 3,5 | 8,5 | 22 | 62,5 |

Pour un colis de rareté B ouvert dans la zone Z avec la chance L, le poids de chaque rareté R d'objet est :

1. le poids de la table ci-dessus ;
2. **0 si la rareté R n'existe pas dans la zone Z** (voir les raretés par zone en 2.7) ;
3. si R est au-dessus de B : × 0,05 par cran au-dessus (1 cran : ×0,05 ; 2 crans : ×0,0025…) ;
4. si R est au-dessus de B : × L (si L ≥ 1). Si L < 1 (seulement après un crochetage incomplet, section 2.6) : × L aussi, ce qui RETIRE du poids ;
5. puis tout est ramené à 100 %.

La rareté du colis et celles en dessous ne sont jamais multipliées : elles perdent seulement de la part quand le dessus grossit. Rien n'est garanti.

Appliqué à la zone 3 (raretés présentes : Commun, Peu commun, Rare) :

| Colis de la zone 3 | Poids Commun | Poids Peu commun | Poids Rare | Formule de la part de la rareté du dessus |
| --- | --- | --- | --- | --- |
| Commun | 88,841 | 9 × 0,05 × L = 0,45 L | 1,8 × 0,0025 × L = 0,0045 L | Peu commun = 0,45 L ÷ (88,841 + 0,4545 L) |
| Peu commun | 23 | 64,29 | 10 × 0,05 × L = 0,5 L | Rare = 0,5 L ÷ (87,29 + 0,5 L) |
| Rare | 8,3 | 21 | 58,94 | aucune rareté de la zone au-dessus : la chance ne change rien |

### 2.4 De la rareté à l'objet (`Config/Items.Pick`, champ `DrawWeight`)

Dans la rareté tirée, l'objet est pris parmi ceux de la zone (un Secret : parmi les Secrets, en zone 6 seulement) avec un poids `DrawWeight = 1 ÷ 1,1^(rang − 1)` : le rang 1 (le moins rentable) sort le plus souvent. **La chance n'entre pas dans ce tirage.** Avec 4 objets par rareté, les parts sont toujours 28,68 % / 26,07 % / 23,70 % / 21,55 %.

Objets de la zone 3 (thème Noël), du rang 1 au rang 4 :

| Rareté | Rang 1 (28,68 %) | Rang 2 (26,07 %) | Rang 3 (23,70 %) | Rang 4 (21,55 %) |
| --- | --- | --- | --- | --- |
| Commun | Glass Ornament | Stuffed Stocking | Holly Wreath | Golden Bell |
| Peu commun | Snow Globe | Nutcracker | Snowman | Gift Sack |
| Rare | Decorated Tree | Golden Reindeer | Crystal Snowflake | Santa's Sleigh |

### 2.5 Le poids (`ItemWeight.Roll`, `Config/Weight.TiersV2`, champ `LuckExponent`)

Le poids est tiré à part, avec la MÊME chance L que la rareté, quel que soit le colis. Paliers (chance à ×1, somme 100) :

| Palier (kg) | 1–2 | 2–5 | 5–10 | 10–20 | 20–50 | 50–100 | 100–250 | 250–500 | 500–1 000 | 1 000–2 500 | 2 500–5 000 | 5 000–10 000 | 10 000 et plus |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Chance à ×1 (%) | 6 | 14 | 22 | 24 | 17,95 | 6,5 | 4,5 | 2,0 | 1,2 | 0,8 | 0,5 | 0,35 | 0,2 |
| Exposant e | 0 | 0 | 0 | 0 | 1/9 | 2/9 | 3/9 | 4/9 | 5/9 | 6/9 | 7/9 | 8/9 | 1 |

- Chance d'un palier avec la chance L = sa chance × L^e, puis tout est ramené à 100 %. Seul le dernier palier est multiplié par L en entier ; 250–500 kg n'est multiplié que par L^0,44 (×3 Luck → ×1,63).
- Dans un palier, le poids est tiré en échelle logarithmique. Dans le dernier (« 10 000 kg et plus »), il suit une loi de Pareto sans rapport avec la chance : part des poids ≥ w = (10 000 ÷ w)² (un quart ≥ 20 t, 1 % ≥ 100 t), moyenne 20 t.
- Étiquettes : Huge dès 250 kg, Colossal dès 2 500 kg, Titan dès 50 t, Cosmic dès 100 t.

Chances de poids selon la chance L du tirage :

| L du tirage | ≥ 250 kg | ≥ 1 t | ≥ 10 t | Poids moyen |
| --- | --- | --- | --- | --- |
| ×0,143 (crochetage raté, voir 2.6) | 1,88 % | 0,47 % | 0,032 % | 46 kg |
| ×0,571 | 3,79 % | 1,25 % | 0,119 % | 96 kg |
| ×1 | 5,05 % | 1,85 % | 0,200 % | 136 kg |
| ×2 | 7,21 % | 2,99 % | 0,376 % | 214 kg |
| ×3 | 8,87 % | 3,94 % | 0,541 % | 282 kg |
| ×5 | 11,50 % | 5,55 % | 0,847 % | 402 kg |
| ×8 | 14,56 % | 7,55 % | 1,267 % | 558 kg |
| ×10 | 16,26 % | 8,72 % | 1,527 % | 651 kg |
| ×30 | 27,26 % | 16,95 % | 3,637 % | 1 356 kg |
| ×110 | 45,77 % | 32,84 % | 8,753 % | 2 899 kg |

### 2.6 Le crochetage et le « recalage » (`Shared/Lockpick`, `Config/Lockpick.OnOpen`, `Shared/LuckRecal`)

- Qui : seulement les joueurs qui ont acheté la tuile « Box Luck » de l'arbre de compétences (niveau 1 à 5 ; les niveaux élargissent la zone verte). Niveau 0 : aucune série, l'ouverture se fait sans crochetage.
- Quoi : avant la sortie de l'objet, jusqu'à 4 tests de précision à la suite ; la série s'arrête au premier raté. Chaque réussite ajoute +1,5 à la chance de l'ouverture (`LuckStep = 1,5`, `LuckMax = 6`, mode « Add ») : chance finale = base + 1,5 × réussites. C'est cette chance finale qui est affichée et annoncée au joueur.
- Recalage (Cantin, 17/12, `LuckRecalLockpick = true`) : pour le tirage de la rareté et du poids, le serveur n'utilise pas la chance finale mais

  **chance du tirage = base × (base + 1,5 × réussites) ÷ (base + 6)**

  où base = la chance de l'ouverture avant le crochetage (section 2.2). Avec 4 réussites : chance du tirage = base, soit exactement le tirage d'un joueur sans crochetage. Avec moins : sous la base, et sous ×1 quand la base est petite (base ×1 et 0 réussite : ×0,143 ; 2 réussites : ×0,571). Une chance sous ×1 retire du poids aux raretés du dessus et aux paliers lourds (règles 2.3 point 4 et 2.5).
- Raison donnée par Cantin : les tables avaient été réglées avant le crochetage ; avec lui, tout le monde gagnait +6. Il a voulu que « toutes les réussites = les valeurs d'avant », sans changer la chance affichée.

Exemples (base → chance affichée → chance du tirage) :

| Base | 0 réussite | 1 | 2 | 3 | 4 |
| --- | --- | --- | --- | --- | --- |
| ×1 (aucun boost, ×N = 1) | affichée ×1, tirage ×0,14 | ×2,5 / ×0,36 | ×4 / ×0,57 | ×5,5 / ×0,79 | ×7 / ×1 |
| ×3 (×3 Luck, ×N = 1) | ×3 / ×1 | ×4,5 / ×1,5 | ×6 / ×2 | ×7,5 / ×2,5 | ×9 / ×3 |
| ×11 (×3 + Server ×8, ×N = 1) | ×11 / ×7,12 | ×12,5 / ×8,09 | ×14 / ×9,06 | ×15,5 / ×10,03 | ×17 / ×11 |

Plus la base est haute, moins un raté coûte (0 réussite : ÷7 à base ×1, ÷3 à base ×3, ÷1,5 à base ×11).

### 2.7 La rareté des colis mis en rayon (`Config/Rarities.ZoneOdds`, `OpenLuck.StockOdds`, `OpenLuck.Shift`)

Rareté du colis posé sur un emplacement de rayon, par zone (en %) :

| Zone | Commun | Peu commun | Rare | Épique | Légendaire | Mythique | Secret |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 97 | 3 | | | | | |
| 2 | 74 | 24,8 | 1,2 | | | | |
| 3 | 33 | 65 | 2 | | | | |
| 4 | 38,5 | 37,5 | 21,2 | 2,8 | | | |
| 5 | | 38,7 | 37,5 | 21 | 2,8 | | |
| 6 | | | 38,9 | 36,4 | 24,235 | 0,42 | 0,045 |

Une rareté absente d'une zone n'y existe ni comme colis ni comme objet.

Seule la **Server Luck** agit ici (pas les boosts personnels) : les raretés au-dessus de la plus basse de la zone sont multipliées par le facteur, et la hausse est retirée de la plus basse, **jamais sous 0**. Quand la plus basse tombe à 0, plus rien ne bouge : les autres gardent leurs proportions. Le plafond est atteint au facteur 1 + (part de la plus basse ÷ part des autres) : zone 1 ×33,3 ; zone 2 ×3,85 ; zone 3 ×1,49 ; zones 4, 5 et 6 ×1,63.

Zone 3 :

| Server Luck | Colis Commun | Colis Peu commun | Colis Rare |
| --- | --- | --- | --- |
| aucune | 33 % | 65 % | 2 % |
| ×1,25 (pour l'exemple) | 16,25 % | 81,25 % | 2,5 % |
| ×2, ×4 ou ×8 (identiques) | 0 % | 97,015 % | 2,985 % |

Les colis déjà en rayon gardent leur rareté ; seuls les suivants suivent la règle.

### 2.8 La caisse exclusive (`Config/Monetization.Crate`, `ChanceDetails.CrateWeights`, `CrateLuck = true`)

Six objets : Disco Ball (Épique, 30 %), Golden Gramophone (Épique, 30 %), Golden Rocket (Légendaire, 25 %), Crystal Skull (Mythique, 10 %), Neon Jukebox (Secret, 4 %), Golden Planet (Divin, 1 %).

Depuis le 18/12, la caisse tire avec la chance du joueur : chance = chance achetée × cadeau du groupe (ni ×N tiré, ni événement, ni crochetage). Même règle que les colis mis en rayon, appliquée aux RARETÉS de la caisse : Légendaire, Mythique, Secret et Divin × chance, la hausse retirée de l'Épique (60 %), jamais sous 0. L'Épique tombe à 0 quand 40 × (chance − 1) = 60, soit **à ×2,5**. Au-delà, plus rien ne change. Chiffres en 3.6.

### 2.9 Ce que le joueur voit

- **Compteur « ×N LUCK » pendant l'ouverture** : ce n'est pas la vraie chance. (a) Il est remis à l'échelle de la zone (`Config/ShelfOpen.ZoneDisplay`, purement visuel) : valeur affichée = bas × (haut ÷ bas)^(ln L ÷ ln 40), plages ×100 par zone (zone 1 : 1 à 100 ; zone 2 : 100 à 10K ; zone 3 : 10K à 1M ; … zone 6 : 10B à 1T) ; au-delà de L = 40, le haut de la zone × L ÷ 40. En zone 3 : vraie ×1 → « ×10K », ×1,5 → « ×16,6K », ×2 → « ×23,8K », ×3 → « ×39,4K », ×5 → « ×74,6K », ×10 → « ×177K », ×30 → « ×698K », ×40 → « ×1M », ×110 → « ×2,75M ». (b) Sans crochetage, des « gains des coups » purement visuels font monter le compteur jusqu'à 4 fois la vraie chance (`Config/Unbox.New.HitLuck` : 6 gains de +0,2 × la base, séries, « SUPER LUCK », total ≤ 3 × la base) ; le tirage garde la vraie chance. (c) Avec crochetage, chaque réussite montre « +1,5 » × l'unité de la zone (zone 3 : +15K, +30K, +45K, +60K), alors que le tirage est recalé (2.6).
- **Cote « 1 IN N »** de l'objet sorti : c'est une propriété de l'objet (sa vraie chance moyenne dans sa zone, sans aucun boost, mutation et taille comprises), elle aussi remise à l'échelle de la zone. Elle ne bouge pas avec les boosts.
- **Vue « Odds »** (bouton sur les offres de Luck et sur la caisse exclusive ; `Shared/ChanceDetails`) : vrais pourcentages, colonnes « Now » et « After » (après l'achat envisagé), par colis de la zone du joueur : rareté et objet. Ce sont les valeurs moyennées sur la table du ×N, identiques à mes tableaux « sans crochetage ». Cette vue ne montre pas le poids et ne tient pas compte du crochetage (elle suppose 4 réussites sur 4). Pour la Server Luck elle montre aussi les prochains colis mis en rayon ; pour la caisse exclusive, les 6 objets à la chance actuelle du joueur.

## 3. Tableaux chiffrés : zone 3

### 3.1 Méthode

- Les nombres sont des **espérances exactes** : pour chaque profil, somme sur les 7 lignes de la table du ×N (probabilité × résultat), calculée avec les vrais modules du jeu chargés hors Roblox (mêmes fichiers, même montage que les bancs de test `odds2`, `luckrecal` et `chancesvraies` du dépôt) : `OpenLuck.LuckTable`, `OpenLuck.Bought`, `OpenLuck.Combine`, `Lockpick.OpenLuck`, `LuckRecal.DrawLuck`, `ShelfBoxes.ContentWeights`, `Items.ByZone` (DrawWeight), `ItemWeight.TierChances`, `OpenLuck.StockOdds`, `ChanceDetails.CrateWeights`.
- Contrôle 1 : pour les profils sans crochetage, mon calcul et la vue « Odds » du jeu (`ChanceDetails.Box`) donnent les mêmes nombres (écart 0).
- Contrôle 2 : 100 000 tirages par cas avec les vraies fonctions du serveur extraites de `StoreHeistService` (`drawLuck`, `drawLuckV2`, `drawShelfContent`) et `ItemWeight.Roll` (section 3.7) : écarts de l'ordre de 0,1 point, soit le bruit attendu.
- Ne sont pas comptés : événement, cadeau du groupe, méga tirage d'admin, mutations d'effet (tirage à part, hors sujet).
- « Chance affichée » = la vraie valeur annoncée (base + crochetage), avant l'échelle de zone et les gains visuels de 2.9.

### 3.2 Les profils

| Lettre | Profil | Luck affichée moyenne (vraie valeur, avant l'échelle de zone) | Luck du tirage moyenne |
| --- | --- | --- | --- |
| A | Aucun boost (ou crochetage 4/4, identique) | ×1,67 | ×1,67 |
| B | ×3 Luck (dose 30 min) | ×5,91 | ×5,91 |
| C | ×2 Luck permanent (gamepass) | ×3,64 | ×3,64 |
| D | ×3 Luck + ×2 permanent (= ×6) | ×14,52 | ×14,52 |
| E | Server Luck ×2 | ×3,64 | ×3,64 |
| F | Server Luck ×8 | ×21,76 | ×21,76 |
| G | ×3 Luck + Server Luck ×8 (= ×11) | ×34,87 | ×34,87 |
| H | Crochetage 0 réussite sur 4, aucun boost | ×1,67 | ×0,46 |
| I | Crochetage 2 réussites sur 4, aucun boost | ×4,67 | ×1,06 |
| J | Crochetage 4 réussites sur 4, aucun boost | ×7,67 | ×1,67 |
| K | Crochetage 0 sur 4, avec ×3 Luck | ×5,91 | ×3,30 |
| L | Crochetage 2 sur 4, avec ×3 Luck | ×8,91 | ×4,61 |
| M | Crochetage 4 sur 4, avec ×3 Luck | ×11,91 | ×5,91 |
| N | (en plus) Server Luck ×4 | ×8,48 | ×8,48 |
| O | (en plus) Événement LUCK ×3 seul | ×5,01 | ×5,01 |
| P | (en plus) Crochetage 1 sur 4, aucun boost | ×3,17 | ×0,76 |
| Q | (en plus) Crochetage 3 sur 4, aucun boost | ×6,17 | ×1,37 |

A = J et B = M par construction (4 réussites = pas de crochetage). C = E pour le contenu d'un colis (même chance achetée ×2), mais pas pour le rayon (3.5).

### 3.3 Colis le plus courant de la zone 3 : le colis Peu commun (65 % du rayon sans Server Luck)

Rareté de l'objet :

| Profil | Commun | Peu commun | Rare | Rare : rapport au profil A |
| --- | --- | --- | --- | --- |
| A · Aucun boost (ou crochetage 4/4, identique) | 26,10 % | 72,96 % | 0,94 % | ×1,00 |
| B · ×3 Luck (dose 30 min) | 25,51 % | 71,30 % | 3,19 % | ×3,38 |
| C · ×2 Luck permanent (gamepass) | 25,82 % | 72,17 % | 2,01 % | ×2,13 |
| D · ×3 Luck + ×2 permanent (= ×6) | 24,45 % | 68,35 % | 7,20 % | ×7,64 |
| E · Server Luck ×2 | 25,82 % | 72,17 % | 2,01 % | ×2,13 |
| F · Server Luck ×8 | 23,67 % | 66,17 % | 10,16 % | ×10,78 |
| G · ×3 Luck + Server Luck ×8 (= ×11) | 22,43 % | 62,70 % | 14,87 % | ×15,79 |
| H · Crochetage 0 réussite sur 4, aucun boost | 26,28 % | 73,46 % | 0,26 % | ×0,28 |
| I · Crochetage 2 réussites sur 4, aucun boost | 26,19 % | 73,21 % | 0,60 % | ×0,64 |
| J · Crochetage 4 réussites sur 4, aucun boost | 26,10 % | 72,96 % | 0,94 % | ×1,00 |
| K · Crochetage 0 sur 4, avec ×3 Luck | 25,88 % | 72,34 % | 1,79 % | ×1,90 |
| L · Crochetage 2 sur 4, avec ×3 Luck | 25,69 % | 71,82 % | 2,49 % | ×2,65 |
| M · Crochetage 4 sur 4, avec ×3 Luck | 25,51 % | 71,30 % | 3,19 % | ×3,38 |
| N · (en plus) Server Luck ×4 | 25,18 % | 70,37 % | 4,45 % | ×4,73 |
| O · (en plus) Événement LUCK ×3 seul | 25,63 % | 71,63 % | 2,74 % | ×2,91 |
| P · (en plus) Crochetage 1 sur 4, aucun boost | 26,24 % | 73,33 % | 0,43 % | ×0,46 |
| Q · (en plus) Crochetage 3 sur 4, aucun boost | 26,15 % | 73,08 % | 0,77 % | ×0,82 |

Chance de chaque objet, en % (colonnes = profils A à M) :

| Objet (rareté, part dans sa rareté) | A | B | C | D | E | F | G | H | I | J | K | L | M |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Glass Ornament (Commun, 28,7 %) | 7,49 | 7,32 | 7,40 | 7,01 | 7,40 | 6,79 | 6,43 | 7,54 | 7,51 | 7,49 | 7,42 | 7,37 | 7,32 |
| Stuffed Stocking (Commun, 26,1 %) | 6,80 | 6,65 | 6,73 | 6,38 | 6,73 | 6,17 | 5,85 | 6,85 | 6,83 | 6,80 | 6,75 | 6,70 | 6,65 |
| Holly Wreath (Commun, 23,7 %) | 6,19 | 6,05 | 6,12 | 5,80 | 6,12 | 5,61 | 5,32 | 6,23 | 6,21 | 6,19 | 6,13 | 6,09 | 6,05 |
| Golden Bell (Commun, 21,6 %) | 5,62 | 5,50 | 5,56 | 5,27 | 5,56 | 5,10 | 4,83 | 5,66 | 5,64 | 5,62 | 5,58 | 5,54 | 5,50 |
| Snow Globe (Peu commun, 28,7 %) | 20,92 | 20,45 | 20,70 | 19,60 | 20,70 | 18,98 | 17,98 | 21,07 | 21,00 | 20,92 | 20,75 | 20,60 | 20,45 |
| Nutcracker (Peu commun, 26,1 %) | 19,02 | 18,59 | 18,82 | 17,82 | 18,82 | 17,25 | 16,35 | 19,15 | 19,09 | 19,02 | 18,86 | 18,72 | 18,59 |
| Snowman (Peu commun, 23,7 %) | 17,29 | 16,90 | 17,11 | 16,20 | 17,11 | 15,68 | 14,86 | 17,41 | 17,35 | 17,29 | 17,14 | 17,02 | 16,90 |
| Gift Sack (Peu commun, 21,6 %) | 15,72 | 15,36 | 15,55 | 14,73 | 15,55 | 14,26 | 13,51 | 15,83 | 15,77 | 15,72 | 15,59 | 15,47 | 15,36 |
| Decorated Tree (Rare, 28,7 %) | 0,27 | 0,91 | 0,58 | 2,06 | 0,58 | 2,91 | 4,26 | 0,07 | 0,17 | 0,27 | 0,51 | 0,71 | 0,91 |
| Golden Reindeer (Rare, 26,1 %) | 0,25 | 0,83 | 0,52 | 1,88 | 0,52 | 2,65 | 3,88 | 0,07 | 0,16 | 0,25 | 0,47 | 0,65 | 0,83 |
| Crystal Snowflake (Rare, 23,7 %) | 0,22 | 0,76 | 0,48 | 1,71 | 0,48 | 2,41 | 3,52 | 0,06 | 0,14 | 0,22 | 0,42 | 0,59 | 0,76 |
| Santa's Sleigh (Rare, 21,6 %) | 0,20 | 0,69 | 0,43 | 1,55 | 0,43 | 2,19 | 3,20 | 0,06 | 0,13 | 0,20 | 0,39 | 0,54 | 0,69 |

À lire : les quatre objets Rares gardent toujours le même ordre et les mêmes proportions entre eux ; ce qui change est seulement le total « Rare » de la ligne du dessus, réparti à 28,7 / 26,1 / 23,7 / 21,6 %.

Pour mémoire, le colis Commun de la zone 3 (33 % du rayon sans Server Luck ; il disparaît du rayon dès qu'une Server Luck tourne) :

| Profil | Commun | Peu commun | Rare | Peu commun : rapport au profil A |
| --- | --- | --- | --- | --- |
| A · Aucun boost (ou crochetage 4/4, identique) | 99,16 % | 0,83 % | 0,008 % | ×1,00 |
| B · ×3 Luck (dose 30 min) | 97,14 % | 2,83 % | 0,028 % | ×3,40 |
| C · ×2 Luck permanent (gamepass) | 98,20 % | 1,78 % | 0,018 % | ×2,14 |
| D · ×3 Luck + ×2 permanent (= ×6) | 93,48 % | 6,45 % | 0,065 % | ×7,73 |
| E · Server Luck ×2 | 98,20 % | 1,78 % | 0,018 % | ×2,14 |
| F · Server Luck ×8 | 90,76 % | 9,15 % | 0,091 % | ×10,97 |
| G · ×3 Luck + Server Luck ×8 (= ×11) | 86,37 % | 13,49 % | 0,135 % | ×16,17 |
| H · Crochetage 0 réussite sur 4, aucun boost | 99,77 % | 0,23 % | 0,002 % | ×0,28 |
| I · Crochetage 2 réussites sur 4, aucun boost | 99,46 % | 0,53 % | 0,005 % | ×0,64 |
| J · Crochetage 4 réussites sur 4, aucun boost | 99,16 % | 0,83 % | 0,008 % | ×1,00 |
| K · Crochetage 0 sur 4, avec ×3 Luck | 98,39 % | 1,59 % | 0,016 % | ×1,90 |
| L · Crochetage 2 sur 4, avec ×3 Luck | 97,76 % | 2,22 % | 0,022 % | ×2,66 |
| M · Crochetage 4 sur 4, avec ×3 Luck | 97,14 % | 2,83 % | 0,028 % | ×3,40 |
| N · (en plus) Server Luck ×4 | 95,99 % | 3,97 % | 0,040 % | ×4,76 |
| O · (en plus) Événement LUCK ×3 seul | 97,54 % | 2,44 % | 0,024 % | ×2,92 |
| P · (en plus) Crochetage 1 sur 4, aucun boost | 99,61 % | 0,38 % | 0,004 % | ×0,46 |
| Q · (en plus) Crochetage 3 sur 4, aucun boost | 99,31 % | 0,68 % | 0,007 % | ×0,82 |

### 3.4 Meilleur colis de la zone 3 : le colis Rare (2 % du rayon)

Rareté de l'objet, pour TOUS les profils (A à Q) : **Commun 9,41 %, Peu commun 23,80 %, Rare 66,80 %**. La chance, de ×0,14 à ×110, ne change rien.

| Objet | Rareté | Chance (tous profils) |
| --- | --- | --- |
| Glass Ornament | Commun | 2,70 % |
| Stuffed Stocking | Commun | 2,45 % |
| Holly Wreath | Commun | 2,23 % |
| Golden Bell | Commun | 2,03 % |
| Snow Globe | Peu commun | 6,83 % |
| Nutcracker | Peu commun | 6,20 % |
| Snowman | Peu commun | 5,64 % |
| Gift Sack | Peu commun | 5,13 % |
| Decorated Tree | Rare | 19,16 % |
| Golden Reindeer | Rare | 17,41 % |
| Crystal Snowflake | Rare | 15,83 % |
| Santa's Sleigh | Rare | 14,39 % |

Seul le poids change dans ce colis (tableau suivant).

### 3.5 Poids (identique pour tous les colis) et vue d'ensemble du rayon

Poids de l'objet sorti :

| Profil | ≥ 250 kg (Huge et plus) | ≥ 1 t | ≥ 10 t | Poids moyen | Poids moyen : rapport à A |
| --- | --- | --- | --- | --- | --- |
| A · Aucun boost (ou crochetage 4/4, identique) | 6,27 % | 2,52 % | 0,311 % | 183 kg | ×1,00 |
| B · ×3 Luck (dose 30 min) | 11,61 % | 5,74 % | 0,925 % | 423 kg | ×2,31 |
| C · ×2 Luck permanent (gamepass) | 9,20 % | 4,22 % | 0,616 % | 307 kg | ×1,67 |
| D · ×3 Luck + ×2 permanent (= ×6) | 17,59 % | 9,89 % | 1,894 % | 763 kg | ×4,16 |
| E · Server Luck ×2 | 9,20 % | 4,22 % | 0,616 % | 307 kg | ×1,67 |
| F · Server Luck ×8 | 21,06 % | 12,48 % | 2,570 % | 987 kg | ×5,39 |
| G · ×3 Luck + Server Luck ×8 (= ×11) | 25,84 % | 16,22 % | 3,620 % | 1323 kg | ×7,22 |
| H · Crochetage 0 réussite sur 4, aucun boost | 2,90 % | 0,93 % | 0,091 % | 76 kg | ×0,42 |
| I · Crochetage 2 réussites sur 4, aucun boost | 4,89 % | 1,82 % | 0,205 % | 135 kg | ×0,74 |
| J · Crochetage 4 réussites sur 4, aucun boost | 6,27 % | 2,52 % | 0,311 % | 183 kg | ×1,00 |
| K · Crochetage 0 sur 4, avec ×3 Luck | 7,94 % | 3,59 % | 0,532 % | 266 kg | ×1,45 |
| L · Crochetage 2 sur 4, avec ×3 Luck | 9,97 % | 4,74 % | 0,735 % | 349 kg | ×1,91 |
| M · Crochetage 4 sur 4, avec ×3 Luck | 11,61 % | 5,74 % | 0,925 % | 423 kg | ×2,31 |
| N · (en plus) Server Luck ×4 | 13,75 % | 7,17 % | 1,242 % | 538 kg | ×2,93 |
| O · (en plus) Événement LUCK ×3 seul | 10,95 % | 5,28 % | 0,818 % | 386 kg | ×2,11 |
| P · (en plus) Crochetage 1 sur 4, aucun boost | 4,02 % | 1,41 % | 0,149 % | 108 kg | ×0,59 |
| Q · (en plus) Crochetage 3 sur 4, aucun boost | 5,62 % | 2,18 % | 0,259 % | 160 kg | ×0,87 |

Le revenu étant proportionnel au poids, la dernière colonne est aussi le gain moyen de revenu dû au seul poids.

Revenu moyen de l'objet sorti, en $/s (espérance exacte ; « à 10 kg » = effet de la rareté seule, « avec le poids » = rareté et poids ensemble ; ces moyennes sont tirées vers le haut par de rares objets très lourds) :

| Profil | Colis Peu commun, à 10 kg | Colis Peu commun, avec le poids | Rapport à A | Colis Rare, avec le poids | Rapport à A | Colis au hasard du rayon, avec le poids | Rapport à A |
| --- | --- | --- | --- | --- | --- | --- | --- |
| A · Aucun boost (ou crochetage 4/4, identique) | 2 798 | 55 541 | ×1,00 | 890 057 | ×1,00 | 54 834 | ×1,00 |
| B · ×3 Luck (dose 30 min) | 4 359 | 231 837 | ×4,17 | 2 057 090 | ×2,31 | 195 511 | ×3,57 |
| C · ×2 Luck permanent (gamepass) | 3 541 | 128 057 | ×2,31 | 1 489 753 | ×1,67 | 115 105 | ×2,10 |
| D · ×3 Luck + ×2 permanent (= ×6) | 7 148 | 746 966 | ×13,45 | 3 705 566 | ×4,16 | 571 178 | ×10,42 |
| E · Server Luck ×2 | 3 541 | 128 057 | ×2,31 | 1 489 753 | ×1,67 | 168 704 | ×3,08 |
| F · Server Luck ×8 | 9 208 | 1 258 504 | ×22,66 | 4 793 884 | ×5,39 | 1 364 037 | ×24,88 |
| G · ×3 Luck + Server Luck ×8 (= ×11) | 12 486 | 2 258 365 | ×40,66 | 6 427 025 | ×7,22 | 2 382 803 | ×43,45 |
| H · Crochetage 0 réussite sur 4, aucun boost | 2 324 | 19 634 | ×0,35 | 370 444 | ×0,42 | 20 508 | ×0,37 |
| I · Crochetage 2 réussites sur 4, aucun boost | 2 562 | 37 521 | ×0,68 | 655 169 | ×0,74 | 38 129 | ×0,70 |
| J · Crochetage 4 réussites sur 4, aucun boost | 2 798 | 55 541 | ×1,00 | 890 057 | ×1,00 | 54 834 | ×1,00 |
| K · Crochetage 0 sur 4, avec ×3 Luck | 3 385 | 131 143 | ×2,36 | 1 290 339 | ×1,45 | 113 145 | ×2,06 |
| L · Crochetage 2 sur 4, avec ×3 Luck | 3 876 | 179 364 | ×3,23 | 1 695 771 | ×1,91 | 153 359 | ×2,80 |
| M · Crochetage 4 sur 4, avec ×3 Luck | 4 359 | 231 837 | ×4,17 | 2 057 090 | ×2,31 | 195 511 | ×3,57 |
| N · (en plus) Server Luck ×4 | 5 239 | 369 253 | ×6,65 | 2 611 515 | ×2,93 | 436 186 | ×7,95 |
| O · (en plus) Événement LUCK ×3 seul | 4 052 | 181 716 | ×3,27 | 1 875 067 | ×2,11 | 158 528 | ×2,89 |
| P · (en plus) Crochetage 1 sur 4, aucun boost | 2 443 | 28 701 | ×0,52 | 522 896 | ×0,59 | 29 604 | ×0,54 |
| Q · (en plus) Crochetage 3 sur 4, aucun boost | 2 680 | 46 432 | ×0,84 | 776 396 | ×0,87 | 46 491 | ×0,85 |

Vue d'ensemble : rareté de l'objet pour un colis pris au hasard sur un rayon de la zone 3 (rayon rempli avec la Server Luck du profil, section 2.7) :

| Profil | Commun | Peu commun | Rare | Rare : rapport à A |
| --- | --- | --- | --- | --- |
| A · Aucun boost (ou crochetage 4/4, identique) | 49,88 % | 48,17 % | 1,95 % | ×1,00 |
| B · ×3 Luck (dose 30 min) | 48,82 % | 47,76 % | 3,42 % | ×1,75 |
| C · ×2 Luck permanent (gamepass) | 49,38 % | 47,98 % | 2,65 % | ×1,36 |
| D · ×3 Luck + ×2 permanent (= ×6) | 46,93 % | 47,03 % | 6,04 % | ×3,09 |
| E · Server Luck ×2 | 25,33 % | 70,73 % | 3,94 % | ×2,02 |
| F · Server Luck ×8 | 23,25 % | 64,91 % | 11,85 % | ×6,07 |
| G · ×3 Luck + Server Luck ×8 (= ×11) | 22,04 % | 61,54 % | 16,42 % | ×8,42 |
| H · Crochetage 0 réussite sur 4, aucun boost | 50,19 % | 48,30 % | 1,51 % | ×0,77 |
| I · Crochetage 2 réussites sur 4, aucun boost | 50,03 % | 48,24 % | 1,73 % | ×0,89 |
| J · Crochetage 4 réussites sur 4, aucun boost | 49,88 % | 48,17 % | 1,95 % | ×1,00 |
| K · Crochetage 0 sur 4, avec ×3 Luck | 49,48 % | 48,02 % | 2,50 % | ×1,28 |
| L · Crochetage 2 sur 4, avec ×3 Luck | 49,15 % | 47,89 % | 2,96 % | ×1,52 |
| M · Crochetage 4 sur 4, avec ×3 Luck | 48,82 % | 47,76 % | 3,42 % | ×1,75 |
| N · (en plus) Server Luck ×4 | 24,70 % | 68,98 % | 6,31 % | ×3,24 |
| O · (en plus) Événement LUCK ×3 seul | 49,03 % | 47,84 % | 3,13 % | ×1,60 |
| P · (en plus) Crochetage 1 sur 4, aucun boost | 50,11 % | 48,27 % | 1,62 % | ×0,83 |
| Q · (en plus) Crochetage 3 sur 4, aucun boost | 49,95 % | 48,20 % | 1,84 % | ×0,94 |

Les profils E, F, G et N gagnent surtout par le rayon (plus aucun colis Commun), les profils personnels B, C, D seulement par le contenu.

### 3.6 Caisse exclusive

| Chance du joueur | Disco Ball (Épique) | Golden Gramophone (Épique) | Golden Rocket (Légendaire) | Crystal Skull (Mythique) | Neon Jukebox (Secret) | Golden Planet (Divin) |
| --- | --- | --- | --- | --- | --- | --- |
| ×1 (aucun boost) | 30 % | 30 % | 25 % | 10 % | 4 % | 1 % |
| ×1,5 (pour l'exemple) | 20 % | 20 % | 37,5 % | 15 % | 6 % | 1,5 % |
| ×2 (×2 permanent, ou Server ×2) | 10 % | 10 % | 50 % | 20 % | 8 % | 2 % |
| ×2,5 (plafond) | 0 % | 0 % | 62,5 % | 25 % | 10 % | 2,5 % |
| ×3 (×3 Luck) | 0 % | 0 % | 62,5 % | 25 % | 10 % | 2,5 % |
| ×8 (Server ×8) | 0 % | 0 % | 62,5 % | 25 % | 10 % | 2,5 % |
| ×11 (×3 + Server ×8) | 0 % | 0 % | 62,5 % | 25 % | 10 % | 2,5 % |

Aucune chance réelle entre ×1 et ×2 n'existe aujourd'hui (les boosts valent ×2, ×3, ×4, ×6, ×8…) : en pratique il y a trois états, ×1, ×2 et « plafond ».

### 3.7 Contrôle par 100 000 tirages (vraies fonctions du serveur)

| Cas | Commun tiré / exact | Peu commun tiré / exact | Rare tiré / exact | ≥ 250 kg tiré / exact | ≥ 1 t | ≥ 10 t |
| --- | --- | --- | --- | --- | --- | --- |
| A, colis Peu commun | 26,26 / 26,10 | 72,79 / 72,96 | 0,95 / 0,94 | 6,19 / 6,27 | 2,52 / 2,52 | 0,31 / 0,31 |
| B (×3 Luck), colis Peu commun | 25,55 / 25,51 | 71,28 / 71,30 | 3,17 / 3,19 | 11,66 / 11,61 | 5,80 / 5,74 | 0,91 / 0,93 |
| G (×3 + Server ×8), colis Peu commun | 22,33 / 22,43 | 62,85 / 62,70 | 14,82 / 14,87 | 25,80 / 25,84 | 16,15 / 16,22 | 3,56 / 3,62 |
| G, colis Rare | 9,40 / 9,41 | 23,80 / 23,80 | 66,80 / 66,80 | 25,92 / 25,84 | 16,23 / 16,22 | 3,54 / 3,62 |
| H (crochetage 0/4), colis Peu commun | 26,40 / 26,28 | 73,34 / 73,46 | 0,26 / 0,26 | 2,99 / 2,90 | 0,99 / 0,93 | 0,10 / 0,09 |
| L (crochetage 2/4, ×3), colis Peu commun | 25,75 / 25,69 | 71,70 / 71,82 | 2,55 / 2,49 | 10,00 / 9,97 | 4,80 / 4,74 | 0,77 / 0,73 |

Écart le plus grand sur un objet : 0,22 point.

### 3.8 Rareté selon la chance du tirage, colis Peu commun de la zone 3 (courbe complète)

| Chance du tirage | Commun | Peu commun | Rare |
| --- | --- | --- | --- |
| ×0,143 | 26,33 % | 73,59 % | 0,08 % |
| ×0,571 | 26,26 % | 73,41 % | 0,33 % |
| ×1 | 26,20 % | 73,23 % | 0,57 % |
| ×1,5 | 26,12 % | 73,02 % | 0,85 % |
| ×2 | 26,05 % | 72,82 % | 1,13 % |
| ×3 | 25,90 % | 72,41 % | 1,69 % |
| ×5 | 25,62 % | 71,60 % | 2,78 % |
| ×8 | 25,19 % | 70,42 % | 4,38 % |
| ×10 | 24,92 % | 69,66 % | 5,42 % |
| ×24 | 23,16 % | 64,75 % | 12,09 % |
| ×30 | 22,49 % | 62,85 % | 14,66 % |
| ×80 | 18,07 % | 50,51 % | 31,42 % |
| ×110 | 16,16 % | 45,18 % | 38,65 % |

## 4. Ce qui peut paraître « bizarre », avec les chiffres

1. **Le meilleur colis d'une zone est insensible à la chance pour la rareté.** Colis Rare en zone 3 : 66,80 % de Rare à ×1 comme à ×110. Cause : la chance ne multiplie que les raretés au-dessus du colis (2.3, point 4) et les raretés absentes de la zone valent 0 (point 2). C'est vrai dans chaque zone pour son colis le plus haut (Peu commun en zone 1, Rare en zones 2 et 3, Épique en zone 4, Légendaire en zone 5, Secret en zone 6). Un joueur qui achète ×3 Luck puis ouvre le colis qu'il convoite le plus n'y gagne que du poids.

2. **Un gros multiplicateur sur un très petit nombre.** Dans le colis Peu commun, Rare vaut 0,57 % à ×1 parce que la montée d'un cran est divisée par 20 (10 × 0,05 = 0,5 sur 87,79). ×3 Luck donne en moyenne ×5,91 de chance et fait passer Rare de 0,94 % à 3,19 % : rapport ×3,4, mais 96,8 % des ouvertures donnent toujours Commun ou Peu commun, et la part de Commun ne baisse presque pas (26,10 % → 25,51 %). Le joueur lit « ×3 » ou « ×5,9 » et voit des pourcentages presque identiques sur 2 lignes sur 3.

3. **La chance ne fait pas baisser les raretés sous le colis.** Commun et Peu commun perdent la même fraction (ils se partagent ce que Rare prend) : avec ×3 + Server ×8, le colis Peu commun donne encore 22,4 % de Commun. « Plus de chance » ne veut jamais dire « moins de Commun » de façon visible.

4. **Dans une rareté, la chance ne choisit pas l'objet.** Les quatre Rares restent à 28,7 / 26,1 / 23,7 / 21,6 % du total Rare, et le plus rentable (rang 4, Santa's Sleigh) reste le moins fréquent à toute chance. Dans la vue « Odds », toutes les lignes d'une même rareté bougent du même facteur.

5. **Les boosts achetés comptent deux fois, l'événement une seule.** Avec ×3 Luck, les lignes ×8 et ×10 passent de 2 % à 6 % des ouvertures ET tout est multiplié par 3 : chance moyenne ×5,91, pas ×5,01 (ce que donne l'événement LUCK ×3). Avec Server ×8 : ×21,76 en moyenne pour un « ×8 » affiché à l'achat ; 16 % des ouvertures sont à ×64 ou ×80. La distribution devient très inégale : beaucoup d'ouvertures à la valeur de base du boost, quelques-unes énormes.

6. **Addition ici, multiplication là.** ×3 Luck + Server ×8 = ×11 (additif), mais ×3 Luck + ×2 permanent = ×6 (produit, les deux sont « personnels »), et les trois ensemble = ×14. Le gamepass ×2 vaut donc +3 pour qui a la dose ×3, +1 seul, et « ×2 » d'un boost personnel ne pèse pas comme « ×2 » du serveur une fois cumulés.

7. **Le crochetage affiche un gain et tire avec moins.** Joueur sans boost, 4 réussites : chance affichée moyenne ×7,67, tirage à ×1,67 (Rare 0,94 %). 2 réussites : affichée ×4,67, tirage ×1,06 (Rare 0,60 %). 0 réussite : affichée ×1,67, tirage ×0,46 (Rare 0,26 %, poids moyen 76 kg au lieu de 183 kg). Deux lectures possibles d'un même écran : « +6 de luck » montré, mais au mieux le tirage d'un joueur qui n'a pas la compétence. **Acheter la compétence de crochetage ne peut que dégrader les tirages** (égal à 4 sur 4, pire sinon) ; son seul gain est le spectacle. À l'inverse, la chance affichée et le pourcentage ne sont plus liés par une règle que le joueur peut deviner.

8. **Le crochetage pénalise surtout les joueurs sans boost.** 0 réussite divise la chance du tirage par 7 à base ×1, par 3 à base ×3, par 1,55 à base ×11. Rare, colis Peu commun, 0 réussite contre 4 : ×0,28 sans boost (0,26 % contre 0,94 %), ×0,56 avec ×3 Luck (1,79 % contre 3,19 %).

9. **Server Luck : ×2, ×4 et ×8 donnent le même rayon.** En zone 3 le plafond du rayon est à ×1,49 ; en zones 4 à 6 à ×1,63 ; en zone 2 à ×3,85 ; en zone 1 à ×33. Dès ×2, les rayons des zones 3 à 6 n'ont plus aucun colis de la rareté la plus basse et ne s'améliorent plus : en zone 3, 97,0 % de Peu commun et 3,0 % de Rare, que le serveur ait ×2 ou ×8. Le ×4 et le ×8 ne jouent plus que sur le contenu et le poids.

10. **Caisse exclusive : plafond à ×2,5.** ×3 Luck seul la sature (plus d'Épique, 62,5 / 25 / 10 / 2,5 %). Tout boost au-delà (Server ×8, ×11, ×14) ne change plus rien, alors que la vue « Odds » de la caisse annonce suivre « la chance actuelle du joueur ». Le Divin passe de 1 % à 2,5 % au mieux.

11. **Le poids pèse plus que la rareté dans le gain, mais la vue « Odds » ne le montre pas.** ×3 Luck : poids moyen ×2,31 (donc revenu moyen ×2,31 à rareté égale), ≥ 10 t de 0,31 % à 0,93 % ; dans le colis Peu commun, la rareté seule n'apporte que ×1,56 de revenu moyen, les deux ensemble ×4,17. ×3 + Server ×8 : poids moyen ×7,2, ≥ 1 t 16,2 %. Dans le meilleur colis, c'est le seul effet. Comme les ouvertures à très forte chance cumulent rareté et poids, le revenu moyen monte plus vite que le boost annoncé : ×22,7 pour un colis Peu commun sous Server ×8, ×40,7 avec ×3 Luck en plus (tableau 3.5). Les paliers lourds ne sont pas multipliés par la chance mais par une puissance de la chance (250–500 kg : L^0,44), d'où des rapports qui ne ressemblent pas au « ×N » affiché.

12. **Le compteur affiché n'est pas la chance.** Zone 3 : « ×10K » = vraie ×1, « ×1M » = vraie ×40. Un passage de « ×10K » à « ×177K » (17,7 fois plus à l'écran) correspond à ×10 réel et, dans le colis Peu commun, à Rare 0,57 % → 5,42 %. Sans crochetage, les gains visuels des coups peuvent encore multiplier le compteur par 4 sans rien changer au tirage. La cote « 1 IN N » de l'objet, elle, ne bouge jamais avec les boosts.

13. **Sans aucun boost, la chance « de base » n'est pas ×1 mais ×1,67 en moyenne**, et 45 % des ouvertures ont déjà un ×N au-dessus de ×1. Les pourcentages « à ×1 » des tables (Rare 0,57 %) ne sont donc jamais ceux du joueur réel (0,94 %).

## 5. Questions ouvertes pour l'IA qui relit (rien n'est tranché)

1. Le meilleur colis de chaque zone doit-il rester insensible à la chance pour la rareté ? Si non, sur quoi la chance devrait-elle agir (la rareté du colis elle-même, le rang de l'objet, autre chose) sans faire sortir des raretés que la zone n'a pas ?
2. Le facteur 0,05 par cran (`ShelfStepUp`) rend la montée de rareté presque invisible sans boost et encore faible avec ×3 Luck. Est-ce le bon réglage au regard du prix des boosts et de ce que le joueur lit ?
3. La chance doit-elle aussi déplacer l'objet à l'intérieur d'une rareté (vers les rangs les plus rentables) ?
4. Double prise en compte des boosts achetés (table du ×N puis produit) : voulu, ou une seule des deux suffit-elle ? Quel effet sur la valeur perçue d'un « ×3 » qui vaut ×5,9 en moyenne mais ×3 une ouverture sur deux ?
5. Règle mixte addition / multiplication (×3 + Server ×8 = ×11, ×3 + ×2 permanent = ×6) : faut-il une seule règle ? Laquelle rend les offres comparables et les prix cohérents (199 R$ permanent, 19 / 49 / 99 R$ pour 30 min de serveur) ?
6. Crochetage : faut-il que le tirage suive la chance affichée ? Sinon, comment présenter le recalage pour qu'un joueur qui réussit 2 tests sur 4 ne soit pas moins bien servi qu'un joueur qui n'a pas la compétence ? Faut-il que la compétence apporte un gain réel ?
7. Pénalité du crochetage raté plus forte pour les joueurs sans boost (÷7) que pour les payeurs (÷1,5 à ÷3) : acceptable ?
8. Server Luck et rayon : le plafond atteint dès ×1,5 à ×1,6 dans les zones 3 à 6 rend les ×4 et ×8 identiques au ×2 pour le rayon. Faut-il une autre règle de déplacement (par exemple proportionnelle, sans vider la rareté la plus basse) ?
9. Caisse exclusive : même question pour le plafond à ×2,5. Faut-il une règle sans plafond, ou au contraire des chances fixes clairement annoncées ?
10. Poids : exposants progressifs (0 à 1) et revenu proportionnel au poids font du poids le principal gain d'un boost. Est-ce l'intention ? Faut-il le montrer dans la vue « Odds » ?
11. Affichage : l'échelle par zone (×100 par zone) et les gains visuels éloignent le nombre montré du pourcentage réel. Quelle présentation garderait le plaisir des grands nombres sans donner l'impression que « la luck monte mais pas les pourcentages » ?
12. Absence de plafond global (jusqu'à ×110, ×140 avec le ×2 permanent, ×3 de plus pendant l'événement) : quels garde-fous pour l'économie (poids moyen ×7 et plus, 9 % d'objets ≥ 10 t à ×110) ?
