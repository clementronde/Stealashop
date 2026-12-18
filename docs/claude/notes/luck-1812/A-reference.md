# Étude Luck 18/12 — partie A : référence, carte du ×N aléatoire, Luck déterministe équivalente, boosts

Base : `main` à `b2c0b70e`. Étude seulement : aucun fichier de `src/` ni aucune valeur de jeu modifiés.
Points 1, 3 et 8 de la demande de Cantin du 18/12.

- Script : `tools/ironix/equilibrage/sim-v1/etudes/luck-1812/A-reference/` (`bash run.sh`, environ 90 s). Il charge les vrais modules hors Studio (même montage que les bancs `chancesvraies`, `odds2`, `luckrecal`) : `OpenLuck`, `Config/ShelfOpen`, `ShelfBoxes.ContentWeights`, `Items`, `ItemWeight`, `Config/Weight`, `Config/Mutations`, `Formulas.ItemIncome`, `ChanceDetails`, `ItemOdds`, `LuckRecal`, `Lockpick`.
- Méthode : **espérances et quantiles exacts** (somme sur les 7 lignes du ×N, les raretés, les objets, les 8 cas d'effet et les 13 paliers de poids ; dans un palier la loi log-uniforme d'`ItemWeight.drawIn`, dans le dernier la loi de Pareto ; l'arrondi du poids au dixième de kilo est négligé).
- Contrôle 1 : mes raretés = `ChanceDetails.Box` pour tous les colis des 6 zones (écart max 6e-14 point).
- Contrôle 2 : 300 000 tirages des vraies fonctions du serveur (`drawLuck`, `drawLuckV2`, `drawShelfContent` extraites de `StoreHeistService`, `ItemWeight.Roll`, `Mutations.Roll`) sur 3 colis : quantiles à 1–4 % près, fréquences dans le bruit (`A-controle-tirages.csv`). Le revenu MOYEN tiré s'écarte de 2 à 10 % : normal, voir 2.5.
- Supposé, non mesuré : rien sur le comportement réel des joueurs (aucune donnée de jeu utilisée ici).

Données brutes (même dossier, séparateur `;`, point décimal) :

| Fichier | Contenu |
| --- | --- |
| `A-ref-rarete.csv` | % par rareté, 6 zones × chaque colis + « rayon » ; référence, Luck fixe ×1, ×1,67, ×2 ; contrôle `ChanceDetails` |
| `A-ref-objets.csv` | % par objet (chaque colis et rayon), revenu à 10 kg, cote réelle « 1 sur N » (`ItemOdds.Chance`) |
| `A-ref-poids.csv` | 13 paliers, cumuls (≥ 250 kg … ≥ 100 t), poids moyen, quantiles ; référence et Luck fixe ×1 à ×10 |
| `A-ref-mutations.csv` | 7 effets, sans boost et sous Server Luck ×2 / ×4 / ×8 |
| `A-ref-revenus.csv` | revenu moyen, P10, P25, médiane, P75, P90, P99, P99,9 ; référence, ×N indépendants, Luck fixe ×1, ×1,6, ×1,67, ×1,7, ×2, et « deux valeurs » |
| `A-ref-extremes.csv` | combinaisons rareté × poids × mutation ; référence, ×N indépendants, Luck fixe |
| `A-luck-equivalente.csv`, `A-luck-equivalente-poids.csv` | Luck fixe qui reproduit chaque caractéristique |
| `A-luck-fixe-ecarts.csv` | écart à la référence de chaque Luck fixe candidate (×1 à ×3) |
| `A-table-xN.csv`, `A-boosts.csv`, `A-boosts-colis.csv`, `A-boosts-caisse-rayon.csv` | boosts : table du ×N, valeur réelle, règle actuelle (« actuel ») et boost compté une seule fois (« simple ») |

## 0. Les 8 résultats à retenir

1. Le ×N aléatoire est bien actif sur **tous** les chemins d'ouverture de colis à chance (rayons de magasin, camion, fourgon, Fortune Tower, pluie d'objets). Il n'entre ni dans la roue, ni dans la caisse exclusive, ni dans les cadeaux, ni dans les mutations.
2. **Référence = joueur sans boost, sans crochetage** (et, aujourd'hui, joueur à 4/4 : écart 0 vérifié sur les 7 lignes). Luck moyenne ×1,67, mais 55 % des ouvertures sont à ×1.
3. **Rareté** : une Luck fixe ×1,66 reproduit la référence à 0,6 % près dans les 6 zones. Pour la rareté, « ×1,67 » est donc le bon équivalent.
4. **Poids** : l'équivalent est plus bas et dépend du seuil : ×1,48 (≥ 50 kg), ×1,52 (≥ 250 kg), ×1,56 (≥ 1 t), ×1,58 (poids moyen), ×1,62 (≥ 10 t). Une Luck fixe ×1,67 donne des objets un peu plus lourds que la référence (+3,6 % de poids moyen, +4,8 % d'objets ≥ 250 kg).
5. **Mutations** : le ×N n'y entre pas. Référence : 14,2 % d'objets avec effet, multiplicateur moyen ×1,193. Seule la Server Luck les change, et **à ×8 tout objet a un effet** (100 %).
6. **Corrélation** : le ×N partagé fait sortir ensemble « rareté qui monte » et « objet lourd ». Sa suppression retire de 20 % (≥ 250 kg) à 34 % (≥ 10 t) des jackpots « rareté au-dessus du colis ET lourd », et 3 à 6 % du revenu moyen d'un rayon. Médianes, P90 et P99 ne bougent presque pas.
7. **Aucune valeur unique ne tient tout** : ×1,58 tient le poids et la médiane, ×1,66 la rareté, ×1,65 à ×1,72 le revenu moyen du rayon, ×1,94 les jackpots rareté + poids. Compromis chiffrés en 3.
8. **Double prise en compte** : la retirer baisse tous les boosts vendus par rapport à aujourd'hui (Luck moyenne : ×3 Luck −15 %, ×2 permanent −8 %, Server ×8 −39 %, cumul ×3 + ×2 + Server ×8 −54 %), mais les ramène exactement à leur étiquette. Détail en 4.

## 1. Carte du multiplicateur aléatoire

### 1.1 Où il est défini et tiré

| Élément | Fichier | Rôle |
| --- | --- | --- |
| `ShelfOpen.LuckTable` | `src/shared/Config/ShelfOpen.luau:67` | La table : ×1 (55), ×1,5 (20), ×2 (12), ×3 (7), ×5 (4), ×8 (1,5), ×10 (0,5) |
| `drawLuck()` | `src/server/Services/StoreHeistService.luau:3032` | Tire le ×N dans la table de base ; garde le résultat dans `lastTableLuck` |
| `drawLuckV2(player, tableOn, event)` | même fichier, ligne 3070 | Modèle « R2 » (`Features.LuckModelV2 = true`) : sans boost, reprend le ×N de `drawLuck` ; avec boost, RE-TIRE dans `OpenLuck.LuckTable(table, chance achetée)` puis `OpenLuck.Combine` |
| `OpenLuck.LuckTable(entries, bought)` | `src/shared/OpenLuck.luau:225` | Table modifiée : lignes ≥ `LuckV2.BoostedMinLuck` (= 8 : le ×8 et le ×10) × chance achetée, prises sur la ligne ×1 (`OpenLuck.Shift`) |
| `ShelfOpen.LuckV2.BoostedMinLuck` | `Config/ShelfOpen.luau:171` | Seuil de la double prise en compte |
| `ShelfOpen.Reveal.TableLuck` | `Config/ShelfOpen.luau:126` | Interrupteur existant : `false` = ×N toujours 1 (lu par `startReveal`, `ChanceDetails`, `ItemOdds`) |

### 1.2 Chemins d'ouverture

| Chemin | ×N aléatoire ? | Détail |
| --- | --- | --- |
| Colis de rayon de magasin PNJ (`startReveal`) | **Oui** | `drawLuck` puis `drawLuckV2(player, Reveal.TableLuck, événement)` ; la même luck sert à la rareté (`drawShelfContent`) et au poids (`rollWeight`). Après crochetage : `LuckRecal.DrawLuck(base, finale)` |
| Camion, fourgon blindé, Fortune Tower (rayons d'événement, `startOpening` → `reveal`) | **Oui** | Même `drawLuck` + `drawLuckV2(player, true, LiveEventShelfLuck)` ; fourgon : plancher `MinLuck` ×2 (`ArmoredVan.V2.Softer`, luck moyenne sans boost ×2,32) ; Fortune Tower quand `ExactRarity` est posé : la luck ne sert qu'au poids. Pas de `ShelfStepUp`, pas de crochetage |
| Pluie d'objets (`StoreHeistService.DrawForZone`, `ItemRainService`) | **Oui**, table de base seule | `drawLuck()` sans boost, rareté et poids avec ce ×N |
| 1er colis du tuto | Non | `SetLuckOverride` : ×1,5 imposé (`Tutorial.ShelfLuck`), contenu imposé |
| 2e colis du tuto | Non, mais **dépend de la table** | ×10 imposé (`Tutorial.SecondBoxLuck`, « le haut de LuckTable ») |
| Choix de l'admin (`ForceNextUnbox`), méga tirage d'un admin | ×N tiré puis multiplié (méga) | Outils de test |
| Roue (`WheelService.drawLucky`) | Non | `OpenLuck.Bought({Server, Personal})` + `OpenLuck.Shift` |
| Caisse exclusive (`ChanceDetails.CrateWeights`) | Non | `OpenLuck.Combine` sans ×N ; plafond de fait à ×2,5 |
| Cadeaux, récompenses, colis de zone offerts (`UnboxService`) | Non | Poids tiré à ×1 (`GIFT_WEIGHT_LUCK = 1`), chances fixes |
| Mutations d'effet (`drawMutation`) | Non | Server Luck seule (`Mutations.Roll(random, serverLuck)`) |
| Rareté des colis mis en rayon (`drawRarity`, `OpenLuck.StockOdds`) | Non | Server Luck seule |

### 1.3 Dépendances (tout ce qui lit la table ou suppose qu'elle existe)

| Dépendance | Fichier | Ce qui casse ou change si la table disparaît |
| --- | --- | --- |
| Vue « Odds » (colonnes Now / After) | `src/shared/ChanceDetails.luau:211-240` | Moyenne sur les lignes du ×N et sur `OpenLuck.LuckTable` : à refaire sur la Luck déterministe |
| Cote « 1 IN N » | `src/shared/ItemOdds.luau:95` | Moyenne sur `ShelfOpen.LuckTable` (rareté ET classe de taille avec le même ×N) : toutes les cotes bougent un peu |
| Durée de la montée du compteur | `src/shared/ShelfOpenState.luau:77-90` | `riseTime` calé sur la plus forte ligne de la table |
| Échelle de croissance de la caisse | `src/client/Controllers/ShelfOpen/Logic.luau:57` (`Logic.MaxLuck`) | Maximum de la table |
| Cinématique v22b | `src/client/Controllers/ShelfOpen/CinemaV22.luau:210` | `rayon.LuckTable[1].Luck` = chance de départ du mode référence |
| Échelle d'affichage par zone | `Config/ShelfOpen.ZoneDisplay.LuckRef = 40` | Défini comme « ×10 tiré × 4 (gains des coups) » : le haut de la zone suppose le ×10 |
| Gains visuels des coups | `Config/Unbox.New.HitLuck`, `Shared/UnboxPlan` (`planLuck`, `hitsFinal`) | Partent de la luck tirée (la base) |
| Crochetage et recalage | `Shared/Lockpick.OpenLuck`, `Shared/LuckRecal.DrawLuck` | Base = luck tirée ; « +1,5 par réussite » pensé pour une base ×1 à ×10 |
| Tuto | `Config/Tutorial.luau:284-290` | ×1,5 et ×10 justifiés par la table |
| Commentaires d'équilibrage | `Config/Rarities.luau:263` (ZoneOdds réglées « × chance moyenne de LuckTable »), `Config/Weight.luau:213` | Hypothèses à remettre à jour |
| Bancs | `chancesvraies-banc`, `odds2-banc` (`attentes.py`), `luckrecal-banc`, `evdecisions-banc`, `freegift-banc`, `l795-banc` | Extraient `drawLuck` / `drawLuckV2` du texte ou portent des attentes chiffrées sur la table |
| Simulateur | `tools/ironix/equilibrage/*.luau` (ancien) ; `sim-v1` ne lit pas la table | — |

### 1.4 La double prise en compte

Avec une chance achetée B > 1 (`OpenLuck.Bought` : Server + personnelle, additif), le boost agit deux fois : (1) les lignes ×8 et ×10 de la table passent de 1,5 % et 0,5 % à 1,5 × B % et 0,5 × B %, pris sur la ligne ×1 ; (2) le ×N tiré est multiplié par B. L'événement et le cadeau du groupe ne modifient pas la table (comptés une fois).

| Chance achetée | P(×8 ou ×10) | Luck moyenne actuelle | Comptée une fois (1,67 × B) | Surplus dû à la table |
| --- | --- | --- | --- | --- |
| ×1 | 2 % | ×1,67 | ×1,67 | — |
| ×2 | 4 % | ×3,64 | ×3,34 | +9 % |
| ×3 | 6 % | ×5,91 | ×5,01 | +18 % |
| ×4 | 8 % | ×8,48 | ×6,68 | +27 % |
| ×6 | 12 % | ×14,52 | ×10,02 | +45 % |
| ×8 | 16 % | ×21,76 | ×13,36 | +63 % |
| ×11 | 22 % | ×34,87 | ×18,37 | +90 % |
| ×14 | 28 % | ×50,68 | ×23,38 | +117 % |

Le surplus grandit avec le boost : c'est lui qui rend les cumuls explosifs (voir 4.3).

## 2. La distribution de référence (sans boost, sans crochetage)

### 2.1 Rareté de l'objet, par zone et par colis (en %)

Colonnes : part du colis dans le rayon ; puis % de chaque rareté d'objet. « Rayon » = un colis pris au hasard sur le rayon.

| Zone | Colis | Part du rayon | Commun | Peu commun | Rare | Épique | Légendaire | Mythique | Secret |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Commun | 97 | 99,17 | 0,83 | | | | | |
| 1 | Peu commun | 3 | 26,35 | 73,65 | | | | | |
| 1 | **Rayon** | | 96,98 | 3,02 | | | | | |
| 2 | Commun | 74 | 99,16 | 0,83 | 0,008 | | | | |
| 2 | Peu commun | 24,8 | 26,10 | 72,96 | 0,94 | | | | |
| 2 | Rare | 1,2 | 9,41 | 23,80 | 66,80 | | | | |
| 2 | **Rayon** | | 79,96 | 19,00 | 1,04 | | | | |
| 3 | Commun | 33 | 99,16 | 0,83 | 0,008 | | | | |
| 3 | Peu commun | 65 | 26,10 | 72,96 | 0,94 | | | | |
| 3 | Rare | 2 | 9,41 | 23,80 | 66,80 | | | | |
| 3 | **Rayon** | | 49,88 | 48,17 | 1,95 | | | | |
| 4 | Commun | 38,5 | 99,16 | 0,83 | 0,008 | 0,0001 | | | |
| 4 | Peu commun | 37,5 | 26,10 | 72,95 | 0,94 | 0,011 | | | |
| 4 | Rare | 21,2 | 9,32 | 23,59 | 66,22 | 0,87 | | | |
| 4 | Épique | 2,8 | 3,39 | 9,03 | 22,57 | 65,01 | | | |
| 4 | **Rayon** | | 50,03 | 32,93 | 15,03 | 2,01 | | | |
| 5 | Peu commun | 38,7 | | 98,71 | 1,27 | 0,015 | 0,0001 | | |
| 5 | Rare | 37,5 | | 26,02 | 73,02 | 0,96 | 0,011 | | |
| 5 | Épique | 21 | | 9,26 | 23,16 | 66,70 | 0,88 | | |
| 5 | Légendaire | 2,8 | | 3,45 | 9,20 | 22,99 | 64,37 | | |
| 5 | **Rayon** | | | 50,00 | 32,99 | 15,02 | 1,99 | | |
| 6 | Rare | 38,9 | | | 98,70 | 1,29 | 0,015 | 0,0001 | < 0,0001 |
| 6 | Épique | 36,4 | | | 25,52 | 73,50 | 0,96 | 0,011 | 0,0001 |
| 6 | Légendaire | 24,235 | | | 9,44 | 23,60 | 66,07 | 0,88 | 0,0098 |
| 6 | Mythique | 0,42 | | | 3,38 | 9,01 | 22,54 | 64,23 | 0,84 |
| 6 | Secret | 0,045 | | | 2,03 | 3,55 | 8,63 | 22,34 | 63,45 |
| 6 | **Rayon** | | | | 49,99 | 33,02 | 16,47 | 0,497 | 0,0345 |

Le meilleur colis de chaque zone est insensible à la luck (aucune rareté de la zone au-dessus). Dans les autres, la part « au-dessus du colis » vaut 0,83 à 1,29 % en référence, contre 0,50 à 0,78 % à Luck fixe ×1 : **×1 retire 40 % des montées de rareté**.

### 2.2 Objets

Dans une rareté, la part de chaque objet ne dépend jamais de la luck (`DrawWeight`) : 28,68 / 26,07 / 23,70 / 21,55 % à 4 objets, 36,56 / 33,23 / 30,21 % à 3. Exemples sur un colis au hasard du rayon (liste complète, chaque colis : `A-ref-objets.csv`) :

| Zone | Objet (rareté) | Revenu à 10 kg | Référence | Luck fixe ×1 | Luck fixe ×1,67 |
| --- | --- | --- | --- | --- | --- |
| 3 | Glass Ornament (Commun) | 100 $/s | 14,30 % | 14,35 % | 14,30 % |
| 3 | Snow Globe (Peu commun) | 2 500 $/s | 13,82 % | 13,84 % | 13,82 % |
| 3 | Decorated Tree (Rare) | 62 500 $/s | 0,560 % | 0,490 % | 0,561 % |
| 3 | Santa's Sleigh (Rare) | 83 188 $/s | 0,420 % | 0,368 % | 0,421 % |
| 6 | Pegasus (Légendaire) | 39,1 B $/s | 6,02 % | 5,99 % | 6,02 % |
| 6 | Zeus' Lightning Bolt (Mythique) | 977 B $/s | 0,497 % | 0,412 % | 0,499 % |
| 6 | Solid Gold Toilet (Secret) | 24,4 T $/s | 0,0345 % | 0,0321 % | 0,0345 % |

### 2.3 Poids (identique dans toutes les zones et tous les colis)

| Mesure | Référence | Luck fixe ×1 | ×1,5 | ×1,67 | ×2 |
| --- | --- | --- | --- | --- | --- |
| ≥ 50 kg | 18,00 % | 16,05 % | 18,07 % | 18,65 % | 19,67 % |
| ≥ 250 kg (Huge et plus) | 6,27 % | 5,05 % | 6,22 % | 6,57 % | 7,21 % |
| ≥ 1 t | 2,52 % | 1,85 % | 2,45 % | 2,64 % | 2,99 % |
| ≥ 2,5 t (Colossal et plus) | 1,50 % | 1,05 % | 1,44 % | 1,56 % | 1,79 % |
| ≥ 10 t | 0,312 % | 0,200 % | 0,290 % | 0,320 % | 0,376 % |
| ≥ 50 t (Titan) / ≥ 100 t (Cosmic) | 0,0125 % / 0,0031 % | 0,0080 % / 0,0020 % | 0,0116 % / 0,0029 % | 0,0128 % / 0,0032 % | 0,0151 % / 0,0038 % |
| Poids moyen | 183 kg | 136 kg | 177 kg | 190 kg | 214 kg |
| Médiane | 13,2 kg | 12,6 kg | 13,3 kg | 13,4 kg | 13,8 kg |
| P90 / P99 | 125 kg / 4 157 kg | 95 kg / 2 679 kg | 125 kg / 3 951 kg | 135 kg / 4 313 kg | 155 kg / 4 940 kg |

Les 13 paliers : `A-ref-poids.csv`. Le poids médian ne bouge presque pas avec la luck : la luck ne travaille que dans le dernier tiers de la distribution.

### 2.4 Mutations d'effet

| Effet | Revenu | Référence (sans Server Luck) | Server ×2 | Server ×4 | Server ×8 |
| --- | --- | --- | --- | --- | --- |
| Aucun | ×1 | 85,8 % | 71,6 % | 43,2 % | **0 %** |
| Shiny | ×1,5 | 6 % | 12 % | 24 % | 42,3 % |
| Gold | ×2 | 3 % | 6 % | 12 % | 21,1 % |
| Neon | ×2,5 | 2 % | 4 % | 8 % | 14,1 % |
| Diamond | ×3 | 1,5 % | 3 % | 6 % | 10,6 % |
| Glitch | ×4 | 1 % | 2 % | 4 % | 7,0 % |
| Hacked | ×6 | 0,5 % | 1 % | 2 % | 3,5 % |
| Rainbow | ×10 | 0,2 % | 0,4 % | 0,8 % | 1,4 % |
| Multiplicateur moyen du revenu | | ×1,193 | ×1,386 | ×1,772 | ×2,359 |

Tirage à part, indépendant de la rareté, du poids et du ×N. Ni la luck personnelle, ni l'événement, ni le crochetage n'y entrent. Sous Server ×8, 14,2 % × 8 = 113,6 % : « aucun » est vide et le reste est ramené à 100 %. Tailles (Huge, Colossal, Titan, Cosmic) : ce sont des paliers de poids (2.3), pas un tirage de mutation.

### 2.5 Revenus de l'objet sorti ($/s, effet et poids compris)

| Zone | Colis | Moyen | P10 | Médian | P75 | P90 | P99 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Commun | 37,5 | 0,40 | 2,03 | 5,71 | 22,2 | 700 |
| 1 | Peu commun | 450 | 1,37 | 25,0 | 76,1 | 267 | 8 989 |
| 1 | **Rayon** | 49,9 | 0,40 | 2,11 | 6,23 | 27,0 | 801 |
| 2 | Commun | 337 | 3,29 | 16,8 | 46,7 | 185 | 5 813 |
| 2 | Peu commun | 6 626 | 11,5 | 262 | 820 | 3 088 | 106 727 |
| 2 | Rare | 106 184 | 76,8 | 5 165 | 16 826 | 60 432 | 2,05 M |
| 2 | **Rayon** | 3 167 | 3,91 | 25,2 | 148 | 805 | 23 997 |
| 3 | Commun | 3 366 | 32,9 | 168 | 467 | 1 848 | 58 127 |
| 3 | Peu commun | 66 261 | 115 | 2 622 | 8 203 | 30 877 | 1,07 M |
| 3 | Rare | 1,06 M | 768 | 51 650 | 168 260 | 604 324 | 20,5 M |
| 3 | **Rayon** | 65 417 | 61,0 | 1 080 | 5 159 | 22 338 | 774 578 |
| 4 | Commun | 33 909 | 329 | 1 681 | 4 667 | 18 479 | 581 248 |
| 4 | Peu commun | 703 871 | 1 153 | 26 229 | 82 053 | 308 977 | 10,7 M |
| 4 | Rare | 14,1 M | 7 836 | 507 095 | 1,69 M | 6,34 M | 224 M |
| 4 | Épique | 225 M | 88 511 | 10,6 M | 35,3 M | 128 M | 4,31 B |
| 4 | **Rayon** | 9,57 M | 608 | 13 413 | 129 299 | 1,29 M | 61,7 M |
| 5 | Peu commun | 9,72 M | 82 423 | 423 010 | 1,18 M | 4,84 M | 152 M |
| 5 | Rare | 177 M | 289 483 | 6,57 M | 20,6 M | 77,5 M | 2,69 B |
| 5 | Épique | 3,54 B | 2,00 M | 129 M | 426 M | 1,60 B | 56,6 B |
| 5 | Légendaire | 55,8 B | 21,0 M | 2,60 B | 8,69 B | 31,6 B | 1,06 T |
| 5 | **Rayon** | 2,38 B | 152 099 | 3,36 M | 32,3 M | 321 M | 15,3 B |
| 6 | Rare | 2,45 B | 20,6 M | 106 M | 296 M | 1,21 B | 38,0 B |
| 6 | Épique | 45,0 B | 74,1 M | 1,66 B | 5,18 B | 19,6 B | 679 B |
| 6 | Légendaire | 952 B | 479 M | 31,6 B | 105 B | 396 B | 14,2 T |
| 6 | Mythique | 20,0 T | 5,55 B | 673 B | 2,29 T | 8,70 T | 310 T |
| 6 | Secret | 343 T | 69,1 B | 15,5 T | 52,7 T | 193 T | 6 490 T |
| 6 | **Rayon** | 487 B | 38,0 M | 841 M | 8,00 B | 70,7 B | 2,31 T |

À lire avec prudence : le revenu moyen vaut 25 à 60 fois la médiane. **34 à 35 % du revenu moyen vient des seuls objets de 10 t et plus** (0,31 % des ouvertures), et la loi de Pareto du dernier palier (exposant 2) a une variance infinie : une moyenne mesurée sur 300 000 tirages bouge encore de ±10 %. Pour juger un équilibrage, médiane, P75 et P90 sont plus fiables que la moyenne ; la moyenne mesure les jackpots.

### 2.6 Combinaisons extrêmes

« 1 sur N » = une ouverture sur N. Colonnes : référence (×N partagé), ×N tirés à part pour la rareté et pour le poids (mêmes marges, sans corrélation), et le rapport des deux.

| Zone, colis | Événement | Référence | Sans corrélation | Rapport |
| --- | --- | --- | --- | --- |
| 3, Peu commun | Rare | 0,942 % (1 sur 106) | 0,942 % | ×1,00 |
| 3, Peu commun | Rare et ≥ 250 kg | 0,0735 % (1 sur 1 361) | 0,0590 % | ×1,25 |
| 3, Peu commun | Rare et ≥ 1 t | 0,0322 % (1 sur 3 106) | 0,0237 % | ×1,36 |
| 3, Peu commun | Rare et ≥ 10 t | 0,00446 % (1 sur 22 415) | 0,00293 % | ×1,52 |
| 3, Peu commun | Rare, ≥ 10 t et Glitch / Hacked / Rainbow | 1 sur 1,32 million | 1 sur 2,0 millions | ×1,52 |
| 3, rayon | Rare et ≥ 1 t | 0,0547 % (1 sur 1 828) | 0,0492 % | ×1,11 |
| 3, rayon | Rare et ≥ 10 t | 0,00707 % (1 sur 14 135) | 0,00608 % | ×1,16 |
| 6, Légendaire | Mythique ou Secret et ≥ 1 t | 0,0305 % (1 sur 3 281) | 0,0225 % | ×1,36 |
| 6, rayon | Secret | 0,0345 % (1 sur 2 899) | 0,0345 % | ×1,00 |
| 6, rayon | Secret et ≥ 1 t | 1 sur 108 353 | 1 sur 115 011 | ×1,06 |
| 6, rayon | Secret et ≥ 10 t | 1 sur 853 877 | 1 sur 930 570 | ×1,09 |
| 6, rayon | Secret, ≥ 10 t et Glitch / Hacked / Rainbow | 1 sur 50,2 millions | 1 sur 54,7 millions | ×1,09 |
| toutes | ≥ 10 t et Rainbow (toutes raretés) | 1 sur 160 497 | identique | ×1,00 |

Toutes les lignes (6 zones, chaque colis) : `A-ref-extremes.csv`.

### 2.7 La corrélation rareté-poids et ce que sa suppression change

- Origine : la MÊME luck sert au tirage de la rareté et à celui du poids. Une ouverture à ×8 ou ×10 (2 % des cas) cumule 8 à 10 fois plus de montées de rareté et 2,5 à 5 fois plus d'objets ≥ 1 t.
- Où elle existe : seulement dans les colis qui ont une rareté de la zone au-dessus d'eux. Dans le meilleur colis de chaque zone, la rareté ne dépend pas de la luck : corrélation nulle (rapport ×1,00).
- Ampleur, par colis (identique à 1 % près dans les 6 zones) : P(rareté au-dessus ET ≥ 250 kg) ×1,25 ; ET ≥ 1 t ×1,36 ; ET ≥ 10 t ×1,52 par rapport à des tirages indépendants. Sur un colis au hasard du rayon : ×1,04 à ×1,16, car l'essentiel des objets de la meilleure rareté vient du meilleur colis.
- Effet sur le revenu moyen : +5 à +10 % par colis (Z3 Peu commun ×1,084 ; Z6 Rare ×1,104), +2,6 à +6,2 % sur un rayon (Z1 ×1,034, Z2 ×1,048, Z3 ×1,055, Z4 et Z5 ×1,026, Z6 ×1,062).
- Effet sur la médiane, P75, P90 : nul (< 0,2 %). P99 : < 2 %.
- Conséquence d'une Luck déterministe : rareté et poids deviennent indépendants à luck donnée. On perd donc ces jackpots « tout à la fois » ; on ne les retrouve qu'en montant la Luck fixe (×1,94 pour retrouver « rareté au-dessus et ≥ 1 t » dans un colis), ce qui surpaie tout le reste.

## 3. Luck déterministe équivalente

Luck fixe (la même pour la rareté et le poids) qui redonne exactement la valeur de référence de chaque caractéristique. Résolue par dichotomie sur les vrais modules (`A-luck-equivalente*.csv`).

| Caractéristique | Luck fixe équivalente | Remarque |
| --- | --- | --- |
| Rareté : P(au-dessus du colis), revenu moyen « à 10 kg » | **×1,66** (×1,656 à ×1,661 selon la zone) | Presque la moyenne ×1,67 : la part multipliée est petite, la formule est quasi linéaire |
| Rareté du meilleur colis de la zone | aucune | Ne dépend pas de la luck |
| Poids ≥ 50 kg / ≥ 100 kg | ×1,48 / ×1,50 | |
| Poids ≥ 250 kg (Huge et plus) | ×1,52 | |
| Poids ≥ 1 t / ≥ 2,5 t | ×1,56 / ×1,58 | |
| Poids ≥ 10 t | ×1,62 | Seul palier multiplié par la luck entière |
| **Poids moyen** | **×1,58** | |
| Poids P90 / P99 | ×1,50 / ×1,60 | |
| Mutation d'effet | sans objet | Le ×N n'y entre pas : 14,2 % quelle que soit la valeur choisie |
| Revenu médian | ×1,47 à ×1,51 | |
| Revenu P90 / P99 | ×1,50 à ×1,53 / ×1,57 à ×1,63 | |
| Revenu moyen, meilleur colis de la zone | ×1,58 | = poids moyen |
| Revenu moyen, autres colis | ×1,69 à ×1,78 | Corrélation comprise |
| Revenu moyen, rayon | Z1 ×1,67 · Z2 ×1,69 · Z3 ×1,71 · Z4 ×1,65 · Z5 ×1,65 · Z6 ×1,72 | |
| Jackpot « rareté au-dessus ET ≥ 1 t », par colis | ×1,94 | Rayon : ×1,64 à ×1,77 |

Pourquoi le poids demande moins que ×1,67 : les paliers lourds sont multipliés par luck^e avec e < 1 (fonction concave). La moyenne d'une fonction concave sur un ×N dispersé est plus basse que sa valeur au ×N moyen.

### Compromis (rayon complet, rapport à la référence ; 1,000 = identique)

| Choix | Zone | Revenu moyen | Médiane | P90 | P99 | Meilleure rareté | Meilleure rareté et ≥ 1 t |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Luck fixe ×1 (pour mémoire) | 3 | 0,660 | 0,902 | 0,801 | 0,626 | 0,875 | 0,578 |
| Luck fixe ×1 | 6 | 0,650 | 0,880 | 0,885 | 0,717 | 0,932 | 0,644 |
| Luck fixe ×1,5 | 3 | 0,901 | 1,000 | 0,991 | 0,934 | 0,970 | 0,848 |
| Luck fixe ×1,5 | 6 | 0,893 | 0,998 | 0,993 | 0,955 | 0,983 | 0,901 |
| Luck fixe ×1,6 | 3 | 0,949 | 1,018 | 1,027 | 0,999 | 0,989 | 0,904 |
| Luck fixe ×1,6 | 6 | 0,942 | 1,020 | 1,014 | 1,009 | 0,994 | 0,952 |
| **Luck fixe ×1,67** | 3 | 0,983 | 1,032 | 1,053 | 1,045 | 1,002 | 0,943 |
| **Luck fixe ×1,67** | 6 | 0,976 | 1,034 | 1,028 | 1,048 | 1,001 | 0,987 |
| Luck fixe ×1,75 | 3 | 1,022 | 1,047 | 1,082 | 1,099 | 1,017 | 0,988 |
| Luck fixe ×1,75 | 6 | 1,016 | 1,049 | 1,045 | 1,094 | 1,009 | 1,028 |
| Luck fixe ×2 | 3 | 1,143 | 1,092 | 1,177 | 1,267 | 1,064 | 1,133 |
| **Deux valeurs : rareté ×1,66, poids ×1,584** | 1 à 6 | 0,941 à 0,975 | 1,013 à 1,019 | 1,013 à 1,029 | 0,988 à 1,008 | 1,000 | 0,908 à 0,977 |

Lecture :

- **Aucune valeur unique ne tient tout.** La rareté veut ×1,66, le poids ×1,58, le revenu moyen ×1,65 à ×1,72, la médiane ×1,5.
- **Luck fixe ×1,67 (« remplacer par la moyenne »)** : contrairement à la crainte du point 3 de la demande, c'est déjà un bon équivalent : rareté exacte (+0,2 %), revenu moyen −2 %, médiane +3 %, P90 +3 à +5 %, P99 +5 %. Le défaut : le joueur moyen gagne un peu (objets un peu plus lourds), les jackpots rareté + poids baissent de 1 à 6 %.
- **Deux valeurs (rareté ×1,66 ; poids ×1,584)** : rareté et poids exacts séparément, médiane et P90 à +2 %, P99 exact. Le revenu moyen baisse de 2,5 à 6 % et les jackpots « meilleure rareté et ≥ 10 t » de 7 à 16 % : c'est exactement la corrélation perdue (2.7), irrécupérable sans surpayer le reste.
- **Luck fixe ×1 à 4/4** retirerait un tiers du revenu moyen et 40 % des montées de rareté : à écarter comme référence.
- Ce qui ne peut pas être conservé dans tous les cas : la dispersion elle-même. En référence, 55 % des ouvertures sont à ×1 (0,57 % de Rare dans un colis Peu commun de zone 3) et 2 % à ×8 ou ×10 (4,4 à 5,4 %) ; en déterministe, toutes les ouvertures sont à 0,94 %. Même moyenne, plus de « bonne » ni de « mauvaise » ouverture avant le tirage.

Pour les variantes du point 4 de la demande (60 / 70 / 80 / 90 / 100 %), le « 100 % » peut donc s'écrire : **rareté ×1,66 et poids ×1,58** (fidélité par caractéristique) ou **×1,67 partout** (plus simple, +3 % pour le joueur médian). L'option « une progression par caractéristique » que Cantin évoque coûte zéro ici : les deux valeurs sont déjà différentes.

## 4. Boosts : règles actuelles et valeur réelle

### 4.1 Règles de combinaison en vigueur (`OpenLuck`, `Features.LuckModelV2 = true`, `LuckAdditive = true`)

| Source | Valeur | Où elle entre | Rareté du contenu | Poids | Mutations | Colis mis en rayon | Roue | Caisse exclusive |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| ×3 Luck, 30 min (79 R$) | ×3 | chance personnelle | oui | oui | non | non | oui | oui |
| ×2 Luck permanent (gamepass 199 R$) | ×2 | chance personnelle, **multipliée** avec la dose (×6) | oui | oui | non | non | oui | oui |
| Server Luck ×2 / ×4 / ×8, 30 min (19 / 49 / 99 R$) | ×2 / ×4 / ×8 | chance du serveur, **additionnée** à la personnelle | oui | oui | **oui** | **oui** (plafonné, voir 4.4) | oui | oui |
| Événement LUCK ×3, boost Luck d'admin abuse | ×3 (ou ×N) | part « événement » : multiplie, ne touche pas la table | oui | oui | non | non | non | non |
| Cadeau du groupe (anciens bénéficiaires) | ×2, 30 min | multiplie tout, hors chance achetée | oui | oui | non | non | non | oui |
| VIP (249 R$) | — | **aucun effet sur la luck** : +15 % de revenus et de vitesse | | | | | | |
| Tuile « Box Luck » de l'arbre | ×1 | devenue le crochetage (`SkillFactor` = 1 tant que `LockpickOnOpen`) | | | | | | |

- Chance achetée = Server + personnelle (somme des boosts actifs, ×1 sans aucun), personnelle = dose × gamepass. Exemples : ×3 seul = 3 ; ×3 + ×2 permanent = 6 ; ×3 + Server ×8 = 11 ; ×2 permanent + Server ×8 = 10 ; les trois = 14.
- Luck de l'ouverture = ×N (table modifiée par la chance achetée) × événement × chance achetée × cadeau. Aucun plafond.
- Compte restreint par `PolicyService` (`PaidRandomItems` ≠ « allowed ») : ni Server Luck ni gamepass ×2 ne pèsent sur ses tirages (`ServerLuckFor`, `PassFactorOf`) ; le rayon commun, lui, garde la Server Luck.
- Trois règles différentes cohabitent donc : produit (dose × gamepass), somme (personnel + serveur), produit (événement, cadeau), plus la table.

### 4.2 Valeur réelle de chaque achat vendu aujourd'hui (rayon de la zone 3, rapport au joueur sans boost)

« Actuel » = règle en vigueur ; « une fois » = même boost sans la modification de la table (ce que donnerait la suppression de la double prise en compte, à table inchangée). Server Luck : rayon déjà regarni sous le boost, mutations comprises.

| Achat | Luck moyenne (actuel / une fois) | Revenu moyen | Revenu médian | P99 | Meilleure rareté de la zone |
| --- | --- | --- | --- | --- | --- |
| ×2 Luck permanent | ×2,18 / ×2,00 | ×2,10 / ×1,90 | ×1,28 / ×1,26 | ×2,24 / ×2,06 | ×1,36 / ×1,31 |
| ×3 Luck 30 min | ×3,54 / ×3,00 | ×3,57 / ×2,89 | ×1,52 / ×1,45 | ×3,53 / ×3,06 | ×1,75 / ×1,60 |
| ×3 Luck + ×2 permanent | ×8,70 / ×6,00 | ×10,4 / ×6,33 | ×2,26 / ×1,95 | ×10,5 / ×5,88 | ×3,09 / ×2,45 |
| Server Luck ×2 | ×2,18 / ×2,00 | ×3,57 / ×3,24 | ×3,23 / ×3,19 | ×3,77 / ×3,53 | ×2,02 / ×1,95 |
| Server Luck ×4 | ×5,08 / ×4,00 | ×11,8 / ×8,63 | ×5,10 / ×4,80 | ×11,6 / ×8,57 | ×3,24 / ×2,82 |
| Server Luck ×8 | ×13,0 / ×8,00 | ×49,2 / ×25,8 | ×11,7 / ×9,16 | ×96,9 / ×31,2 | ×6,07 / ×4,43 |
| ×2 permanent + Server ×8 | ×18,1 / ×10,0 | ×72,7 / ×33,7 | ×15,4 / ×10,6 | ×153 / ×50,7 | ×7,62 / ×5,18 |
| ×3 Luck + Server ×8 | ×20,9 / ×11,0 | ×85,9 / ×37,8 | ×17,9 / ×11,4 | ×179 / ×62,3 | ×8,42 / ×5,55 |
| ×3 + ×2 permanent + Server ×8 | ×30,3 / ×14,0 | ×131 / ×50,6 | ×29,4 / ×14,0 | ×252 / ×98,7 | ×10,9 / ×6,59 |
| Le même + événement ×3 | ×91,0 / ×42,0 | ×381 / ×181 | ×206 / ×72,2 | ×512 / ×312 | ×20,3 / ×14,1 |
| Événement LUCK ×3 seul (gratuit) | ×3,00 | ×2,89 | ×1,45 | ×3,06 | ×1,60 |
| Cadeau du groupe ×2 seul | ×2,00 | ×1,90 | ×1,26 | ×2,06 | ×1,31 |

Les 6 zones : `A-boosts.csv` ; chaque colis, sans l'effet du rayon : `A-boosts-colis.csv`.

Ce que ces chiffres disent :

- **Un boost personnel améliore peu l'ouverture ordinaire** : ×3 Luck donne un revenu médian ×1,5 seulement ; l'essentiel de sa valeur est dans les rares objets lourds (moyenne ×3,6).
- **La Server Luck vaut bien plus que son étiquette** parce qu'elle cumule quatre effets : contenu, poids, rayon regarni, mutations. Server ×2 (19 R$) = revenu médian ×3,2 en zone 3 et ×6,0 en zone 6 ; le ×2 permanent (199 R$) = médiane ×1,3. À étiquette égale, le boost serveur de 19 R$ fait plus que le gamepass de 199 R$ tant qu'il tourne.
- **La double prise en compte pèse surtout sur les gros boosts** : presque rien sur ×2 (+9 % de luck), la moitié de la valeur de Server ×8 en revenu moyen (×49 contre ×26) et les deux tiers de son P99 (×97 contre ×31).

### 4.3 Ce que la suppression de la double prise en compte retire aux achats déjà faits (à présenter à Cantin avant toute décision)

| Achat | Luck moyenne perdue | Revenu moyen perdu (zone 3, rayon) | Médiane perdue |
| --- | --- | --- | --- |
| ×2 Luck permanent (199 R$, **achat définitif**) | −8 % | −9 % | −2 % |
| ×3 Luck (79 R$) | −15 % | −19 % | −4 % |
| ×3 Luck + ×2 permanent | −31 % | −39 % | −14 % |
| Server ×2 (19 R$) | −8 % | −9 % | −1 % |
| Server ×4 (49 R$) | −21 % | −27 % | −6 % |
| Server ×8 (99 R$) | −39 % | −48 % | −22 % |
| ×3 + ×2 permanent + Server ×8 | −54 % | −61 % | −52 % |

- Après suppression, chaque boost vaut exactement son étiquette en luck (×2 = ×2,00, ×3 = ×3,00, ×8 = ×8,00), ce que l'offre annonce. La baisse est donc un retour à la valeur affichée, pas une baisse sous la promesse.
- Le seul achat PERMANENT touché est le gamepass ×2 Luck (−8 % de luck moyenne, −2 % de médiane). Les autres sont des doses de 30 min : seules les doses en cours au moment de la mise à jour seraient concernées.
- Ces pertes s'ajoutent à l'effet du passage en Luck déterministe (section 3) : si le « 100 % » est fidèle à la référence, le joueur boosté garde le même rapport « une fois » de la colonne de droite du 4.2.
- Compenser est possible sans table aléatoire (relever le facteur, ou garder une addition plus généreuse), mais c'est une valeur de jeu : décision de Cantin.

### 4.4 Incohérences entre une offre vendue et son effet réel

Déjà connues depuis le document du 18/12 (sections 4.9, 4.10), rappelées parce qu'elles touchent des offres en vente :

1. **Server Luck ×4 et ×8, rayons** : le rayon sature dès ×1,49 (zone 3), ×1,63 (zones 4 à 6), ×3,85 (zone 2). En zones 3 à 6, les ×2, ×4 et ×8 donnent exactement le même rayon (zone 6 : Mythique 0,687 %, Secret 0,074 % dans les trois cas) ; le colis de la rareté la plus basse disparaît dès ×2. Seule la zone 1 progresse à chaque palier (Peu commun 6 / 12 / 24 %).
2. **Caisse exclusive (99 R$)** : plafond à ×2,5. ×3 Luck seul la sature (Légendaire 62,5 %, Mythique 25 %, Secret 10 %, Divin 2,5 %) ; tout boost au-delà ne change plus rien.

Nouvelles :

3. **Server Luck ×8 et mutations** : 100 % des objets ont un effet (plus aucun objet « sans effet »), multiplicateur moyen ×2,36. Server ×4 : 56,8 %. C'est le cas que le point 5 de la demande veut éviter (« les mutations exceptionnelles ne doivent pas devenir systématiques »), et il est en vente aujourd'hui.
4. **×3 Luck : texte de l'offre « Rarer boxes for 30 min »**. La dose personnelle ne change PAS la rareté des colis (seule la Server Luck agit sur le rayon) : elle change le contenu et le poids. Et dans le meilleur colis de chaque zone, elle ne change que le poids. Texte à revoir avec la refonte.
5. **×2 Luck permanent : « ×2 luck on every box, forever »**. Vrai en luck (×2,18 aujourd'hui), mais sans effet sur la rareté du meilleur colis de chaque zone, sur les mutations, sur les cadeaux et colis offerts (chances fixes), sur la pluie d'objets.
6. **Addition contre multiplication** : le gamepass ×2 vaut +3 de chance achetée pour qui a la dose ×3 (×3 → ×6), mais +2 seulement à côté d'un Server ×8 (×8 → ×10). Sa valeur dépend de ce que le joueur a déjà.

Aucune de ces incohérences n'est un P0 (aucun Robux perdu, aucun effet inverse de l'annonce) ; la 3 et la 4 sont les plus visibles pour un acheteur.

## 5. Statut

- Codé : sans objet (étude). Vérifié auto : calcul exact contrôlé contre `ChanceDetails.Box` (écart nul) et contre 300 000 tirages des fonctions du serveur.
- Non couvert ici, à la charge des autres parties : variantes de crochetage (point 4), formule des mutations (point 5), meilleurs colis et `ShelfStepUp` (point 6), nouvelle règle des rayons (point 7), affichage et conformité (points 9 et 10), profils complets et temps de progression (point 11).
- Limites : rayons d'événement (camion, fourgon, Fortune Tower) cartographiés mais non chiffrés colis par colis ; profils Server Luck calculés sur un rayon entièrement regarni sous le boost (les colis déjà posés gardent leur rareté).
