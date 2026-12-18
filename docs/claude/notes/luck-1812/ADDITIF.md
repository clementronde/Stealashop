# Luck additive : étude et proposition (demande de Cantin du 18/12 au soir)

Étude seulement : rien n'est changé dans `src/`, aucune valeur de jeu, aucun interrupteur, aucun texte. Base `main` à `51ed8d68`.
Chiffres : vrais modules du jeu (espérances et quantiles exacts, mêmes briques que les études A, S et ARB du dossier), script `tools/ironix/equilibrage/sim-v1/etudes/luck-1812/ADD-additif/` (`bash run-ADD.sh`). CSV : `ADD-profils.csv`, `ADD-rarete.csv`, `ADD-mutations.csv`, `ADD-achats.csv`, `ADD-reussite.csv`, `ADD-x3.csv`, `ADD-rayons.csv` (six zones).

Vocabulaire : **ancien** = le joueur gratuit d'avant le crochetage (la référence) ; **PROD** = le jeu publié ; **P3 multiplicatif** = ce qui est fusionné et allumé dans le DEV ; **×0,68** = 68 % du revenu de l'ancien joueur gratuit.

## 1. Résumé pour Cantin (une page)

### 1.1 Ce que fait vraiment la PROD aujourd'hui : un mélange

Tout ne s'additionne pas. Dans le code publié (`Shared/OpenLuck.Combine`, `StoreHeistService.drawLuckV2`) :

| Source | Aujourd'hui en PROD |
| --- | --- |
| Server Luck + chance personnelle | **s'additionnent** (×8 + ×3 = ×11), depuis le 27/11 (`LuckAdditive`) |
| Dose ×3 Luck et gamepass ×2 | **se multiplient** entre eux (×6), puis ce ×6 s'additionne au serveur |
| ×N tiré au hasard (×1 à ×10) | **multiplie** tout, et ses ×8 et ×10 sortent plus souvent avec les achats (boost compté deux fois) |
| Luck Rush ×3, boosts admin (Cloverfall ×2…) | **multiplient** tout, et se multiplient entre eux (×6) |
| Méga tirage d'un admin | **multiplie** tout |
| Crochetage | + 1,5 par réussite, puis recalage : à 4/4 il ne reste rien, en dessous on perd |
| Mutations | seule la Server Luck compte (chances × 2, × 4, × 8) ; les achats personnels n'y font rien |
| Cadeau du groupe | donne l'objet seul. Mais un vieux ×2 de 30 min **repart encore** chez les joueurs qui l'avaient réclamé avant le changement (à retirer) |

Exemple PROD : gamepass ×2 + ×3 + Server ×8 + Luck Rush = (6 + 8) × 3 = ×42, fois le ×N tiré. P3 multiplicatif (DEV) : ×144. Ta règle : ×16, ×20 à 4/4.
Aucune potion, compétence, récompense ni code ne donne de Luck aujourd'hui (la tuile Box Luck vaut ×1 depuis qu'elle est le crochetage). Inventaire complet : section 2.

### 1.2 La règle proposée

**Luck des bonus S = somme des ×N actifs** (gamepass ×2, dose ×3, Server ×2 / ×4 / ×8, Luck Rush ×3, annonce admin ×N), **ou ×1 sans aucun bonus**. La base ×1 ne s'ajoute pas aux bonus : ×2 + ×3 = ×5, + Server ×8 = ×13, + Luck Rush = ×16. Chaque réussite ajoute 1 au compteur : ×20 à 4/4. Aucun plafond, aucun ×N tiré, aucune multiplication. Maximum sans admin : **×20** (×17 sans événement).

Conséquence à connaître : le **premier** bonus remplace la base. Un gamepass ×2 seul fait passer de ×1 à ×2 (+1), mais ajouté à un ×3 il apporte +2. Et une annonce admin « ×2 » sur un joueur sans rien donne ×2 (tu avais dit ×3 une fois : avec la somme des ×N, c'est ×2).

**Le point à trancher : ce que vaut une réussite par rapport à un achat.** J'ai simulé les deux lectures.

| | A. Stricte : un seul nombre L = S + réussites | **B. Recommandée : le crochetage règle la base** |
| --- | --- | --- |
| Règle des chances | jusqu'à ×5 : barème du crochetage de P3 (rareté 60 / 70 / 80 / 90 / 100 % de la référence) ; au-dessus : (L − 4) fois la référence | (S − 1) fois la référence **+** le barème du crochetage (rareté 60 → 100 %, poids 80 → 100 %, mutations 36 → 100 %) |
| Joueur gratuit, 0/4 → 4/4 | identique à P3 validée | identique à P3 validée |
| Un achat ×N seul à 4/4 | exactement N fois la référence | pareil (A = B à 4/4, toujours) |
| ×3 Luck seul à 0/4 (zone 3, revenu moyen) | **×0,81** : moins bien qu'un joueur gratuit à 4/4 | ×3,33 |
| ×2 permanent, réussite moyenne (hyp. niveau 1) | **×0,98** (PROD : ×1,51) | ×1,96 |
| ×3 Luck, réussite moyenne (hyp. niveau 1) | **×1,46** (PROD : ×2,74) | ×3,66 |
| Poids d'une réussite sous Server ×8 | énorme (×23 → ×64 entre 0/4 et 4/4) | faible (×62 → ×64) |

Dans A, « ×3 Luck » vaut deux réussites de crochetage : un acheteur qui rate son crochetage a moins qu'un joueur gratuit qui le réussit, et le gamepass permanent déjà vendu perd la moitié de sa valeur pour un joueur moyen. C'est la conséquence mécanique de « un point acheté = un point de crochetage » avec « gratuit 4/4 = la référence ». **Je recommande B** : mêmes exemples (×5, ×13, ×16, ×20 au compteur), mêmes chances que A à 4/4, mais un achat garde sa valeur quel que soit le crochetage. Son défaut : pour un gros acheteur, une réussite compte peu (elle vaut ce qu'elle vaut pour un joueur gratuit), et le compteur « +1 » est alors plus généreux que le gain réel. Si tu veux que le crochetage pèse lourd même pour les acheteurs, c'est A, avec ton accord sur la baisse des achats en dessous de 4/4.

### 1.3 Ce que ça donne (zone 3, revenu moyen / médian contre l'ancien joueur gratuit, à 4/4 ; A = B)

| Boosts | Luck | PROD | P3 multiplicatif (DEV) | **Additif** |
| --- | --- | --- | --- | --- |
| Gratuit 0/4 | ×1 | ×0,37 / ×0,73 | ×0,68 / ×0,75 | ×0,68 / ×0,75 |
| Gratuit 4/4 | ×5 | ×1 / ×1 | ×0,95 / ×1,02 | ×0,95 / ×1,02 |
| ×2 permanent | ×6 | ×2,10 / ×1,28 | ×1,98 / ×1,58 | ×2,25 / ×1,70 |
| ×3 Luck | ×7 | ×3,57 / ×1,52 | ×3,15 / ×1,96 | ×4,09 / ×2,34 |
| Server ×2 | ×6 | ×3,57 / ×3,23 | ×2,33 / ×1,91 | ×3,56 / ×2,70 |
| Server ×4 | ×8 | ×11,8 / ×5,10 | ×6,02 / ×3,21 | ×15,0 / ×6,75 |
| Server ×8 | ×12 | ×49,2 / ×11,7 | ×16,2 / ×5,87 | ×64,3 / ×25,9 |
| ×2 + ×3 + Server ×8 | ×17 | ×131 / ×29,4 | ×165 / ×92,5 | ×107 / ×47,0 |
| + Luck Rush ×3 | ×20 | ×381 / ×206 | ×551 / ×997 | ×133 / ×63,3 |

- **Joueur gratuit** : rien ne bouge par rapport à P3 validée (4/4 = l'ancien à 2,5 à 6 % près ; progression inchangée : zone 6 en 21 h 02 avec une réussite moyenne, 19 h 43 avant).
- **Chaque achat seul à 4/4** : ×2 permanent et ×3 Luck valent plus qu'en PROD dans les six zones ; la Server Luck vaut autant ou plus dans les zones 2 à 6 (×2 en zone 3 : égal), et un peu moins en zone 1 sur le revenu moyen (×2 : ×2,60 contre ×2,73 ; ×8 : ×34 contre ×41), médiane meilleure.
- **Server Luck** : elle redevient l'événement du serveur. Mutations à 4/4 : **28,4 % / 56,8 % / 100 %** à ×2 / ×4 / ×8, exactement comme la PROD (P3 multiplicatif : 17 / 21 / 25 %). Au-delà de 100 %, la Luck en plus améliore la qualité : Rainbow 1,41 % en PROD, 3,03 % sous Server ×8, 3,58 % avec le cumul, 3,83 % avec Luck Rush. En contrepartie il y a moins de Shiny (32 % au lieu de 42 %).
- **Rayons** : nouveau réglage (chaque cran de rareté × Server Luck^1,1, deux crans comptés). Server ×2 fait au moins aussi bien que la PROD dans les six zones (zone 3 : ×1,61 au lieu de ×1,47), ×4 et ×8 progressent vraiment (zone 3 : ×2,65 puis ×4,38 ; PROD bloquée à ×1,47), le colis le plus bas ne disparaît jamais.
- **Les gros cumuls baissent**, c'est l'addition : le tout-achat est à ×107 (PROD ×131, DEV ×165) en zone 3, à ×161 en zone 6 (PROD ×164, DEV ×422) ; avec Luck Rush ×133 contre ×381 en PROD. Un Secret d'une tonne en zone 6 avec tout : 1 sur 1 650 (PROD 1 sur 1 540, DEV 1 sur 318).
- **Un achat ajouté à d'autres vaut moins qu'aujourd'hui** : le gamepass ×2 ajouté à ×3 + Server ×8 donne +18 à +27 % de revenu moyen (PROD : +39 à +54 %) ; le ×3 ajouté aux deux autres +29 à +45 % (PROD : +58 à +83 %). Toujours un vrai gain, jamais nul.
- **Un joueur ×3 a toujours de meilleures chances** qu'un joueur sans, à situation identique : 420 cas vérifiés (6 zones, tous les colis, 0/4 à 4/4, 4 situations), rareté, poids et mutations en hausse partout. En PROD, 120 cas sur 420 sans aucun gain de rareté (le meilleur colis de chaque zone) et aucun gain de mutation.
- Probabilités valides et jamais en baisse quand un bonus ou une réussite s'ajoute : 0 défaut sur 10 791 contrôles (B) et 3 717 (A), Luck de ×1 à ×60.

### 1.4 Accords à te demander

| # | Sujet | À trancher |
| --- | --- | --- |
| 1 | A ou B | B recommandée (les achats gardent leur valeur) ; A si le crochetage doit peser autant qu'un achat |
| 2 | Cumuls et événements | baisse des gros cumuls et de Luck Rush sur un joueur déjà boosté (×3 → environ +25 % sur le tout-achat) : conséquence directe de l'addition |
| 3 | Server Luck | plus généreuse que la PROD à 4/4 dans les zones 2 à 6 (×8 : ×64 contre ×49 en zone 3), médiane très haute en zones 4 à 6 (×200 à ×235 contre ×30), un peu sous la PROD en zone 1 : voulu ? |
| 4 | Mutations pour les achats personnels | un ×3 Luck à 4/4 donne 42,6 % d'objets mutés (14,2 % en PROD) : la même Luck pour tous, donc les mêmes mutations |
| 5 | Méga tirage admin | je propose qu'il reste « multiplie le total » (outil d'admin pour les vidéos) ; les boosts admin Cloverfall et autres s'additionnent |
| 6 | Vieux ×2 du cadeau du groupe | à retirer du code (il repart encore chez les anciens réclamants) |
| 7 | Textes | section 6 : la carte « 1x → 3x » et « ×3 luck on every shelf box » deviennent faux dès qu'un autre bonus est actif |

## 2. Toutes les sources de Luck du code (inventaire, fichier:ligne)

Formule publiée d'un colis de rayon : `luck = ×N tiré × Événement × somme(Serveur, Tuile, Personnel) × Cadeau`, puis `× Méga`, puis crochetage `+1,5` par réussite et recalage `base × finale ÷ (base + 6)`.
Preuves : `src/shared/OpenLuck.luau:117-146` (somme des seuls bonus > 1, puis produits), `:198` (dose × gamepass), `src/server/Services/StoreHeistService.luau:3114-3145` (drawLuckV2), `:3855-3864`, `:3897-3901` (Méga), `:3984-3988` (recalage), `src/shared/Config/Features.luau:1015` (`LuckAdditive = true`).

| Source | Valeur | Où | Combinaison publiée | Touche | Dans la règle proposée |
| --- | --- | --- | --- | --- | --- |
| ×N tiré | ×1 à ×10 | `Config/ShelfOpen.luau:67-75` ; `OpenLuck.LuckTable:226` | multiplie ; ×8 et ×10 dopés par les achats | rareté, poids | supprimé (déjà dans P3) |
| Dose ×3 Luck (79 R$, 30 min) | ×3 | `Config/ShelfOpen.luau:178-179`, `MonetizationService:559-561` | × gamepass, puis additif ; un rachat ajoute 30 min | rareté, poids, roue, caisse | +3 |
| Gamepass ×2 Luck (199 R$) | ×2 | `Config/Monetization.luau:386`, `OpenLuck.PassFactorOf:174-186` | × dose (×6) | idem | +2 |
| Server Luck ×2 / ×4 / ×8 (19 / 49 / 99 R$) | 30 min | `Config/Monetization.luau:518-520`, `MonetizationService:2701-2729` | additif avec le personnel ; deux Server Luck ne se cumulent jamais (la plus forte s'applique, l'autre attend) | rareté, poids, mutations, rayons, roue, caisse | +2 / +4 / +8 |
| Luck Rush | ×3, 15 min | `Config/LiveEvents.luau:110`, `EventService:101-110` | multiplie | rareté, poids | +3 |
| Boosts admin (Cloverfall ×2, Meteor ×1,5, Weekend ×2, saisie 0,1 à 100) | | `Config/AdminAbuse.luau:74,123,133,155`, `AdminAbuseService:217-229`, `EventService:107,170` | multiplie, et × Luck Rush | rareté, poids | +N (ou × le total si l'annonce le dit) |
| Méga tirage admin | jusqu'à ×1 000, une ouverture | `Config/AdminTarget.luau:24-28`, `StoreHeistService:3897-3901` | multiplie tout, P3 comprise | rareté, poids | reste un multiplicateur du total (accord 5) |
| Crochetage | +1,5 par réussite | `Config/Lockpick.luau:57-62`, `LuckRecal:72-87` | additif puis recalé | rareté, poids | barème P3, +1 au compteur |
| Tuile Box Luck | ×1,1 à ×1,5 | `Config/SkillTree.luau:368-380`, `OpenLuck.SkillFactor:269-285` | ×1 tant que le crochetage est en vigueur | aucun | aucune |
| Cadeau du groupe | ×2, 30 min | `Config/Rewards.luau:359`, `GroupGiftService:231-233, 313-315, 375-388` | n'est plus donné (objet seul), mais le reste d'un ancien ×2 repart à la connexion et **multiplie tout** | rareté, poids | à retirer |
| Mutations sous Server Luck | × serveur | `Config/Mutations.luau:120-135`, `StoreHeistService:1433-1437` | serveur seul | effets | fréquence gardée, section 4 |
| Rayons sous Server Luck | × serveur | `StoreHeistService:1386-1388`, `OpenLuck.StockOdds:294` | pris sur la rareté la plus basse, jusqu'à la vider | colis en rayon | section 5 |
| Caisse exclusive | Luck du joueur sans ×N ni événement | `ChanceDetails.luau:669-687`, `MonetizationService:1413-1417` | additif, saturation à ×2,5 | rareté de la caisse | somme des bonus, sans crochetage |
| Roue | serveur + personnel | `WheelService:211-223` | additif (dose × gamepass dedans) | secteur | somme |
| Fourgon | Luck minimale ×2 | `Config/ArmoredVan.luau:224-227`, `StoreHeistService:3461-3472` | plancher | fourgon | inchangé (hors rayons) |
| Tuto | ×1,5 puis ×10 imposés | `Config/Tutorial.luau:287-292` | remplace | 2 premiers colis | inchangé |
| Potions | aucune potion de Luck (`Config/Potions.luau:69` ; PotionLuck = délai d'apparition) | | | | rien |
| Codes, renaissance, quêtes, récompenses du jour | aucune Luck | | | | rien |
| Gains des coups, ZoneLuckScale, « LUCKY! » | visuel seul | `StoreHeistService:4003-4033` | | aucun | inchangé (DA gardée) |

Écarts trouvés au passage : le commentaire de `Features.luau:1012` promet « ×3 et ×2 donnent ×5 » alors que le code fait ×6 ; la pluie d'objets applique la Server Luck sans le contrôle des comptes restreints ; « ×2 luck on every box » alors que les colis offerts et celui de la roue sont à ×1.

## 3. La règle en détail

- `S` = somme des ×N actifs (dose, gamepass, Server Luck qui pèse sur le joueur, Luck Rush, boosts admin), 1 si aucun. `k` = réussites (0 à 4 ; sans la compétence : 0).
- Compteur affiché : `S + k` (DA inchangée).
- **B (recommandée)** : Luck utile de chaque caractéristique `x = (S − 1) + c(k)`, avec `c` = barème P3 déjà dans `Config/LuckP3` : rareté 0,6 / 0,7 / 0,8 / 0,9 / 1 ; poids 0,8 / 0,85 / 0,9 / 0,95 / 1 ; mutations 0,36 / 0,49 / 0,64 / 0,81 / 1.
- **A (stricte)** : `L = S + k` ; `L ≤ 5` : `x = c(L − 1)` ; `L ≥ 5` : `x = L − 4`.
- Ensuite, comme P3 : rareté à la Luck `1,66 × x` avec les déclassements `× x^-0,5` (D1 gardé) ; poids à la Luck `1,584 × x`.
- **Mutations** : joueur sans bonus : formule P3 (chance naturelle × c^exposant, 10,8 % → 14,2 % de mutés). Avec bonus (ou A au-dessus de ×5) : total des mutés = 14,2 % × x, plafonné à 100 % ; partage entre effets ∝ chance naturelle × x^(0,5 × rang), rang de 0 (Shiny) à 1 (Rainbow). Le total suit donc exactement la PROD sous Server Luck à 4/4 et la qualité monte sans fin avec x.
- **Rayons** : rareté k crans au-dessus de la plus basse × Server Luck^(1,1 × min(k, 2)) (aujourd'hui dans P3 : 0,4 et 3 crans).
- x = 1 = joueur gratuit à 4/4 = l'ancien équilibrage ; S = 1, k = 0 = joueur gratuit à 0/4 = la base de P3.

## 4. Comparaison PROD / P3 multiplicatif / additif

Partout : A et B sont identiques à 4/4 et pour un joueur sans bonus ; ils ne diffèrent que pour un joueur boosté en dessous de 4/4.

### 4.1 Luck de chaque profil (compteur) et Luck utile de la rareté dans A

| Boosts | 0/4 | 2/4 | 4/4 | x utile 0/4 · 2/4 · 4/4 (rarete) |
| --- | --- | --- | --- | --- |
| Aucun | ×1 | ×3 | ×5 | 0,60 · 0,80 · 1,00 |
| ×2 permanent | ×2 | ×4 | ×6 | 0,70 · 0,90 · 2,00 |
| ×3 Luck | ×3 | ×5 | ×7 | 0,80 · 1,00 · 3,00 |
| ×2 permanent + ×3 | ×5 | ×7 | ×9 | 1,00 · 3,00 · 5,00 |
| Server ×2 | ×2 | ×4 | ×6 | 0,70 · 0,90 · 2,00 |
| Server ×4 | ×4 | ×6 | ×8 | 0,90 · 2,00 · 4,00 |
| Server ×8 | ×8 | ×10 | ×12 | 4,00 · 6,00 · 8,00 |
| ×2 + Server ×8 | ×10 | ×12 | ×14 | 6,00 · 8,00 · 10,00 |
| ×3 + Server ×8 | ×11 | ×13 | ×15 | 7,00 · 9,00 · 11,00 |
| ×2 + ×3 + Server ×8 | ×13 | ×15 | ×17 | 9,00 · 11,00 · 13,00 |
| Tout + Luck Rush ×3 | ×16 | ×18 | ×20 | 12,00 · 14,00 · 16,00 |
| Luck Rush ×3 seul | ×3 | ×5 | ×7 | 0,80 · 1,00 · 3,00 |
| ×2 + ×3 + Server ×2 | ×7 | ×9 | ×11 | 3,00 · 5,00 · 7,00 |
| ×2 + ×3 + Server ×4 | ×9 | ×11 | ×13 | 5,00 · 7,00 · 9,00 |

Dans B, la Luck utile de la rareté vaut (S − 1) + 0,6 / 0,8 / 1 à 0/4, 2/4, 4/4 (×3 Luck : 2,6 / 2,8 / 3).

### 4.2 Revenu moyen / médian du rayon contre l'ancien joueur gratuit, six zones

| Boosts | Réussites | Zone | PROD | P3 multiplicatif | Additif strict (A) | Additif recommandé (B) |
| --- | --- | --- | --- | --- | --- | --- |
| Aucun | 0/4 | 1 | ×0,39 / ×0,83 | ×0,75 / ×0,95 | ×0,75 / ×0,95 | ×0,75 / ×0,95 |
| Aucun | 0/4 | 2 | ×0,38 / ×0,77 | ×0,69 / ×0,90 | ×0,69 / ×0,90 | ×0,69 / ×0,90 |
| Aucun | 0/4 | 3 | ×0,37 / ×0,73 | ×0,68 / ×0,75 | ×0,68 / ×0,75 | ×0,68 / ×0,75 |
| Aucun | 0/4 | 4 | ×0,40 / ×0,68 | ×0,71 / ×0,74 | ×0,71 / ×0,74 | ×0,71 / ×0,74 |
| Aucun | 0/4 | 5 | ×0,40 / ×0,68 | ×0,71 / ×0,74 | ×0,71 / ×0,74 | ×0,71 / ×0,74 |
| Aucun | 0/4 | 6 | ×0,37 / ×0,68 | ×0,66 / ×0,74 | ×0,66 / ×0,74 | ×0,66 / ×0,74 |
| Aucun | 2/4 | 1 | ×0,71 / ×0,93 | ×0,86 / ×0,98 | ×0,86 / ×0,98 | ×0,86 / ×0,98 |
| Aucun | 2/4 | 2 | ×0,70 / ×0,90 | ×0,82 / ×0,96 | ×0,82 / ×0,96 | ×0,82 / ×0,96 |
| Aucun | 2/4 | 3 | ×0,70 / ×0,88 | ×0,81 / ×0,89 | ×0,81 / ×0,89 | ×0,81 / ×0,89 |
| Aucun | 2/4 | 4 | ×0,72 / ×0,86 | ×0,84 / ×0,88 | ×0,84 / ×0,88 | ×0,84 / ×0,88 |
| Aucun | 2/4 | 5 | ×0,72 / ×0,86 | ×0,84 / ×0,88 | ×0,84 / ×0,88 | ×0,84 / ×0,88 |
| Aucun | 2/4 | 6 | ×0,69 / ×0,86 | ×0,80 / ×0,88 | ×0,80 / ×0,88 | ×0,80 / ×0,88 |
| Aucun | 4/4 | 1 | ×1,00 / ×1,00 | ×0,97 / ×1,01 | ×0,97 / ×1,01 | ×0,97 / ×1,01 |
| Aucun | 4/4 | 2 | ×1,00 / ×1,00 | ×0,95 / ×1,02 | ×0,95 / ×1,02 | ×0,95 / ×1,02 |
| Aucun | 4/4 | 3 | ×1,00 / ×1,00 | ×0,95 / ×1,02 | ×0,95 / ×1,02 | ×0,95 / ×1,02 |
| Aucun | 4/4 | 4 | ×1,00 / ×1,00 | ×0,97 / ×1,02 | ×0,97 / ×1,02 | ×0,97 / ×1,02 |
| Aucun | 4/4 | 5 | ×1,00 / ×1,00 | ×0,97 / ×1,02 | ×0,97 / ×1,02 | ×0,97 / ×1,02 |
| Aucun | 4/4 | 6 | ×1,00 / ×1,00 | ×0,94 / ×1,02 | ×0,94 / ×1,02 | ×0,94 / ×1,02 |
| ×2 permanent | 0/4 | 1 | ×0,98 / ×0,95 | ×1,34 / ×1,09 | ×0,80 / ×0,96 | ×1,64 / ×1,19 |
| ×2 permanent | 0/4 | 2 | ×1,01 / ×0,93 | ×1,35 / ×1,16 | ×0,76 / ×0,93 | ×1,73 / ×1,31 |
| ×2 permanent | 0/4 | 3 | ×1,02 / ×0,93 | ×1,35 / ×1,24 | ×0,75 / ×0,82 | ×1,74 / ×1,47 |
| ×2 permanent | 0/4 | 4 | ×0,96 / ×0,92 | ×1,37 / ×1,22 | ×0,78 / ×0,81 | ×1,73 / ×1,44 |
| ×2 permanent | 0/4 | 5 | ×0,96 / ×0,92 | ×1,37 / ×1,22 | ×0,78 / ×0,81 | ×1,73 / ×1,44 |
| ×2 permanent | 0/4 | 6 | ×1,04 / ×0,92 | ×1,35 / ×1,22 | ×0,73 / ×0,81 | ×1,77 / ×1,44 |
| ×2 permanent | 2/4 | 1 | ×1,47 / ×1,06 | ×1,56 / ×1,15 | ×0,91 / ×1,00 | ×1,83 / ×1,25 |
| ×2 permanent | 2/4 | 2 | ×1,52 / ×1,10 | ×1,64 / ×1,26 | ×0,89 / ×0,99 | ×1,95 / ×1,40 |
| ×2 permanent | 2/4 | 3 | ×1,55 / ×1,12 | ×1,65 / ×1,43 | ×0,88 / ×0,95 | ×1,97 / ×1,58 |
| ×2 permanent | 2/4 | 4 | ×1,43 / ×1,13 | ×1,65 / ×1,40 | ×0,91 / ×0,95 | ×1,94 / ×1,55 |
| ×2 permanent | 2/4 | 5 | ×1,43 / ×1,13 | ×1,65 / ×1,40 | ×0,91 / ×0,95 | ×1,95 / ×1,56 |
| ×2 permanent | 2/4 | 6 | ×1,59 / ×1,13 | ×1,68 / ×1,40 | ×0,87 / ×0,95 | ×2,02 / ×1,57 |
| ×2 permanent | 4/4 | 1 | ×1,95 / ×1,16 | ×1,80 / ×1,20 | ×2,05 / ×1,33 | ×2,05 / ×1,33 |
| ×2 permanent | 4/4 | 2 | ×2,05 / ×1,24 | ×1,95 / ×1,36 | ×2,22 / ×1,51 | ×2,22 / ×1,51 |
| ×2 permanent | 4/4 | 3 | ×2,10 / ×1,28 | ×1,98 / ×1,58 | ×2,25 / ×1,70 | ×2,25 / ×1,70 |
| ×2 permanent | 4/4 | 4 | ×1,88 / ×1,28 | ×1,93 / ×1,56 | ×2,20 / ×1,69 | ×2,20 / ×1,69 |
| ×2 permanent | 4/4 | 5 | ×1,88 / ×1,29 | ×1,93 / ×1,57 | ×2,20 / ×1,70 | ×2,20 / ×1,70 |
| ×2 permanent | 4/4 | 6 | ×2,15 / ×1,29 | ×2,04 / ×1,57 | ×2,32 / ×1,71 | ×2,32 / ×1,71 |
| ×3 Luck | 0/4 | 1 | ×1,84 / ×1,07 | ×1,93 / ×1,22 | ×0,86 / ×0,98 | ×2,90 / ×1,53 |
| ×3 Luck | 0/4 | 2 | ×1,99 / ×1,11 | ×2,06 / ×1,38 | ×0,82 / ×0,96 | ×3,26 / ×1,80 |
| ×3 Luck | 0/4 | 3 | ×2,06 / ×1,15 | ×2,08 / ×1,58 | ×0,81 / ×0,89 | ×3,33 / ×2,06 |
| ×3 Luck | 0/4 | 4 | ×1,75 / ×1,15 | ×2,05 / ×1,56 | ×0,84 / ×0,88 | ×3,16 / ×2,11 |
| ×3 Luck | 0/4 | 5 | ×1,75 / ×1,16 | ×2,05 / ×1,57 | ×0,84 / ×0,88 | ×3,16 / ×2,13 |
| ×3 Luck | 0/4 | 6 | ×2,14 / ×1,16 | ×2,13 / ×1,57 | ×0,80 / ×0,88 | ×3,49 / ×2,14 |
| ×3 Luck | 2/4 | 1 | ×2,48 / ×1,20 | ×2,29 / ×1,30 | ×0,97 / ×1,01 | ×3,16 / ×1,61 |
| ×3 Luck | 2/4 | 2 | ×2,68 / ×1,31 | ×2,54 / ×1,52 | ×0,95 / ×1,02 | ×3,58 / ×1,90 |
| ×3 Luck | 2/4 | 3 | ×2,80 / ×1,36 | ×2,60 / ×1,78 | ×0,95 / ×1,02 | ×3,68 / ×2,19 |
| ×3 Luck | 2/4 | 4 | ×2,34 / ×1,36 | ×2,48 / ×1,79 | ×0,97 / ×1,02 | ×3,45 / ×2,25 |
| ×3 Luck | 2/4 | 5 | ×2,34 / ×1,37 | ×2,49 / ×1,81 | ×0,97 / ×1,02 | ×3,46 / ×2,28 |
| ×3 Luck | 2/4 | 6 | ×2,91 / ×1,37 | ×2,70 / ×1,81 | ×0,94 / ×1,02 | ×3,86 / ×2,29 |
| ×3 Luck | 4/4 | 1 | ×3,11 / ×1,32 | ×2,68 / ×1,38 | ×3,48 / ×1,71 | ×3,48 / ×1,71 |
| ×3 Luck | 4/4 | 2 | ×3,41 / ×1,47 | ×3,07 / ×1,65 | ×3,98 / ×2,03 | ×3,98 / ×2,03 |
| ×3 Luck | 4/4 | 3 | ×3,57 / ×1,52 | ×3,15 / ×1,96 | ×4,09 / ×2,34 | ×4,09 / ×2,34 |
| ×3 Luck | 4/4 | 4 | ×2,92 / ×1,54 | ×2,94 / ×2,01 | ×3,81 / ×2,43 | ×3,81 / ×2,43 |
| ×3 Luck | 4/4 | 5 | ×2,93 / ×1,56 | ×2,94 / ×2,04 | ×3,82 / ×2,46 | ×3,82 / ×2,46 |
| ×3 Luck | 4/4 | 6 | ×3,73 / ×1,56 | ×3,33 / ×2,05 | ×4,32 / ×2,47 | ×4,32 / ×2,47 |
| ×2 permanent + ×3 | 0/4 | 1 | ×6,19 / ×1,52 | ×3,81 / ×1,59 | ×0,97 / ×1,01 | ×6,57 / ×2,43 |
| ×2 permanent + ×3 | 0/4 | 2 | ×7,22 / ×1,76 | ×4,46 / ×1,98 | ×0,95 / ×1,02 | ×7,95 / ×3,15 |
| ×2 permanent + ×3 | 0/4 | 3 | ×7,79 / ×1,81 | ×4,62 / ×2,33 | ×0,95 / ×1,02 | ×8,33 / ×3,57 |
| ×2 permanent + ×3 | 0/4 | 4 | ×5,48 / ×1,90 | ×4,20 / ×2,49 | ×0,97 / ×1,02 | ×7,29 / ×3,91 |
| ×2 permanent + ×3 | 0/4 | 5 | ×5,50 / ×1,96 | ×4,21 / ×2,53 | ×0,97 / ×1,02 | ×7,31 / ×4,00 |
| ×2 permanent + ×3 | 0/4 | 6 | ×8,42 / ×1,96 | ×4,93 / ×2,54 | ×0,94 / ×1,02 | ×9,02 / ×4,03 |
| ×2 permanent + ×3 | 2/4 | 1 | ×7,18 / ×1,70 | ×4,70 / ×1,74 | ×3,48 / ×1,71 | ×7,00 / ×2,55 |
| ×2 permanent + ×3 | 2/4 | 2 | ×8,40 / ×2,01 | ×5,72 / ×2,26 | ×3,98 / ×2,03 | ×8,52 / ×3,32 |
| ×2 permanent + ×3 | 2/4 | 3 | ×9,07 / ×2,03 | ×6,00 / ×2,66 | ×4,09 / ×2,34 | ×8,94 / ×3,76 |
| ×2 permanent + ×3 | 2/4 | 4 | ×6,36 / ×2,19 | ×5,22 / ×2,92 | ×3,81 / ×2,43 | ×7,78 / ×4,15 |
| ×2 permanent + ×3 | 2/4 | 5 | ×6,37 / ×2,26 | ×5,23 / ×2,98 | ×3,82 / ×2,46 | ×7,80 / ×4,25 |
| ×2 permanent + ×3 | 2/4 | 6 | ×9,81 / ×2,27 | ×6,52 / ×3,01 | ×4,32 / ×2,47 | ×9,71 / ×4,29 |
| ×2 permanent + ×3 | 4/4 | 1 | ×8,21 / ×1,89 | ×5,67 / ×1,91 | ×7,52 / ×2,71 | ×7,52 / ×2,71 |
| ×2 permanent + ×3 | 4/4 | 2 | ×9,63 / ×2,29 | ×7,11 / ×2,57 | ×9,21 / ×3,54 | ×9,21 / ×3,54 |
| ×2 permanent + ×3 | 4/4 | 3 | ×10,4 / ×2,26 | ×7,54 / ×2,99 | ×9,68 / ×4,01 | ×9,68 / ×4,01 |
| ×2 permanent + ×3 | 4/4 | 4 | ×7,24 / ×2,48 | ×6,32 / ×3,36 | ×8,36 / ×4,46 | ×8,36 / ×4,46 |
| ×2 permanent + ×3 | 4/4 | 5 | ×7,26 / ×2,58 | ×6,34 / ×3,45 | ×8,38 / ×4,56 | ×8,38 / ×4,56 |
| ×2 permanent + ×3 | 4/4 | 6 | ×11,3 / ×2,58 | ×8,28 / ×3,49 | ×10,5 / ×4,61 | ×10,5 / ×4,61 |
| Server ×2 | 0/4 | 1 | ×1,39 / ×1,10 | ×1,44 / ×1,11 | ×1,03 / ×1,00 | ×2,09 / ×1,25 |
| Server ×2 | 0/4 | 2 | ×2,21 / ×2,32 | ×1,83 / ×1,37 | ×1,78 / ×1,54 | ×3,94 / ×2,38 |
| Server ×2 | 0/4 | 3 | ×1,74 / ×2,67 | ×1,61 / ×1,55 | ×1,23 / ×1,54 | ×2,78 / ×2,34 |
| Server ×2 | 0/4 | 4 | ×1,81 / ×4,43 | ×2,20 / ×2,15 | ×1,54 / ×3,40 | ×3,42 / ×6,48 |
| Server ×2 | 0/4 | 5 | ×1,82 / ×4,43 | ×2,20 / ×2,15 | ×1,54 / ×3,40 | ×3,43 / ×6,48 |
| Server ×2 | 0/4 | 6 | ×1,97 / ×4,47 | ×2,08 / ×2,08 | ×1,42 / ×3,34 | ×3,46 / ×6,44 |
| Server ×2 | 2/4 | 1 | ×2,08 / ×1,24 | ×1,69 / ×1,16 | ×1,16 / ×1,04 | ×2,32 / ×1,32 |
| Server ×2 | 2/4 | 2 | ×3,34 / ×2,82 | ×2,21 / ×1,50 | ×2,07 / ×1,68 | ×4,43 / ×2,59 |
| Server ×2 | 2/4 | 3 | ×2,65 / ×2,98 | ×1,96 / ×1,74 | ×1,44 / ×1,71 | ×3,13 / ×2,50 |
| Server ×2 | 2/4 | 4 | ×2,70 / ×5,28 | ×2,62 / ×2,47 | ×1,80 / ×3,91 | ×3,83 / ×7,18 |
| Server ×2 | 2/4 | 5 | ×2,71 / ×5,28 | ×2,62 / ×2,47 | ×1,80 / ×3,91 | ×3,85 / ×7,18 |
| Server ×2 | 2/4 | 6 | ×3,01 / ×5,33 | ×2,58 / ×2,40 | ×1,70 / ×3,85 | ×3,95 / ×7,14 |
| Server ×2 | 4/4 | 1 | ×2,73 / ×1,36 | ×1,94 / ×1,22 | ×2,60 / ×1,40 | ×2,60 / ×1,40 |
| Server ×2 | 4/4 | 2 | ×4,48 / ×3,24 | ×2,61 / ×1,63 | ×5,01 / ×2,84 | ×5,01 / ×2,84 |
| Server ×2 | 4/4 | 3 | ×3,57 / ×3,23 | ×2,33 / ×1,91 | ×3,56 / ×2,70 | ×3,56 / ×2,70 |
| Server ×2 | 4/4 | 4 | ×3,55 / ×5,99 | ×3,05 / ×2,77 | ×4,33 / ×7,99 | ×4,33 / ×7,99 |
| Server ×2 | 4/4 | 5 | ×3,56 / ×6,00 | ×3,06 / ×2,77 | ×4,35 / ×7,98 | ×4,35 / ×7,98 |
| Server ×2 | 4/4 | 6 | ×4,09 / ×6,04 | ×3,11 / ×2,69 | ×4,54 / ×7,96 | ×4,54 / ×7,96 |
| Server ×4 | 0/4 | 1 | ×6,56 / ×1,97 | ×2,97 / ×1,39 | ×1,65 / ×1,13 | ×7,74 / ×2,36 |
| Server ×4 | 0/4 | 2 | ×17,3 / ×18,3 | ×5,02 / ×2,46 | ×4,73 / ×4,57 | ×24,2 / ×13,3 |
| Server ×4 | 0/4 | 3 | ×7,68 / ×4,17 | ×3,96 / ×2,58 | ×2,41 / ×2,35 | ×12,9 / ×5,91 |
| Server ×4 | 0/4 | 4 | ×6,67 / ×7,99 | ×6,57 / ×6,72 | ×2,62 / ×14,7 | ×14,3 / ×53,0 |
| Server ×4 | 0/4 | 5 | ×6,70 / ×8,00 | ×6,59 / ×6,72 | ×2,63 / ×14,9 | ×14,4 / ×53,1 |
| Server ×4 | 0/4 | 6 | ×9,05 / ×8,06 | ×6,72 / ×6,01 | ×2,45 / ×13,2 | ×16,5 / ×48,2 |
| Server ×4 | 2/4 | 1 | ×8,18 / ×2,23 | ×3,55 / ×1,51 | ×3,66 / ×1,57 | ×8,28 / ×2,48 |
| Server ×4 | 2/4 | 2 | ×21,8 / ×20,4 | ×6,19 / ×2,84 | ×11,1 / ×8,04 | ×26,0 / ×14,0 |
| Server ×4 | 2/4 | 3 | ×9,69 / ×4,64 | ×4,95 / ×2,91 | ×5,75 / ×3,68 | ×13,9 / ×6,29 |
| Server ×4 | 2/4 | 4 | ×8,35 / ×9,33 | ×7,91 / ×8,11 | ×6,31 / ×31,0 | ×15,4 / ×56,3 |
| Server ×4 | 2/4 | 5 | ×8,38 / ×9,35 | ×7,94 / ×8,11 | ×6,35 / ×31,1 | ×15,5 / ×56,4 |
| Server ×4 | 2/4 | 6 | ×11,4 / ×9,41 | ×8,56 / ×7,27 | ×6,55 / ×28,5 | ×18,0 / ×51,3 |
| Server ×4 | 4/4 | 1 | ×9,77 / ×2,47 | ×4,18 / ×1,62 | ×8,94 / ×2,64 | ×8,94 / ×2,64 |
| Server ×4 | 4/4 | 2 | ×26,5 / ×22,5 | ×7,45 / ×3,23 | ×28,1 / ×15,0 | ×28,1 / ×15,0 |
| Server ×4 | 4/4 | 3 | ×11,8 / ×5,10 | ×6,02 / ×3,21 | ×15,0 / ×6,75 | ×15,0 / ×6,75 |
| Server ×4 | 4/4 | 4 | ×10,0 / ×10,7 | ×9,31 / ×9,51 | ×16,7 / ×60,4 | ×16,7 / ×60,4 |
| Server ×4 | 4/4 | 5 | ×10,1 / ×10,7 | ×9,34 / ×9,53 | ×16,8 / ×60,5 | ×16,8 / ×60,5 |
| Server ×4 | 4/4 | 6 | ×14,0 / ×10,8 | ×10,6 / ×8,53 | ×19,8 / ×55,0 | ×19,8 / ×55,0 |
| Server ×8 | 0/4 | 1 | ×33,7 / ×5,97 | ×6,47 / ×1,99 | ×13,2 / ×3,50 | ×33,1 / ×7,85 |
| Server ×8 | 0/4 | 2 | ×85,9 / ×41,1 | ×14,1 / ×6,14 | ×53,2 / ×36,3 | ×136 / ×91,2 |
| Server ×8 | 0/4 | 3 | ×39,9 / ×9,30 | ×10,1 / ×4,36 | ×23,5 / ×9,97 | ×61,9 / ×24,9 |
| Server ×8 | 0/4 | 4 | ×29,1 / ×22,0 | ×18,8 / ×29,4 | ×20,0 / ×94,8 | ×56,8 / ×227 |
| Server ×8 | 0/4 | 5 | ×29,3 / ×22,1 | ×18,9 / ×29,3 | ×20,2 / ×95,2 | ×57,3 / ×227 |
| Server ×8 | 0/4 | 6 | ×48,7 / ×22,1 | ×22,2 / ×22,2 | ×23,5 / ×82,0 | ×77,2 / ×190 |
| Server ×8 | 2/4 | 1 | ×37,3 / ×6,81 | ×7,98 / ×2,24 | ×23,7 / ×5,74 | ×33,6 / ×7,98 |
| Server ×8 | 2/4 | 2 | ×95,8 / ×46,4 | ×17,8 / ×7,23 | ×96,9 / ×63,8 | ×139 / ×93,1 |
| Server ×8 | 2/4 | 3 | ×44,4 / ×10,5 | ×13,0 / ×5,07 | ×43,5 / ×17,4 | ×63,1 / ×25,4 |
| Server ×8 | 2/4 | 4 | ×32,4 / ×25,8 | ×22,9 / ×35,5 | ×38,8 / ×163 | ×58,1 / ×231 |
| Server ×8 | 2/4 | 5 | ×32,6 / ×25,9 | ×23,0 / ×35,5 | ×39,1 / ×163 | ×58,6 / ×231 |
| Server ×8 | 2/4 | 6 | ×54,4 / ×25,9 | ×29,2 / ×27,7 | ×49,9 / ×138 | ×79,4 / ×193 |
| Server ×8 | 4/4 | 1 | ×40,9 / ×7,69 | ×9,62 / ×2,51 | ×34,2 / ×8,11 | ×34,2 / ×8,11 |
| Server ×8 | 4/4 | 2 | ×106 / ×51,8 | ×21,9 / ×8,35 | ×141 / ×95,0 | ×141 / ×95,0 |
| Server ×8 | 4/4 | 3 | ×49,2 / ×11,7 | ×16,2 / ×5,87 | ×64,3 / ×25,9 | ×64,3 / ×25,9 |
| Server ×8 | 4/4 | 4 | ×35,7 / ×29,9 | ×27,3 / ×41,9 | ×59,4 / ×235 | ×59,4 / ×235 |
| Server ×8 | 4/4 | 5 | ×35,9 / ×30,1 | ×27,4 / ×42,0 | ×59,9 / ×236 | ×59,9 / ×236 |
| Server ×8 | 4/4 | 6 | ×60,2 / ×30,1 | ×37,0 / ×32,5 | ×81,6 / ×197 | ×81,6 / ×197 |
| ×2 + ×3 + Server ×8 | 0/4 | 1 | ×78,4 / ×15,0 | ×49,7 / ×15,2 | ×38,2 / ×9,02 | ×53,4 / ×12,7 |
| ×2 + ×3 + Server ×8 | 0/4 | 2 | ×250 / ×102 | ×121 / ×51,6 | ×159 / ×108 | ×223 / ×163 |
| ×2 + ×3 + Server ×8 | 0/4 | 3 | ×119 / ×22,7 | ×95,6 / ×43,9 | ×72,6 / ×29,5 | ×104 / ×45,4 |
| ×2 + ×3 + Server ×8 | 0/4 | 4 | ×78,9 / ×67,2 | ×124 / ×259 | ×68,1 / ×263 | ×102 / ×381 |
| ×2 + ×3 + Server ×8 | 0/4 | 5 | ×79,4 / ×67,6 | ×124 / ×265 | ×68,7 / ×264 | ×103 / ×382 |
| ×2 + ×3 + Server ×8 | 0/4 | 6 | ×148 / ×66,8 | ×239 / ×187 | ×96,2 / ×219 | ×156 / ×312 |
| ×2 + ×3 + Server ×8 | 2/4 | 1 | ×82,4 / ×16,8 | ×66,4 / ×21,6 | ×46,4 / ×11,0 | ×53,9 / ×12,9 |
| ×2 + ×3 + Server ×8 | 2/4 | 2 | ×263 / ×116 | ×161 / ×77,6 | ×193 / ×136 | ×225 / ×166 |
| ×2 + ×3 + Server ×8 | 2/4 | 3 | ×125 / ×25,9 | ×129 / ×65,9 | ×89,5 / ×37,5 | ×105 / ×46,2 |
| ×2 + ×3 + Server ×8 | 2/4 | 4 | ×83,1 / ×75,5 | ×159 / ×400 | ×86,2 / ×324 | ×104 / ×387 |
| ×2 + ×3 + Server ×8 | 2/4 | 5 | ×83,5 / ×76,0 | ×160 / ×412 | ×87,0 / ×325 | ×105 / ×388 |
| ×2 + ×3 + Server ×8 | 2/4 | 6 | ×156 / ×75,0 | ×328 / ×287 | ×127 / ×267 | ×158 / ×317 |
| ×2 + ×3 + Server ×8 | 4/4 | 1 | ×86,3 / ×18,5 | ×84,4 / ×29,4 | ×54,5 / ×13,1 | ×54,5 / ×13,1 |
| ×2 + ×3 + Server ×8 | 4/4 | 2 | ×277 / ×131 | ×204 / ×112 | ×228 / ×169 | ×228 / ×169 |
| ×2 + ×3 + Server ×8 | 4/4 | 3 | ×131 / ×29,4 | ×165 / ×92,5 | ×107 / ×47,0 | ×107 / ×47,0 |
| ×2 + ×3 + Server ×8 | 4/4 | 4 | ×87,3 / ×84,1 | ×196 / ×587 | ×105 / ×393 | ×105 / ×393 |
| ×2 + ×3 + Server ×8 | 4/4 | 5 | ×87,8 / ×84,6 | ×197 / ×603 | ×106 / ×394 | ×106 / ×394 |
| ×2 + ×3 + Server ×8 | 4/4 | 6 | ×164 / ×83,5 | ×422 / ×428 | ×161 / ×321 | ×161 / ×321 |
| Tout + Luck Rush ×3 | 0/4 | 1 | ×202 / ×78,3 | ×177 / ×140 | ×50,5 / ×12,0 | ×65,6 / ×16,2 |
| Tout + Luck Rush ×3 | 0/4 | 2 | ×762 / ×791 | ×419 / ×456 | ×210 / ×152 | ×275 / ×219 |
| Tout + Luck Rush ×3 | 0/4 | 3 | ×367 / ×181 | ×343 / ×405 | ×98,0 / ×42,1 | ×130 / ×61,5 |
| Tout + Luck Rush ×3 | 0/4 | 4 | ×231 / ×440 | ×381 / ×2281 | ×95,6 / ×357 | ×132 / ×505 |
| Tout + Luck Rush ×3 | 0/4 | 5 | ×232 / ×443 | ×382 / ×2323 | ×96,4 / ×358 | ×133 / ×506 |
| Tout + Luck Rush ×3 | 0/4 | 6 | ×469 / ×441 | ×891 / ×1967 | ×144 / ×294 | ×210 / ×407 |
| Tout + Luck Rush ×3 | 2/4 | 1 | ×206 / ×83,2 | ×234 / ×218 | ×58,6 / ×14,2 | ×66,2 / ×16,4 |
| Tout + Luck Rush ×3 | 2/4 | 2 | ×777 / ×845 | ×544 / ×691 | ×245 / ×187 | ×277 / ×223 |
| Tout + Luck Rush ×3 | 2/4 | 3 | ×374 / ×193 | ×447 / ×669 | ×115 / ×52,2 | ×132 / ×62,4 |
| Tout + Luck Rush ×3 | 2/4 | 4 | ×236 / ×475 | ×484 / ×3438 | ×115 / ×432 | ×133 / ×512 |
| Tout + Luck Rush ×3 | 2/4 | 5 | ×237 / ×478 | ×486 / ×3482 | ×116 / ×433 | ×134 / ×513 |
| Tout + Luck Rush ×3 | 2/4 | 6 | ×479 / ×478 | ×1166 / ×3021 | ×179 / ×351 | ×213 / ×412 |
| Tout + Luck Rush ×3 | 4/4 | 1 | ×209 / ×88,2 | ×292 / ×314 | ×66,8 / ×16,6 | ×66,8 / ×16,6 |
| Tout + Luck Rush ×3 | 4/4 | 2 | ×792 / ×901 | ×668 / ×1008 | ×280 / ×226 | ×280 / ×226 |
| Tout + Luck Rush ×3 | 4/4 | 3 | ×381 / ×206 | ×551 / ×997 | ×133 / ×63,3 | ×133 / ×63,3 |
| Tout + Luck Rush ×3 | 4/4 | 4 | ×240 / ×511 | ×587 / ×4894 | ×135 / ×519 | ×135 / ×519 |
| Tout + Luck Rush ×3 | 4/4 | 5 | ×241 / ×515 | ×589 / ×4935 | ×136 / ×521 | ×136 / ×521 |
| Tout + Luck Rush ×3 | 4/4 | 6 | ×488 / ×516 | ×1441 / ×4358 | ×216 / ×418 | ×216 / ×418 |

### 4.3 Selon la réussite au crochetage (revenu moyen ; sans compétence · 0/4 · hypothèse niveau 1 · hypothèse niveau 5 · 4/4)

Hypothèses de réussite de l'étude de synthèse (aucune mesure réelle encore) : niveau 1 = 85 / 70 / 50 / 30 % aux tests 1 à 4, niveau 5 = 90 / 85 / 80 / 70 %. En PROD, « sans compétence » garde tout l'ancien système ; dans les trois autres, sans compétence = 0/4.

| Boosts | Zone | PROD | P3 multiplicatif | Additif strict (A) | Additif recommandé (B) |
| --- | --- | --- | --- | --- | --- |
| Aucun | 1 | ×1,00 · ×0,39 · ×0,68 · ×0,81 · ×1,00 | ×0,75 · ×0,75 · ×0,85 · ×0,90 · ×0,97 | ×0,75 · ×0,75 · ×0,85 · ×0,90 · ×0,97 | ×0,75 · ×0,75 · ×0,85 · ×0,90 · ×0,97 |
| Aucun | 3 | ×1,00 · ×0,37 · ×0,67 · ×0,80 · ×1,00 | ×0,68 · ×0,68 · ×0,80 · ×0,86 · ×0,95 | ×0,68 · ×0,68 · ×0,80 · ×0,86 · ×0,95 | ×0,68 · ×0,68 · ×0,80 · ×0,86 · ×0,95 |
| Aucun | 6 | ×1,00 · ×0,37 · ×0,66 · ×0,80 · ×1,00 | ×0,66 · ×0,66 · ×0,79 · ×0,85 · ×0,94 | ×0,66 · ×0,66 · ×0,79 · ×0,85 · ×0,94 | ×0,66 · ×0,66 · ×0,79 · ×0,85 · ×0,94 |
| ×2 permanent | 1 | ×1,95 · ×0,98 · ×1,43 · ×1,63 · ×1,95 | ×1,34 · ×1,34 · ×1,55 · ×1,65 · ×1,80 | ×0,80 · ×0,80 · ×1,00 · ×1,39 · ×2,05 | ×1,64 · ×1,64 · ×1,82 · ×1,91 · ×2,05 |
| ×2 permanent | 3 | ×2,10 · ×1,02 · ×1,51 · ×1,75 · ×2,10 | ×1,35 · ×1,35 · ×1,63 · ×1,77 · ×1,98 | ×0,75 · ×0,75 · ×0,98 · ×1,46 · ×2,25 | ×1,74 · ×1,74 · ×1,96 · ×2,08 · ×2,25 |
| ×2 permanent | 6 | ×2,15 · ×1,04 · ×1,54 · ×1,79 · ×2,15 | ×1,35 · ×1,35 · ×1,66 · ×1,81 · ×2,04 | ×0,73 · ×0,73 · ×0,97 · ×1,48 · ×2,32 | ×1,77 · ×1,77 · ×2,01 · ×2,13 · ×2,32 |
| ×3 Luck | 1 | ×3,11 · ×1,84 · ×2,42 · ×2,70 · ×3,11 | ×1,93 · ×1,93 · ×2,27 · ×2,43 · ×2,68 | ×0,86 · ×0,86 · ×1,39 · ×2,22 · ×3,48 | ×2,90 · ×2,90 · ×3,15 · ×3,28 · ×3,48 |
| ×3 Luck | 3 | ×3,57 · ×2,06 · ×2,74 · ×3,07 · ×3,57 | ×2,08 · ×2,08 · ×2,56 · ×2,80 · ×3,15 | ×0,81 · ×0,81 · ×1,46 · ×2,51 · ×4,09 | ×3,33 · ×3,33 · ×3,66 · ×3,83 · ×4,09 |
| ×3 Luck | 6 | ×3,73 · ×2,14 · ×2,86 · ×3,21 · ×3,73 | ×2,13 · ×2,13 · ×2,66 · ×2,93 · ×3,33 | ×0,80 · ×0,80 · ×1,49 · ×2,62 · ×4,32 | ×3,49 · ×3,49 · ×3,84 · ×4,03 · ×4,32 |
| ×2 permanent + ×3 | 1 | ×8,21 · ×6,19 · ×7,10 · ×7,55 · ×8,21 | ×3,81 · ×3,81 · ×4,63 · ×5,05 · ×5,67 | ×0,97 · ×0,97 · ×3,48 · ×5,10 · ×7,52 | ×6,57 · ×6,57 · ×6,98 · ×7,19 · ×7,52 |
| ×2 permanent + ×3 | 3 | ×10,4 · ×7,79 · ×8,97 · ×9,55 · ×10,4 | ×4,62 · ×4,62 · ×5,91 · ×6,56 · ×7,54 | ×0,95 · ×0,95 · ×4,16 · ×6,37 · ×9,68 | ×8,33 · ×8,33 · ×8,91 · ×9,22 · ×9,68 |
| ×2 permanent + ×3 | 6 | ×11,3 · ×8,42 · ×9,70 · ×10,3 · ×11,3 | ×4,93 · ×4,93 · ×6,41 · ×7,16 · ×8,28 | ×0,94 · ×0,94 · ×4,42 · ×6,87 · ×10,5 | ×9,02 · ×9,02 · ×9,67 · ×10,0 · ×10,5 |
| Server ×2 | 1 | ×2,73 · ×1,39 · ×2,02 · ×2,31 · ×2,73 | ×1,44 · ×1,44 · ×1,67 · ×1,78 · ×1,94 | ×1,03 · ×1,03 · ×1,27 · ×1,77 · ×2,60 | ×2,09 · ×2,09 · ×2,31 · ×2,43 · ×2,60 |
| Server ×2 | 3 | ×3,57 · ×1,74 · ×2,57 · ×2,98 · ×3,57 | ×1,61 · ×1,61 · ×1,93 · ×2,09 · ×2,33 | ×1,23 · ×1,23 · ×1,59 · ×2,33 · ×3,56 | ×2,78 · ×2,78 · ×3,11 · ×3,29 · ×3,56 |
| Server ×2 | 6 | ×4,09 · ×1,97 · ×2,93 · ×3,39 · ×4,09 | ×2,08 · ×2,08 · ×2,54 · ×2,77 · ×3,11 | ×1,42 · ×1,42 · ×1,91 · ×2,90 · ×4,54 | ×3,46 · ×3,46 · ×3,92 · ×4,17 · ×4,54 |
| Server ×4 | 1 | ×9,77 · ×6,56 · ×8,04 · ×8,73 · ×9,77 | ×2,97 · ×2,97 · ×3,51 · ×3,78 · ×4,18 | ×1,65 · ×1,65 · ×3,84 · ×5,90 · ×8,94 | ×7,74 · ×7,74 · ×8,25 · ×8,53 · ×8,94 |
| Server ×4 | 3 | ×11,8 · ×7,68 · ×9,54 · ×10,5 · ×11,8 | ×3,96 · ×3,96 · ×4,88 · ×5,34 · ×6,02 | ×2,41 · ×2,41 · ×6,13 · ×9,72 · ×15,0 | ×12,9 · ×12,9 · ×13,8 · ×14,3 · ×15,0 |
| Server ×4 | 6 | ×14,0 · ×9,05 · ×11,3 · ×12,4 · ×14,0 | ×6,72 · ×6,72 · ×8,43 · ×9,30 · ×10,6 | ×2,45 · ×2,45 · ×7,29 · ×12,3 · ×19,8 | ×16,5 · ×16,5 · ×17,9 · ×18,6 · ×19,8 |
| Server ×8 | 1 | ×40,9 · ×33,7 · ×37,0 · ×38,6 · ×40,9 | ×6,47 · ×6,47 · ×7,87 · ×8,57 · ×9,62 | ×13,2 · ×13,2 · ×22,9 · ×27,5 · ×34,2 | ×33,1 · ×33,1 · ×33,6 · ×33,8 · ×34,2 |
| Server ×8 | 3 | ×49,2 · ×39,9 · ×44,1 · ×46,1 · ×49,2 | ×10,1 · ×10,1 · ×12,8 · ×14,2 · ×16,2 | ×23,5 · ×23,5 · ×42,2 · ×51,2 · ×64,3 | ×61,9 · ×61,9 · ×63,0 · ×63,5 · ×64,3 |
| Server ×8 | 6 | ×60,2 · ×48,7 · ×53,9 · ×56,5 · ×60,2 | ×22,2 · ×22,2 · ×28,7 · ×32,1 · ×37,0 | ×23,5 · ×23,5 · ×48,7 · ×62,1 · ×81,6 | ×77,2 · ×77,2 · ×79,2 · ×80,2 · ×81,6 |
| ×2 + ×3 + Server ×8 | 1 | ×86,3 · ×78,4 · ×82,0 · ×83,8 · ×86,3 | ×49,7 · ×49,7 · ×65,1 · ×72,9 · ×84,4 | ×38,2 · ×38,2 · ×45,7 · ×49,3 · ×54,5 | ×53,4 · ×53,4 · ×53,9 · ×54,2 · ×54,5 |
| ×2 + ×3 + Server ×8 | 3 | ×131 · ×119 · ×124 · ×127 · ×131 | ×95,6 · ×95,6 · ×127 · ×142 · ×165 | ×72,6 · ×72,6 · ×88,1 · ×95,6 · ×107 | ×104 · ×104 · ×105 · ×106 · ×107 |
| ×2 + ×3 + Server ×8 | 6 | ×164 · ×148 · ×156 · ×159 · ×164 | ×239 · ×239 · ×321 · ×362 · ×422 | ×96,2 · ×96,2 · ×125 · ×140 · ×161 | ×156 · ×156 · ×158 · ×159 · ×161 |

### 4.4 Objets exceptionnels : meilleure rareté de la zone · meilleure rareté d'une tonne et plus (une ouverture sur N)

| Boosts | Réussites | Zone | PROD | P3 multiplicatif | Additif strict (A) | Additif recommandé (B) |
| --- | --- | --- | --- | --- | --- | --- |
| Aucun | 4/4 | 3 | 1 sur 51 · 1 sur 1 830 | 1 sur 51 · 1 sur 2 010 | 1 sur 51 · 1 sur 2 010 | 1 sur 51 · 1 sur 2 010 |
| Aucun | 4/4 | 6 | 1 sur 2 900 · 1 sur 108 000 | 1 sur 2 900 · 1 sur 114 000 | 1 sur 2 900 · 1 sur 114 000 | 1 sur 2 900 · 1 sur 114 000 |
| Aucun | 0/4 | 3 | 1 sur 66 · 1 sur 6 040 | 1 sur 64 · 1 sur 2 940 | 1 sur 64 · 1 sur 2 940 | 1 sur 64 · 1 sur 2 940 |
| Aucun | 0/4 | 6 | 1 sur 3 310 · 1 sur 328 000 | 1 sur 3 440 · 1 sur 158 000 | 1 sur 3 440 · 1 sur 158 000 | 1 sur 3 440 · 1 sur 158 000 |
| ×2 permanent | 4/4 | 3 | 1 sur 38 · 1 sur 740 | 1 sur 36 · 1 sur 875 | 1 sur 36 · 1 sur 875 | 1 sur 36 · 1 sur 875 |
| ×2 permanent | 4/4 | 6 | 1 sur 2 420 · 1 sur 50 800 | 1 sur 2 220 · 1 sur 54 300 | 1 sur 2 220 · 1 sur 54 300 | 1 sur 2 220 · 1 sur 54 300 |
| ×2 permanent | 0/4 | 3 | 1 sur 52 · 1 sur 1 650 | 1 sur 47 · 1 sur 1 340 | 1 sur 60 · 1 sur 2 640 | 1 sur 40 · 1 sur 1 060 |
| ×2 permanent | 0/4 | 6 | 1 sur 2 920 · 1 sur 107 000 | 1 sur 2 720 · 1 sur 77 300 | 1 sur 3 270 · 1 sur 144 000 | 1 sur 2 430 · 1 sur 63 900 |
| ×3 Luck | 4/4 | 3 | 1 sur 29 · 1 sur 399 | 1 sur 28 · 1 sur 520 | 1 sur 28 · 1 sur 520 | 1 sur 28 · 1 sur 520 |
| ×3 Luck | 4/4 | 6 | 1 sur 2 050 · 1 sur 30 000 | 1 sur 1 850 · 1 sur 34 400 | 1 sur 1 850 · 1 sur 34 400 | 1 sur 1 850 · 1 sur 34 400 |
| ×3 Luck | 0/4 | 3 | 1 sur 40 · 1 sur 718 | 1 sur 38 · 1 sur 821 | 1 sur 57 · 1 sur 2 400 | 1 sur 31 · 1 sur 596 |
| ×3 Luck | 0/4 | 6 | 1 sur 2 510 · 1 sur 52 300 | 1 sur 2 320 · 1 sur 50 200 | 1 sur 3 130 · 1 sur 132 000 | 1 sur 1 980 · 1 sur 38 600 |
| Server ×2 | 4/4 | 3 | 1 sur 25 · 1 sur 497 | 1 sur 28 · 1 sur 693 | 1 sur 19 · 1 sur 462 | 1 sur 19 · 1 sur 462 |
| Server ×2 | 4/4 | 6 | 1 sur 1 480 · 1 sur 31 100 | 1 sur 1 300 · 1 sur 31 700 | 1 sur 1 110 · 1 sur 27 300 | 1 sur 1 110 · 1 sur 27 300 |
| Server ×2 | 0/4 | 3 | 1 sur 35 · 1 sur 1 110 | 1 sur 36 · 1 sur 1 030 | 1 sur 27 · 1 sur 1 200 | 1 sur 21 · 1 sur 541 |
| Server ×2 | 0/4 | 6 | 1 sur 1 780 · 1 sur 65 500 | 1 sur 1 570 · 1 sur 44 700 | 1 sur 1 640 · 1 sur 72 200 | 1 sur 1 220 · 1 sur 32 100 |
| Server ×4 | 4/4 | 3 | 1 sur 16 · 1 sur 167 | 1 sur 16 · 1 sur 244 | 1 sur 8,1 · 1 sur 124 | 1 sur 8,1 · 1 sur 124 |
| Server ×4 | 4/4 | 6 | 1 sur 1 080 · 1 sur 12 100 | 1 sur 583 · 1 sur 8 980 | 1 sur 550 · 1 sur 8 480 | 1 sur 550 · 1 sur 8 480 |
| Server ×4 | 0/4 | 3 | 1 sur 21 · 1 sur 263 | 1 sur 21 · 1 sur 369 | 1 sur 12 · 1 sur 504 | 1 sur 8,4 · 1 sur 133 |
| Server ×4 | 0/4 | 6 | 1 sur 1 310 · 1 sur 18 700 | 1 sur 733 · 1 sur 13 100 | 1 sur 1 040 · 1 sur 42 200 | 1 sur 582 · 1 sur 9 270 |
| Server ×8 | 4/4 | 3 | 1 sur 8,4 · 1 sur 49 | 1 sur 9,0 · 1 sur 88 | 1 sur 4,0 · 1 sur 39 | 1 sur 4,0 · 1 sur 39 |
| Server ×8 | 4/4 | 6 | 1 sur 654 · 1 sur 3 990 | 1 sur 260 · 1 sur 2 570 | 1 sur 307 · 1 sur 3 040 | 1 sur 307 · 1 sur 3 040 |
| Server ×8 | 0/4 | 3 | 1 sur 10 · 1 sur 61 | 1 sur 12 · 1 sur 136 | 1 sur 4,8 · 1 sur 73 | 1 sur 4,0 · 1 sur 40 |
| Server ×8 | 0/4 | 6 | 1 sur 752 · 1 sur 4 930 | 1 sur 343 · 1 sur 3 900 | 1 sur 460 · 1 sur 7 090 | 1 sur 317 · 1 sur 3 180 |
| ×2 + ×3 + Server ×8 | 4/4 | 3 | 1 sur 4,7 · 1 sur 18 | 1 sur 3,0 · 1 sur 11 | 1 sur 3,4 · 1 sur 25 | 1 sur 3,4 · 1 sur 25 |
| ×2 + ×3 + Server ×8 | 4/4 | 6 | 1 sur 391 · 1 sur 1 540 | 1 sur 88 · 1 sur 318 | 1 sur 224 · 1 sur 1 650 | 1 sur 224 · 1 sur 1 650 |
| ×2 + ×3 + Server ×8 | 0/4 | 3 | 1 sur 5,2 · 1 sur 20 | 1 sur 4,0 · 1 sur 16 | 1 sur 3,8 · 1 sur 35 | 1 sur 3,4 · 1 sur 25 |
| ×2 + ×3 + Server ×8 | 0/4 | 6 | 1 sur 423 · 1 sur 1 710 | 1 sur 118 · 1 sur 478 | 1 sur 285 · 1 sur 2 620 | 1 sur 229 · 1 sur 1 700 |
| Tout + Luck Rush ×3 | 4/4 | 3 | 1 sur 2,5 · 1 sur 6,5 | 1 sur 1,8 · 1 sur 4,1 | 1 sur 3,2 · 1 sur 21 | 1 sur 3,2 · 1 sur 21 |
| Tout + Luck Rush ×3 | 4/4 | 6 | 1 sur 216 · 1 sur 557 | 1 sur 54 · 1 sur 123 | 1 sur 195 · 1 sur 1 270 | 1 sur 195 · 1 sur 1 270 |
| Tout + Luck Rush ×3 | 0/4 | 3 | 1 sur 2,6 · 1 sur 6,8 | 1 sur 2,2 · 1 sur 5,4 | 1 sur 3,5 · 1 sur 27 | 1 sur 3,2 · 1 sur 21 |
| Tout + Luck Rush ×3 | 0/4 | 6 | 1 sur 223 · 1 sur 579 | 1 sur 66 · 1 sur 163 | 1 sur 236 · 1 sur 1 820 | 1 sur 198 · 1 sur 1 300 |

### 4.5 Mutations : objets mutés / Rainbow (toutes zones)

| Boosts | Réussites | PROD | P3 multiplicatif | Additif strict (A) | Additif recommandé (B) |
| --- | --- | --- | --- | --- | --- |
| Aucun | 0/4 | 14,2 % / 0,20 % | 10,8 % / 0,12 % | 10,8 % / 0,12 % | 10,8 % / 0,12 % |
| Aucun | 2/4 | 14,2 % / 0,20 % | 12,6 % / 0,16 % | 12,6 % / 0,16 % | 12,6 % / 0,16 % |
| Aucun | 4/4 | 14,2 % / 0,20 % | 14,2 % / 0,20 % | 14,2 % / 0,20 % | 14,2 % / 0,20 % |
| ×2 permanent | 0/4 | 14,2 % / 0,20 % | 13,0 % / 0,17 % | 11,7 % / 0,14 % | 19,3 % / 0,31 % |
| ×2 permanent | 2/4 | 14,2 % / 0,20 % | 15,2 % / 0,23 % | 13,4 % / 0,18 % | 23,3 % / 0,40 % |
| ×2 permanent | 4/4 | 14,2 % / 0,20 % | 17,1 % / 0,28 % | 28,4 % / 0,52 % | 28,4 % / 0,52 % |
| ×3 Luck | 0/4 | 14,2 % / 0,20 % | 14,5 % / 0,21 % | 12,6 % / 0,16 % | 33,5 % / 0,65 % |
| ×3 Luck | 2/4 | 14,2 % / 0,20 % | 16,9 % / 0,28 % | 14,2 % / 0,20 % | 37,5 % / 0,76 % |
| ×3 Luck | 4/4 | 14,2 % / 0,20 % | 19,1 % / 0,35 % | 42,6 % / 0,91 % | 42,6 % / 0,91 % |
| ×2 permanent + ×3 | 0/4 | 14,2 % / 0,20 % | 17,5 % / 0,29 % | 14,2 % / 0,20 % | 61,9 % / 1,51 % |
| ×2 permanent + ×3 | 2/4 | 14,2 % / 0,20 % | 20,5 % / 0,39 % | 42,6 % / 0,91 % | 65,9 % / 1,65 % |
| ×2 permanent + ×3 | 4/4 | 14,2 % / 0,20 % | 23,2 % / 0,49 % | 71,0 % / 1,82 % | 71,0 % / 1,82 % |
| Server ×2 | 0/4 | 28,4 % / 0,40 % | 13,0 % / 0,17 % | 11,7 % / 0,14 % | 19,3 % / 0,31 % |
| Server ×2 | 2/4 | 28,4 % / 0,40 % | 15,2 % / 0,23 % | 13,4 % / 0,18 % | 23,3 % / 0,40 % |
| Server ×2 | 4/4 | 28,4 % / 0,40 % | 17,1 % / 0,28 % | 28,4 % / 0,52 % | 28,4 % / 0,52 % |
| Server ×4 | 0/4 | 56,8 % / 0,80 % | 15,7 % / 0,24 % | 13,4 % / 0,18 % | 47,7 % / 1,06 % |
| Server ×4 | 2/4 | 56,8 % / 0,80 % | 18,3 % / 0,32 % | 28,4 % / 0,52 % | 51,7 % / 1,18 % |
| Server ×4 | 4/4 | 56,8 % / 0,80 % | 20,7 % / 0,40 % | 56,8 % / 1,35 % | 56,8 % / 1,35 % |
| Server ×8 | 0/4 | 100,0 % / 1,41 % | 18,9 % / 0,34 % | 56,8 % / 1,35 % | 100,0 % / 2,94 % |
| Server ×8 | 2/4 | 100,0 % / 1,41 % | 22,2 % / 0,45 % | 85,2 % / 2,33 % | 100,0 % / 2,98 % |
| Server ×8 | 4/4 | 100,0 % / 1,41 % | 25,1 % / 0,57 % | 100,0 % / 3,03 % | 100,0 % / 3,03 % |
| ×2 + ×3 + Server ×8 | 0/4 | 100,0 % / 1,41 % | 31,3 % / 0,83 % | 100,0 % / 3,16 % | 100,0 % / 3,52 % |
| ×2 + ×3 + Server ×8 | 2/4 | 100,0 % / 1,41 % | 36,9 % / 1,11 % | 100,0 % / 3,38 % | 100,0 % / 3,54 % |
| ×2 + ×3 + Server ×8 | 4/4 | 100,0 % / 1,41 % | 42,1 % / 1,39 % | 100,0 % / 3,58 % | 100,0 % / 3,58 % |
| Tout + Luck Rush ×3 | 0/4 | 100,0 % / 1,41 % | 43,0 % / 1,44 % | 100,0 % / 3,48 % | 100,0 % / 3,78 % |
| Tout + Luck Rush ×3 | 2/4 | 100,0 % / 1,41 % | 51,1 % / 1,92 % | 100,0 % / 3,67 % | 100,0 % / 3,81 % |
| Tout + Luck Rush ×3 | 4/4 | 100,0 % / 1,41 % | 58,4 % / 2,40 % | 100,0 % / 3,83 % | 100,0 % / 3,83 % |

Détail par effet à 4/4 :

| Boosts | Modèle | Aucune | Shiny | Gold | Neon | Diamond | Glitch | Hacked | Rainbow |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Aucun | PROD | 85,8 % | 6,00 % | 3,00 % | 2,00 % | 1,50 % | 1,00 % | 0,50 % | 0,20 % |
| Aucun | P3 multiplicatif | 85,8 % | 6,00 % | 3,00 % | 2,00 % | 1,50 % | 1,00 % | 0,50 % | 0,20 % |
| Aucun | Additif strict (A) | 85,8 % | 6,00 % | 3,00 % | 2,00 % | 1,50 % | 1,00 % | 0,50 % | 0,20 % |
| Aucun | Additif recommandé (B) | 85,8 % | 6,00 % | 3,00 % | 2,00 % | 1,50 % | 1,00 % | 0,50 % | 0,20 % |
| ×3 Luck | PROD | 85,8 % | 6,00 % | 3,00 % | 2,00 % | 1,50 % | 1,00 % | 0,50 % | 0,20 % |
| ×3 Luck | P3 multiplicatif | 80,9 % | 7,47 % | 3,95 % | 2,78 % | 2,20 % | 1,55 % | 0,82 % | 0,35 % |
| ×3 Luck | Additif strict (A) | 57,4 % | 15,7 % | 8,62 % | 6,30 % | 5,18 % | 3,78 % | 2,07 % | 0,91 % |
| ×3 Luck | Additif recommandé (B) | 57,4 % | 15,7 % | 8,62 % | 6,30 % | 5,18 % | 3,78 % | 2,07 % | 0,91 % |
| Server ×2 | PROD | 71,6 % | 12,0 % | 6,00 % | 4,00 % | 3,00 % | 2,00 % | 1,00 % | 0,40 % |
| Server ×2 | P3 multiplicatif | 82,9 % | 6,89 % | 3,57 % | 2,46 % | 1,91 % | 1,32 % | 0,68 % | 0,28 % |
| Server ×2 | Additif strict (A) | 71,6 % | 11,1 % | 5,85 % | 4,14 % | 3,29 % | 2,32 % | 1,23 % | 0,52 % |
| Server ×2 | Additif recommandé (B) | 71,6 % | 11,1 % | 5,85 % | 4,14 % | 3,29 % | 2,32 % | 1,23 % | 0,52 % |
| Server ×4 | PROD | 43,2 % | 24,0 % | 12,0 % | 8,00 % | 6,00 % | 4,00 % | 2,00 % | 0,80 % |
| Server ×4 | P3 multiplicatif | 79,3 % | 7,92 % | 4,24 % | 3,03 % | 2,44 % | 1,74 % | 0,93 % | 0,40 % |
| Server ×4 | Additif strict (A) | 43,2 % | 20,2 % | 11,3 % | 8,48 % | 7,14 % | 5,34 % | 3,00 % | 1,35 % |
| Server ×4 | Additif recommandé (B) | 43,2 % | 20,2 % | 11,3 % | 8,48 % | 7,14 % | 5,34 % | 3,00 % | 1,35 % |
| Server ×8 | PROD | 0,000 % | 42,3 % | 21,1 % | 14,1 % | 10,6 % | 7,04 % | 3,52 % | 1,41 % |
| Server ×8 | P3 multiplicatif | 74,9 % | 9,09 % | 5,05 % | 3,73 % | 3,11 % | 2,30 % | 1,27 % | 0,57 % |
| Server ×8 | Additif strict (A) | 0,000 % | 32,1 % | 19,1 % | 15,1 % | 13,5 % | 10,7 % | 6,37 % | 3,03 % |
| Server ×8 | Additif recommandé (B) | 0,000 % | 32,1 % | 19,1 % | 15,1 % | 13,5 % | 10,7 % | 6,37 % | 3,03 % |
| ×2 + ×3 + Server ×8 | PROD | 0,000 % | 42,3 % | 21,1 % | 14,1 % | 10,6 % | 7,04 % | 3,52 % | 1,41 % |
| ×2 + ×3 + Server ×8 | P3 multiplicatif | 57,9 % | 13,0 % | 7,90 % | 6,39 % | 5,81 % | 4,70 % | 2,85 % | 1,39 % |
| ×2 + ×3 + Server ×8 | Additif strict (A) | 0,000 % | 29,8 % | 18,4 % | 15,2 % | 14,1 % | 11,7 % | 7,22 % | 3,58 % |
| ×2 + ×3 + Server ×8 | Additif recommandé (B) | 0,000 % | 29,8 % | 18,4 % | 15,2 % | 14,1 % | 11,7 % | 7,22 % | 3,58 % |
| Tout + Luck Rush ×3 | PROD | 0,000 % | 42,3 % | 21,1 % | 14,1 % | 10,6 % | 7,04 % | 3,52 % | 1,41 % |
| Tout + Luck Rush ×3 | P3 multiplicatif | 41,6 % | 16,2 % | 10,4 % | 8,88 % | 8,54 % | 7,30 % | 4,68 % | 2,40 % |
| Tout + Luck Rush ×3 | Additif strict (A) | 0,000 % | 28,8 % | 18,1 % | 15,2 % | 14,4 % | 12,1 % | 7,61 % | 3,83 % |
| Tout + Luck Rush ×3 | Additif recommandé (B) | 0,000 % | 28,8 % | 18,1 % | 15,2 % | 14,4 % | 12,1 % | 7,61 % | 3,83 % |

### 4.6 Poids : objets de 250 kg et plus / d'une tonne et plus

| Boosts | Réussites | PROD | P3 multiplicatif | Additif strict (A) | Additif recommandé (B) |
| --- | --- | --- | --- | --- | --- |
| Aucun | 0/4 | 2,90 % / 0,93 % | 5,70 % / 2,18 % | 5,70 % / 2,18 % | 5,70 % / 2,18 % |
| Aucun | 2/4 | 4,89 % / 1,82 % | 6,06 % / 2,37 % | 6,06 % / 2,37 % | 6,06 % / 2,37 % |
| Aucun | 4/4 | 6,27 % / 2,52 % | 6,39 % / 2,54 % | 6,39 % / 2,54 % | 6,39 % / 2,54 % |
| ×2 permanent | 0/4 | 5,52 % / 2,22 % | 8,14 % / 3,51 % | 5,88 % / 2,27 % | 8,64 % / 3,81 % |
| ×2 permanent | 2/4 | 7,60 % / 3,31 % | 8,64 % / 3,81 % | 6,23 % / 2,46 % | 8,88 % / 3,95 % |
| ×2 permanent | 4/4 | 9,20 % / 4,22 % | 9,12 % / 4,09 % | 9,12 % / 4,09 % | 9,12 % / 4,09 % |
| ×3 Luck | 0/4 | 7,94 % / 3,59 % | 10,0 % / 4,62 % | 6,06 % / 2,37 % | 10,8 % / 5,12 % |
| ×3 Luck | 2/4 | 9,97 % / 4,74 % | 10,6 % / 5,00 % | 6,39 % / 2,54 % | 11,0 % / 5,25 % |
| ×3 Luck | 4/4 | 11,6 % / 5,74 % | 11,2 % / 5,37 % | 11,2 % / 5,37 % | 11,2 % / 5,37 % |
| Server ×2 | 0/4 | 5,52 % / 2,22 % | 8,14 % / 3,51 % | 5,88 % / 2,27 % | 8,64 % / 3,81 % |
| Server ×2 | 2/4 | 7,60 % / 3,31 % | 8,64 % / 3,81 % | 6,23 % / 2,46 % | 8,88 % / 3,95 % |
| Server ×2 | 4/4 | 9,20 % / 4,22 % | 9,12 % / 4,09 % | 9,12 % / 4,09 % | 9,12 % / 4,09 % |
| Server ×8 | 0/4 | 18,2 % / 10,5 % | 16,4 % / 8,79 % | 13,0 % / 6,49 % | 18,0 % / 9,96 % |
| Server ×8 | 2/4 | 19,7 % / 11,5 % | 17,3 % / 9,47 % | 15,9 % / 8,44 % | 18,1 % / 10,0 % |
| Server ×8 | 4/4 | 21,1 % / 12,5 % | 18,2 % / 10,1 % | 18,2 % / 10,1 % | 18,2 % / 10,1 % |
| ×2 + ×3 + Server ×8 | 0/4 | 28,2 % / 18,3 % | 36,7 % / 24,8 % | 19,3 % / 10,9 % | 22,8 % / 13,5 % |
| ×2 + ×3 + Server ×8 | 2/4 | 29,3 % / 19,1 % | 38,5 % / 26,3 % | 21,2 % / 12,3 % | 22,9 % / 13,6 % |
| ×2 + ×3 + Server ×8 | 4/4 | 30,3 % / 19,8 % | 40,0 % / 27,7 % | 23,0 % / 13,6 % | 23,0 % / 13,6 % |
| Tout + Luck Rush ×3 | 0/4 | 44,2 % / 32,0 % | 53,9 % / 40,5 % | 22,1 % / 13,0 % | 25,1 % / 15,3 % |
| Tout + Luck Rush ×3 | 2/4 | 44,7 % / 32,5 % | 55,8 % / 42,4 % | 23,8 % / 14,2 % | 25,2 % / 15,3 % |
| Tout + Luck Rush ×3 | 4/4 | 45,2 % / 32,9 % | 57,5 % / 44,0 % | 25,3 % / 15,4 % | 25,3 % / 15,4 % |

### 4.7 Valeur de chaque achat : revenu moyen / médian multiplié par… (0/4 · 4/4), zones 1, 3, 6

« Seul » : contre le même joueur sans rien. « Ajouté à » : contre le même joueur qui a déjà les autres. Six zones et 2/4 dans `ADD-achats.csv`.

| Achat | Situation | Zone | PROD | P3 multiplicatif | Additif strict (A) | Additif recommandé (B) |
| --- | --- | --- | --- | --- | --- | --- |
| ×2 permanent (199 R$) | seul | 1 | ×2,51 / ×1,14 · ×1,95 / ×1,16 | ×1,78 / ×1,15 · ×1,86 / ×1,19 | ×1,07 / ×1,02 · ×2,12 / ×1,31 | ×2,19 / ×1,26 · ×2,12 / ×1,31 |
| ×2 permanent (199 R$) | seul | 3 | ×2,73 / ×1,28 · ×2,10 / ×1,28 | ×1,99 / ×1,66 · ×2,08 / ×1,55 | ×1,10 / ×1,10 · ×2,38 / ×1,67 | ×2,56 / ×1,97 · ×2,38 / ×1,67 |
| ×2 permanent (199 R$) | seul | 6 | ×2,82 / ×1,36 · ×2,15 / ×1,29 | ×2,06 / ×1,66 · ×2,16 / ×1,54 | ×1,11 / ×1,10 · ×2,47 / ×1,67 | ×2,69 / ×1,96 · ×2,47 / ×1,67 |
| ×2 permanent (199 R$) | ajouté à ×3 + Server ×8 | 1 | ×1,44 / ×1,59 · ×1,39 / ×1,55 | ×2,29 / ×2,94 · ×2,36 / ×3,36 | ×1,27 / ×1,25 · ×1,18 / ×1,19 | ×1,18 / ×1,19 · ×1,18 / ×1,19 |
| ×2 permanent (199 R$) | ajouté à ×3 + Server ×8 | 3 | ×1,59 / ×1,61 · ×1,53 / ×1,64 | ×2,43 / ×3,44 · ×2,43 / ×3,82 | ×1,30 / ×1,31 · ×1,19 / ×1,25 | ×1,20 / ×1,26 · ×1,19 / ×1,25 |
| ×2 permanent (199 R$) | ajouté à ×3 + Server ×8 | 6 | ×1,60 / ×1,70 · ×1,54 / ×1,62 | ×2,54 / ×2,78 · ×2,51 / ×3,71 | ×1,42 / ×1,25 · ×1,27 / ×1,20 | ×1,27 / ×1,21 · ×1,27 / ×1,20 |
| ×3 Luck (79 R$) | seul | 1 | ×4,73 / ×1,29 · ×3,11 / ×1,32 | ×2,57 / ×1,29 · ×2,77 / ×1,36 | ×1,14 / ×1,04 · ×3,60 / ×1,69 | ×3,87 / ×1,61 · ×3,60 / ×1,69 |
| ×3 Luck (79 R$) | seul | 3 | ×5,52 / ×1,59 · ×3,57 / ×1,52 | ×3,06 / ×2,11 · ×3,33 / ×1,93 | ×1,20 / ×1,19 · ×4,32 / ×2,30 | ×4,90 / ×2,76 · ×4,32 / ×2,30 |
| ×3 Luck (79 R$) | seul | 6 | ×5,82 / ×1,72 · ×3,73 / ×1,56 | ×3,24 / ×2,13 · ×3,54 / ×2,01 | ×1,21 / ×1,20 · ×4,59 / ×2,43 | ×5,30 / ×2,90 · ×4,59 / ×2,43 |
| ×3 Luck (79 R$) | ajouté à ×2 perm + Server ×8 | 1 | ×1,67 / ×1,86 · ×1,58 / ×1,79 | ×3,64 / ×4,62 · ×3,89 / ×6,02 | ×1,62 / ×1,57 · ×1,29 / ×1,31 | ×1,30 / ×1,32 · ×1,29 / ×1,31 |
| ×3 Luck (79 R$) | ajouté à ×2 perm + Server ×8 | 3 | ×1,92 / ×1,86 · ×1,81 / ×1,90 | ×4,07 / ×5,55 · ×4,15 / ×7,43 | ×1,67 / ×1,69 · ×1,32 / ×1,41 | ×1,33 / ×1,42 · ×1,32 / ×1,41 |
| ×3 Luck (79 R$) | ajouté à ×2 perm + Server ×8 | 6 | ×1,94 / ×2,07 · ×1,83 / ×1,92 | ×4,38 / ×4,33 · ×4,39 / ×6,39 | ×1,93 / ×1,59 · ×1,45 / ×1,33 | ×1,46 / ×1,33 · ×1,45 / ×1,33 |
| Server ×2 (19 R$) | seul | 1 | ×3,58 / ×1,33 · ×2,73 / ×1,36 | ×1,92 / ×1,17 · ×2,00 / ×1,21 | ×1,37 / ×1,06 · ×2,69 / ×1,38 | ×2,78 / ×1,32 · ×2,69 / ×1,38 |
| Server ×2 (19 R$) | seul | 3 | ×4,66 / ×3,67 · ×3,57 / ×3,23 | ×2,36 / ×2,08 · ×2,46 / ×1,88 | ×1,81 / ×2,06 · ×3,75 / ×2,66 | ×4,09 / ×3,13 · ×3,75 / ×2,66 |
| Server ×2 (19 R$) | seul | 6 | ×5,34 / ×6,62 · ×4,09 / ×6,04 | ×3,16 / ×2,82 · ×3,30 / ×2,64 | ×2,16 / ×4,52 · ×4,82 / ×7,81 | ×5,26 / ×8,72 · ×4,82 / ×7,81 |
| Server ×2 (19 R$) | ajouté à ×2 perm + ×3 | 1 | ×2,15 / ×1,51 · ×1,99 / ×1,52 | ×2,26 / ×1,52 · ×2,41 / ×1,72 | ×4,50 / ×1,79 · ×2,13 / ×1,65 | ×2,19 / ×1,66 · ×2,13 / ×1,65 |
| Server ×2 (19 R$) | ajouté à ×2 perm + ×3 | 3 | ×3,00 / ×2,97 · ×2,77 / ×3,01 | ×2,75 / ×1,90 · ×2,89 / ×2,12 | ×6,63 / ×3,60 · ×2,70 / ×2,51 | ×2,80 / ×2,53 · ×2,70 / ×2,51 |
| Server ×2 (19 R$) | ajouté à ×2 perm + ×3 | 6 | ×3,40 / ×6,55 · ×3,14 / ×6,78 | ×3,72 / ×3,51 · ×3,91 / ×4,16 | ×8,96 / ×12,2 · ×3,74 / ×9,97 | ×3,87 / ×9,98 · ×3,74 / ×9,97 |
| Server ×4 (49 R$) | seul | 1 | ×16,8 / ×2,37 · ×9,77 / ×2,47 | ×3,95 / ×1,47 · ×4,32 / ×1,60 | ×2,20 / ×1,20 · ×9,24 / ×2,61 | ×10,3 / ×2,49 · ×9,24 / ×2,61 |
| Server ×4 (49 R$) | seul | 3 | ×20,5 / ×5,73 · ×11,8 / ×5,10 | ×5,83 / ×3,46 · ×6,35 / ×3,16 | ×3,55 / ×3,15 · ×15,9 / ×6,64 | ×19,0 / ×7,93 · ×15,9 / ×6,64 |
| Server ×4 (49 R$) | seul | 6 | ×24,6 / ×11,9 · ×14,0 / ×10,8 | ×10,2 / ×8,15 · ×11,2 / ×8,37 | ×3,73 / ×17,9 · ×21,0 / ×54,0 | ×25,1 / ×65,4 · ×21,0 / ×54,0 |
| Server ×4 (49 R$) | ajouté à ×2 perm + ×3 | 1 | ×4,64 / ×2,83 · ×4,08 / ×2,90 | ×5,38 / ×3,11 · ×6,03 / ×4,37 | ×12,8 / ×3,31 · ×3,65 / ×2,35 | ×4,04 / ×2,54 · ×3,65 / ×2,35 |
| Server ×4 (49 R$) | ajouté à ×2 perm + ×3 | 3 | ×5,96 / ×4,90 · ×5,24 / ×4,95 | ×7,68 / ×4,66 · ×8,25 / ×6,69 | ×22,5 / ×8,69 · ×5,21 / ×4,57 | ×5,82 / ×4,96 · ×5,21 / ×4,57 |
| Server ×4 (49 R$) | ajouté à ×2 perm + ×3 | 6 | ×6,82 / ×12,0 · ×5,98 / ×12,1 | ×13,8 / ×16,4 · ×14,8 / ×20,3 | ×31,4 / ×71,0 · ×7,67 / ×32,1 | ×8,52 / ×35,5 · ×7,67 / ×32,1 |
| Server ×8 (99 R$) | seul | 1 | ×86,5 / ×7,19 · ×40,9 / ×7,69 | ×8,62 / ×2,10 · ×9,94 / ×2,47 | ×17,5 / ×3,70 · ×35,4 / ×8,00 | ×44,0 / ×8,30 · ×35,4 / ×8,00 |
| Server ×8 (99 R$) | seul | 3 | ×107 / ×12,8 · ×49,2 / ×11,7 | ×14,9 / ×5,85 · ×17,1 / ×5,77 | ×34,5 / ×13,4 · ×67,8 / ×25,5 | ×91,1 / ×33,4 · ×67,8 / ×25,5 |
| Server ×8 (99 R$) | seul | 6 | ×132 / ×32,8 · ×60,2 / ×30,1 | ×33,7 / ×30,1 · ×39,3 / ×31,9 | ×35,8 / ×111 · ×86,7 / ×193 | ×117 / ×257 · ×86,7 / ×193 |
| Server ×8 (99 R$) | ajouté à ×2 perm + ×3 | 1 | ×12,7 / ×9,88 · ×10,5 / ×9,82 | ×13,0 / ×9,58 · ×14,9 / ×15,4 | ×39,6 / ×8,90 · ×7,25 / ×4,82 | ×8,13 / ×5,23 · ×7,25 / ×4,82 |
| Server ×8 (99 R$) | ajouté à ×2 perm + ×3 | 3 | ×15,2 / ×12,6 · ×12,6 / ×13,0 | ×20,7 / ×18,9 · ×21,9 / ×31,0 | ×76,6 / ×29,0 · ×11,0 / ×11,7 | ×12,5 / ×12,7 · ×11,0 / ×11,7 |
| Server ×8 (99 R$) | ajouté à ×2 perm + ×3 | 6 | ×17,6 / ×34,1 · ×14,6 / ×32,3 | ×48,5 / ×73,7 · ×50,9 / ×123 | ×102 / ×215 · ×15,3 / ×69,7 | ×17,3 / ×77,4 · ×15,3 / ×69,7 |
| Luck Rush ×3 (événement) | seul | 1 | ×3,66 / ×1,25 · ×2,61 / ×1,28 | ×2,57 / ×1,29 · ×2,77 / ×1,36 | ×1,14 / ×1,04 · ×3,60 / ×1,69 | ×3,87 / ×1,61 · ×3,60 / ×1,69 |
| Luck Rush ×3 (événement) | seul | 3 | ×4,07 / ×1,49 · ×2,89 / ×1,45 | ×3,06 / ×2,11 · ×3,33 / ×1,93 | ×1,20 / ×1,19 · ×4,32 / ×2,30 | ×4,90 / ×2,76 · ×4,32 / ×2,30 |
| Luck Rush ×3 (événement) | seul | 6 | ×4,23 / ×1,62 · ×2,99 / ×1,48 | ×3,24 / ×2,13 · ×3,54 / ×2,01 | ×1,21 / ×1,20 · ×4,59 / ×2,43 | ×5,30 / ×2,90 · ×4,59 / ×2,43 |
| Luck Rush ×3 (événement) | ajouté au cumul des trois achats | 1 | ×2,58 / ×5,22 · ×2,43 / ×4,76 | ×3,57 / ×9,22 · ×3,46 / ×10,7 | ×1,32 / ×1,33 · ×1,23 / ×1,27 | ×1,23 / ×1,27 · ×1,23 / ×1,27 |
| Luck Rush ×3 (événement) | ajouté au cumul des trois achats | 3 | ×3,09 / ×7,95 · ×2,90 / ×7,02 | ×3,59 / ×9,23 · ×3,34 / ×10,8 | ×1,35 / ×1,43 · ×1,25 / ×1,35 | ×1,25 / ×1,36 · ×1,25 / ×1,35 |
| Luck Rush ×3 (événement) | ajouté au cumul des trois achats | 6 | ×3,17 / ×6,60 · ×2,97 / ×6,18 | ×3,72 / ×10,5 · ×3,41 / ×10,2 | ×1,50 / ×1,34 · ×1,34 / ×1,30 | ×1,35 / ×1,30 · ×1,34 / ×1,30 |

Dans A à 0/4, « Server ajouté à ×2 + ×3 » paraît énorme parce que le joueur ×2 + ×3 à 0/4 n'a que la référence gratuite (×0,95) : c'est le défaut de A, pas une qualité.

### 4.8 Un joueur ×3 Luck contre le même sans : 420 cas (6 zones × tous les colis × 0/4 à 4/4 × 4 situations de départ)

| Modèle | Rareté : colis sans aucun gain | dont meilleur colis de la zone | Rareté : cas en baisse | Poids : sans gain | Mutations : sans gain | Plus petit gain de rareté (points de %, hors nuls) |
| --- | --- | --- | --- | --- | --- | --- |
| PROD | 120 / 420 | 120 | 0 | 0 / 420 | 420 / 420 | 1,359 |
| P3 multiplicatif | 0 / 420 | 0 | 0 | 0 / 420 | 0 / 420 | 0,989 |
| Additif strict (A) | 0 / 420 | 0 | 0 | 0 / 420 | 0 / 420 | 0,166 |
| Additif recommandé (B) | 0 / 420 | 0 | 0 | 0 / 420 | 0 / 420 | 1,137 |

Contrôles de validité et de monotonie (probabilités ≥ 0, total 100 %, P(rareté ≥ r), poids et mutations jamais en baisse et en vraie hausse) :
- Monotonie de A (stricte), L = 1 a 60, 6 zones, tous les colis : 3717 controles, 0 defaut(s) ; plus petit gain de rarete d'un point de Luck : 0.0394 point de %
- Monotonie de la variante B, par source (somme 1 a 60 ; reussites 0 a 4), 6 zones, tous les colis : 10791 controles, 0 defaut(s)

Dans B, la hausse est garantie source par source (un bonus de plus, une réussite de plus). Le compteur S + k, lui, ne classe pas deux joueurs entre eux : ×3 Luck à 0/4 (compteur ×3) a de meilleures chances qu'un gratuit à 4/4 (compteur ×5). Dans A, le compteur classe tout le monde.

### 4.9 Un colis, chaque rareté (zone 3)

| Colis | Rareté de l'objet | gratuit 0/4 (×1) | gratuit 4/4 (×5) | ×3 Luck 4/4 (×7) | Server ×8 4/4 (×12) | cumul 4/4 (×17) | cumul + Luck Rush 4/4 (×20) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Common | Common | 99,5 % | 99,2 % | 97,5 % | 93,6 % | 90,1 % | 88,0 % |
| Common | Uncommon | 0,50 % | 0,83 % | 2,46 % | 6,30 % | 9,84 % | 11,8 % |
| Common | Rare | 0,005 % | 0,008 % | 0,025 % | 0,063 % | 0,098 % | 0,12 % |
| Uncommon | Common | 31,4 % | 26,1 % | 16,6 % | 10,3 % | 7,83 % | 6,90 % |
| Uncommon | Uncommon | 68,0 % | 73,0 % | 80,3 % | 81,3 % | 78,9 % | 77,2 % |
| Uncommon | Rare | 0,53 % | 0,94 % | 3,11 % | 8,40 % | 13,2 % | 15,9 % |
| Rare | Common | 11,1 % | 9,41 % | 6,32 % | 4,23 % | 3,43 % | 3,13 % |
| Rare | Uncommon | 28,0 % | 23,8 % | 16,0 % | 10,7 % | 8,68 % | 7,92 % |
| Rare | Rare | 60,9 % | 66,8 % | 77,7 % | 85,1 % | 87,9 % | 88,9 % |

### 4.10 Progression

- Gratuite : identique à P3 validée, donc aux temps déjà simulés (`S-temps.csv`, 101 parties) : zone 6 en 21 h 46 sans jamais crocheter, 21 h 02 avec une réussite moyenne (niveau 1), 18 h 21 à 4/4 ; ancien : 19 h 43. Début du jeu inchangé (zone 2 en 8 min).
- Payante : pas de nouvelle simulation de temps ; les multiplicateurs de revenu du 4.2 et du 4.3 donnent l'ordre de grandeur. Avec B, un acheteur d'un bonus personnel progresse au moins aussi vite qu'en PROD dès qu'il a la compétence (sans la compétence : ×1,74 au lieu de ×2,10 pour le gamepass en zone 3, conséquence de « sans compétence = 0/4 ») ; avec A, un acheteur qui réussit peu progresse comme un joueur gratuit.

## 5. Server Luck : mutations et rayons

Mutations à 4/4 sans autre bonus : 28,4 % à ×2, 56,8 % à ×4, 100 % à ×8, comme la PROD (tableau 4.5). À 0/4 : B donne 19,3 % / 47,7 % / 100 % ; A donne 11,7 % / 13,4 % / 56,8 %. En PROD le crochetage ne touche pas les mutations (28,4 / 56,8 / 100 % à tout niveau).
Intérêt d'une réussite quand tout est déjà muté : la Luck continue d'améliorer la qualité (Rainbow 2,94 % à 0/4 → 3,03 % à 4/4 sous Server ×8 dans B ; 1,35 % → 3,03 % dans A), la rareté et le poids.

Rayons, revenu moyen du rayon seul (×2 / ×4 / ×8) :

| Zone | PROD | P3 fusionnée (K3 : 0,4 ; 3 crans) | Proposé (1,1 ; 2 crans) | Colis le plus bas, proposé | Colis le plus rare : PROD → proposé à ×8 |
| --- | --- | --- | --- | --- | --- |
| 1 | ×1,25 / ×1,74 / ×2,74 | ×1,08 / ×1,17 / ×1,30 | ×1,27 / ×1,78 / ×2,68 | 93,8 % / 87,6 % / 76,7 % | 24,0 % → 23,3 % |
| 2 | ×1,89 / ×3,54 / ×3,54 | ×1,35 / ×1,82 / ×2,47 | ×2,29 / ×5,14 / ×10,2 | 55,8 % / 34,7 % / 17,0 % | 4,62 % → 26,8 % |
| 3 | ×1,47 / ×1,47 / ×1,47 | ×1,19 / ×1,41 / ×1,68 | ×1,61 / ×2,65 / ×4,38 | 18,2 % / 8,83 % / 3,81 % | 2,99 % → 22,4 % |
| 4 | ×1,62 / ×1,62 / ×1,62 | ×1,60 / ×2,45 / ×3,59 | ×1,97 / ×2,88 / ×3,45 | 16,8 % / 5,37 % / 1,41 % | 4,55 % → 9,93 % |
| 5 | ×1,63 / ×1,63 / ×1,63 | ×1,60 / ×2,45 / ×3,59 | ×1,98 / ×2,89 / ×3,48 | 16,9 % / 5,42 % / 1,42 % | 4,57 % → 10,00 % |
| 6 | ×1,63 / ×1,63 / ×1,63 | ×1,53 / ×2,29 / ×3,33 | ×1,96 / ×2,82 / ×3,36 | 16,9 % / 5,35 % / 1,39 % | 0,074 % → 0,16 % |

Seul point sous la PROD : zone 1 à ×8 (×2,68 contre ×2,74). Zone 2 à ×8 est très généreuse (×10,2 : un colis Rare sur quatre) ; un exposant de 1,05 la ramène à ×9,4 en gardant ×2 ≥ PROD partout (`explore-rayons.luau`).
Rappel de l'étude ARB : les rayons ne sont tirés qu'à la tombée de la nuit ; une Server Luck achetée de jour agit d'abord sur le contenu des colis, puis sur les rayons à la nuit suivante.

## 6. Textes commerciaux

Ta convention : « ×N » tout seul veut dire « s'additionne ». Aucun texte du jeu ne dit aujourd'hui comment les bonus se cumulent. Avec l'addition :

| Texte actuel (fichier:ligne) | Problème | Texte juste proposé |
| --- | --- | --- |
| « ×2 Luck » / « ×2 luck on every box, forever » (`Config/Monetization.luau:386`) | vrai seul ; avec un ×3 c'est +2, pas ×2 ; « every box » : colis offerts et colis de la roue à ×1 | « ×2 Luck on shelf boxes, forever. Adds up with other Luck (×2 + ×3 = ×5) » |
| Carte ×3 Luck « ×3 Luck! », « 1x → 3x » (`RobuxShopController.luau:1453`) | faux dès qu'un autre bonus est actif (×2 → ×5, ×8 → ×11) | afficher la vraie somme avant → après |
| « Better items for 30 min » (`Monetization.luau:509`) contre « rarer boxes! » (`MonetizationService.luau:366`) et « Rarer boxes for you » (`Config/LiveEvents.luau:327`) | le ×3 ne change pas les colis du rayon, seulement leur contenu | « Better items » partout |
| « ×N Server Luck » / « Whole server · 30 min », « Rarer boxes for everyone » (`Monetization.luau:518-520, 1173-1174`, `Config/Announce.luau:65-67`) | juste ; rien sur le cumul ni sur les mutations | ajouter « Adds up with your own Luck » ; « More mutations for everyone » pour l'effet vedette |
| « ×3 luck on every shelf box » (`Config/LiveEvents.luau:110`) | sur un joueur à ×13 : ×16, pas ×39 | « +3 Luck on every shelf box » ou garder « ×3 » avec la règle de cumul visible |
| « Clovers are falling: ×2 luck on every box! », « ×1.5 luck on every box! », « %s luck on every box! » (`Config/AdminAbuse.luau:74, 123, 133`) | idem ; « every box » trop large (ni caisse, ni roue) | « on every shelf box » ; « ×N total luck » seulement si l'annonce multiplie le total |
| « ×2 LUCK · 30 MIN », « JOIN THE GROUP FOR ×2 LUCK »… (`Config/Rewards.luau:362-377`) | le cadeau ne donne plus de Luck ; textes déjà remplacés à l'écran par ceux du renne, à supprimer avec le vieux ×2 | supprimer |
| « +%s LUCK » du crochetage (`Config/Lockpick.luau:117`) | vaut +1,5 aujourd'hui | +1 par réussite |
| Colonnes Now / After de la vue des chances (`RobuxShop/ChanceView.luau`, `Shared/ChanceDetails.luau`) | à recalculer avec la somme et le crochetage | une ligne « Luck bonuses add up » en tête de la vue |

Les probabilités détaillées de la vue « Odds » restent calculées par le même module que le tirage (`Shared/LuckP3`), donc exactes par construction ; à prouver par le banc.

## 7. Changements de code à faire après ton accord (rien n'est fait)

Tout reste derrière `Features.LuckP3` (PROD éteint, DEV allumé).

1. `src/shared/Config/LuckP3.luau` : `CombineBoosts` → somme des bonus actifs (type `Boosts` : `Dose`, `Pass`, `Server`, `Event`, `Admin` séparés ; plus de `Gift` ni de `Skill`) ; `ShelfExponent` 0,4 → 1,1 et `ShelfMaxSteps` 3 → 2 ; `ServerMutationRule` remplacée par la règle des mutations (total = naturel × x plafonné à 100 %, penchant 0,5 par rang) ; `MutationExponents` gardés pour le joueur sans bonus.
2. `src/shared/LuckP3.luau` : `Boosts`, `Lucks(boost, picks, steps)` → `(S − 1) + coefficient` (B) ou la règle A ; `EffectChances` et `RollEffect` (nouvelle formule, plus de `server` en paramètre) ; en-tête.
3. `src/shared/OpenLuck.luau` : `P3Boosts` (dose et gamepass lus à part : nouvelle `DoseFactorOf`, `PassFactorOf` existe ; sans `GiftFactorOf` ; événement et boost admin à part) ; commentaires d'en-tête périmés.
4. `src/server/Services/EventService.luau` (lignes 101-110, 170) et `AdminAbuseService.luau` (217-229) : exposer Luck Rush et le boost admin séparément (aujourd'hui `LiveEventShelfLuck` = leur produit).
5. `src/server/Services/StoreHeistService.luau` : `startReveal` (3866-3873 boosts, 3897-3901 Méga, 3966-3982 `Lucks`), `drawMutation` (1429-1430), `drawRarity` (1386-1388, inchangé si les exposants suffisent).
6. `src/shared/ChanceDetails.luau` (`PartsOf`, `CrateLuck`, `CrateWeights`, `ShelfStock`), `src/shared/ItemOdds.luau`, `src/client/Controllers/RobuxShop/ChanceView.luau`, `RobuxShopController.luau:1453` : mêmes sommes, colonnes Now / After, ligne de cumul.
7. `src/server/Services/WheelService.luau:211-223` et `MonetizationService.luau:1413-1417` (caisse) : somme avec dose et gamepass séparés.
8. `src/server/Services/GroupGiftService.luau:313-315` : ne plus relancer le vieux ×2 ; `OpenLuck.GiftFactorOf` hors du tirage.
9. Compteur du crochetage : +1 par réussite sous P3 (`Config/Lockpick.luau:57-62, 117`, `Reveal/OpenPick`, `LockpickController`), sans toucher à la DA.
10. Textes de la section 6 (`Config/Monetization`, `LiveEvents`, `AdminAbuse`, `Rewards`, `Announce`).
11. Banc `tools/ironix/bancs/luckp3-banc` : littéraux repris de `ADD-*.csv`, propriétés par source, somme ×5 / ×13 / ×16 / ×20, mutations 28,4 / 56,8 / 100 %, rayons ×2 ≥ PROD ; mutants. Relecture profonde (achats).

Ce qu'un humain devra jouer ensuite (achats) : un achat de ×3 Luck et de Server Luck dans le DEV, compteur et vue des chances avant / après.

## 8. Limites

- Taux de réussite du crochetage : hypothèses, pas des mesures (la télémétrie `LockpickSeries` vient d'être branchée).
- Pas de nouvelle simulation de temps de progression pour les joueurs payants.
- Server Luck : comptée avec des rayons regarnis sous le boost (étude ARB pour le rythme réel).
- Le penchant de qualité des mutations (0,5) et l'exposant des rayons (1,1) sont des V0 : ils se règlent sans changer la règle.
