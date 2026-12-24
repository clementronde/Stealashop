# L-1035 : Luck permanente par paliers, ×2 à ×64 (24/12)

Statut : `Codé`, `Vérifié auto`. Interrupteur `LuckLadder` : éteint en PROD, allumé au DEV. Base fc1cd8b5.

## Ce que voit le joueur

- **Une seule carte Luck dans la boutique**, celle du palier suivant : ×2 (19 R$), ×4 (49), ×8 (99), ×16 (199), ×32 (399), ×64 (799), puis MAX. Le prix montré est toujours celui que Roblox renvoie.
- **Le plus haut palier acheté compte seul, sans plafond**, partout où la ×2 comptait : colis de rayon, crochetage, camion et fourgon, roue, caisse exclusive payante, « LUCKY! » de la carte ITEM SECURED. Il s'additionne avec la dose ×3 et la Server Luck (×64 + ×3 + ×8 = ×75).
- **ODDS sur chaque carte** : les chances sans puis avec le palier vendu (×2 acheté, carte ×4 : ×2 → ×4), les mêmes que le tirage.
- **Caisse payante** : dès ×4, l'Épique ne sort plus. Sa ligne reste, à 0 % (vrai), et la note le dit : « Luck ×4: always Legendary or better ». À ×64 : Secret 36 %, Divin 64 %.
- **Compte que Roblox restreint** : pas de vente, pas d'effet. **Pas de cadeau** Robux sur la Luck (l'échelle Cash n'est pas offrable non plus).
- **Éteint** : la ×2 Luck à 199 R$, comme avant ; un palier déjà payé garde son effet, et la ×2 n'est plus proposée à qui a mieux.
- **Texte de la carte d'aujourd'hui** : « ×4 Luck: shelf boxes, wheel & crate, forever · replaces lower passes, adds up with boosts » (éteint : le texte d'avant). Les cartes v38 gardent ceux de Clément.

## La carte

| Écran | Carte prise, dans l'ordre |
| --- | --- |
| v38 | `DealsSection.Grid` : `Template_<Clé>`, sinon `Template_DoubleLuck` ; aucune des deux : pareil dans `GamepassesSection.Grid`. Jamais les deux sections. |
| Aujourd'hui | `ReplicatedStorage.UI_Gamepasses_v26` : `Template_<Clé>`, sinon `Template_DoubleLuck` |

- L'image de la carte n'est jamais touchée ; aucune icône `UI_Icon_GP_x<N>Luck` n'est demandée.
- **Cash, Speed et Luck, sur les cartes à `GainArrow`** (note de Clément du 24/12) : « DOUBLE » au ×2 puis « ×4 »…, « Cash! », « Speed! », « Luck! » ; au MAX, `Gain` caché et `MaxGain` montré (« 64x »).
- **« 2x → 4x » sur la carte** : la Luck permanente du joueur, avant et après. Avec un boost en cours, le vrai total est dans ODDS (« Your Luck adds up: ×5 → ×7, forever »).

## L-970 : textes de l'écran ODDS au téléphone

- Troisième colonne : « WHEN ACTIVE ».
- Note du bas : deux lignes de 37 caractères au plus. Première : somme des ×N sans → avec, et durée ; seconde : crochetage et arrondi (« Lockpick 0/4 · rounded to 5 digits »). « 5 digits » dit la même chose que « 4 decimal places after the first non-zero digit ». Un écran qui a `Root.RoundNote` y garde la phrase longue.
- Server Luck (hors vente) : première ligne un peu plus longue, « Luck adds up: ×1 → ×2, starts right away ».

## À faire hors du code

- **DEV** : la ×2 Luck est encore à 199 R$ chez Roblox ; la passer à 19 R$ à la fusion.
- **PROD, le jour où `LuckLadder` s'allume** : créer les cinq passes au nom du groupe, poser leurs Ids dans `Config/Monetization` (0 aujourd'hui), passer la ×2 à 19 R$.

| Clé | Nom | Prix | Id DEV | Id PROD |
| --- | --- | --- | --- | --- |
| `DoubleLuck` | ×2 Luck | 19 (199 aujourd'hui) | 2130140397 | 2130518376 |
| `LuckTier4` | ×4 Luck | 49 | 2129664133 | à créer |
| `LuckTier8` | ×8 Luck | 99 | 2132982867 | à créer |
| `LuckTier16` | ×16 Luck | 199 | 2133316304 | à créer |
| `LuckTier32` | ×32 Luck | 399 | 2133000655 | à créer |
| `LuckTier64` | ×64 Luck | 799 | 2133250349 | à créer |

## Bancs

- **`luckpaliers`** (neuf, inscrit au lanceur) : attendus calculés à part par `attentes.py` (tables recopiées à la main, règle réécrite ; recoupés avec l'étude `luck64-2412`).
  - *chances* : vrai tirage du serveur (colis, rayon d'événement, `grantCrate`, roue) = vue = calcul, de 0 à 6 paliers, avec dose, compte restreint, zones 1, 3, 6 et 7. Passes `dev`, `prod` (tels quels : Ids 0, rien en vente), `coupe`, `sansgarde`.
  - *boutique* : vraie boutique et vraie vue ODDS, écrans v38 (cartes de Clément, une seule carte ×2, aucune carte Luck dans `DealsSection`) et d'aujourd'hui, PROD, Ids à 0, essai gratuit, compte restreint, MAX.
  - *serveur* : vrai `MonetizationService` : achats un par un confirmés par Roblox (`GetPassOwnershipAsync`), faux signal refusé, retour, essai gratuit du ×64 puis sa fin (Luck et caisse payante reviennent à ×2), achat pendant une panne de Roblox, 2 000 objets de caisse payante, PROD à l'Id 0.
- **`luckpaliersmut`** : 37 mutants, un par règle, dont deux Ids DEV inversés et un Id posé en PROD.
- **Attentes changées exprès** (L-970, copies `.avant-l970note`) : `oddsfix` (notes et « WHEN ACTIVE » ; trois mutants de plus, un retiré : la règle qu'il cassait n'existe plus) et `l885` (mention d'arrondi courte, écran sans `RoundNote`).

- **Lancements** : 21 bancs essentiels (dont `luckpaliers`, `luckp3`, `oddsfix`, `caisse5`, `odds2`, `oddsconform`, `robuxcrate`, `boutiquev38`, `catalogue950`, `cadeau`, `offres984`, `publicationpaires`) puis 46 voisins et mutants : dossiers dans le rendu. Typecheck 28 / 1, comme la base.
- **Deux rouges d'avant ce lot** : a294 et a412 attendent 6 objets dans la caisse, elle en a 5 au DEV depuis c7319b20. Mêmes échecs sur le code de la base.

## Vu, pas touché

- **« ×192 pour ×67 » de l'étude** (échelle de l'ouverture, `RevealController.scaleOf`) : cette valeur n'est lue nulle part. Le compteur montre la vraie Luck du serveur, à tout palier (prouvé par le banc).
- **Rangée d'événements en haut de l'écran** (`EventTop`) : son « LUCK ×N » ne compte que ce qui a une fin, jamais les passes, comme pour Cash et Speed (règle de l'écran, L-1030).

## Risque et essai

- P0 si faux (Robux) : chance montrée ≠ chance tirée, palier revendu, effet perdu. Couvert par les bancs et leurs mutants.
- **Fiche pour Cantin** (achat, obligatoire avant la PROD)
  - Préparer : Play dans Studio, place DEV, compte admin (un achat y est un achat de test, aucun Robux pris). Admin → Give gamepass → `×2 Luck`.
  - Faire : boutique → TOP DEALS → carte ×4 Luck : ouvrir ODDS, puis **acheter le ×4** ; relire la carte, ODDS et l'ODDS de la caisse exclusive.
  - Observer : la fenêtre de Roblox dit **×4 Luck, 49 Robux**, comme la carte ; après l'achat, la carte passe à ×8 (99) ; ODDS dit « ×2 → ×4 » avant, « ×4 → ×8 » après ; la caisse dit « always Legendary or better ».
  - Problème si : un autre prix ou un autre nom sur la fenêtre, deux cartes Luck, un palier déjà acheté encore en vente. Si la carte ne bouge pas et que la Sortie dit « sans possession confirmée par Roblox : rien donné » : Studio n'a pas confirmé l'achat de test (la doc de Roblox ne dit pas s'il le fait) ; me l'envoyer, puis finir avec Give gamepass → `×4 Luck`.
  - Déjà vérifié auto : tirages, chances, Ids, refus, achat confirmé, essai gratuit et sa fin, panne de Roblox. Durée : 5 min.
