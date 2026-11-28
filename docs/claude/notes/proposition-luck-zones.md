# Luck et cote « 1 IN N » croissantes par zone : propositions chiffrées (L-441, L-538)

28/11, pour Cantin. Décision de départ : **seulement l'affichage change**. Le tirage, `LuckTable`, `BoxRarityOdds`, `ItemOdds` et tout ce qui touche aux Robux restent comme aujourd'hui. Les chiffres ci-dessous sortent du code de `main` (cf12b008), calculés hors Studio avec le chargeur de `tools/ironix/commun`.

## 1. Aujourd'hui

- **Luck affichée** (`BB_UnboxOdds.Odds` pendant les coups, `BB_ShelfOpen.Row.Luck`) : c'est la vraie chance tirée dans `Config/ShelfOpen.LuckTable` (×1 à ×10 ; ×1 dans 55 % des cas). En DEV, les gains des coups (`UnboxHitLuckDev`, affichage seul depuis a526) la montent jusqu'à ×4 la base, soit **×40 au plus**. La luck achetée (Server Luck ×2/×4/×8, ×3 Luck, arbre) la multiplie. **La table ne dépend pas de la zone** : on voit ×1 à ×40 partout.
- **Cote affichée** : elle monte de `OddsClimb.Start` = 2 jusqu'à la vraie cote de l'objet. Cette cote vient de `ItemOdds` (chance de l'objet sur un rayon de sa zone, sans la luck Robux), arrondie par `Formulas.UnboxOdds`.

| Zone | Luck affichée | Cote la plus commune (objet normal) | Cote la plus rare (objet normal) | Cote la plus rare (Colossal Rainbow) |
| --- | --- | --- | --- | --- |
| 1 | ×1 à ×40 | 1 IN 9 (Commun) | 1 IN 26 | 1 IN 5M |
| 2 | ×1 à ×40 | 1 IN 7 | 1 IN 690 (Peu commun) | 1 IN 120M |
| 3 | ×1 à ×40 | 1 IN 10 | 1 IN 290 (Rare) | 1 IN 50M |
| 4 | ×1 à ×40 | 1 IN 8 | 1 IN 200 (Épique) | 1 IN 38M |
| 5 | ×1 à ×40 | 1 IN 7 (Peu commun) | 1 IN 200 (Légendaire) | 1 IN 38M |
| 6 | ×1 à ×40 | 1 IN 7 (Rare) | 1 IN 3 500 (Secret) | 1 IN 640M |

**D'où vient le « 1 IN 12 » de la zone 6** : c'est la vraie cote. La cote dit à quel point l'objet est rare **dans sa zone**. En zone 6, les colis sont surtout Rare, Épique et Légendaire (`Rarities.ZoneOdds[6]` : Rare 38,9 %, Épique 36,4 %). Un Épique y sort donc 1 fois sur 10 à 12, alors qu'un Commun de zone 1 sort 1 fois sur 9 à 26. La vraie cote ne peut pas grimper d'une zone à l'autre. Il faut une échelle d'affichage.

## 2. Trois variantes

Même règle pour les trois : chaque zone a une plage, et **le bas d'une zone est le haut de la précédente**. Le compteur démarre au bas de la zone dès que le colis s'ouvre, puis monte vite au début et plus lentement à la fin.

| | Luck : plage par zone (×10, ×100 ou ×1 000 à chaque zone) | Cote : plage par zone | Suffixes |
| --- | --- | --- | --- |
| **A prudente** (×10) | Z1 1–10 · Z2 10–100 · Z3 100–1K · Z4 1K–10K · Z5 10K–100K · Z6 100K–1M | Z1 2–50 · Z2 50–500 · Z3 500–5K · Z4 5K–50K · Z5 50K–500K · Z6 500K–5M | K, M |
| **B celle de Clément** (×100) | Z1 1–100 · Z2 100–10K · Z3 10K–1M · Z4 1M–100M · Z5 100M–10B · Z6 10B–1T | Z1 2–50 · Z2 50–5K · Z3 5K–500K · Z4 500K–50M · Z5 50M–5B · Z6 5B–500B | K, M, B, T |
| **C spectaculaire** (×1 000) | Z1 1–1K · Z2 1K–1M · Z3 1M–1B · Z4 1B–1T · Z5 1T–1Qa · Z6 1Qa–1Qi | Z1 2–1K · Z2 1K–1M · … · Z6 1Qa–1Qi | K, M, B, T, **Qa, Qi** (nouveaux) |

**Ce que voit le joueur**, pour un tirage courant (×1 avec ses coups, ×2,5 affiché aujourd'hui), un très bon tirage (×10) et le meilleur (×40). Ensuite, quatre cotes : un Rare de zone 6 (vraie cote 1 IN 7), l'Épique de zone 6 (1 IN 12), le Secret normal (1 IN 3 500) et le Secret Colossal Rainbow (1 IN 640M) :

| Zone 6 | Luck ×2,5 / ×10 / ×40 | Cote 7 / 12 / 3 500 / 640M | Montée du meilleur tirage à 25 % / 50 % / 100 % de l'ouverture |
| --- | --- | --- | --- |
| A | 177K / 421K / 1M | 621K / 659K / 1,2M / 4,8M | 274K / 562K / 1M |
| B | 31B / 177B / 1T | 7,7B / 8,7B / 31B / 453B | 75B / 316B / 1T |
| C | 5,6Qa / 75Qa / 1Qi | 1,9Qa / 2,3Qa / 15Qa / 862Qa | 20Qa / 178Qa / 1Qi |

Zone 1 en B : luck 3,1 / 18 / 100 ; un Commun s'affiche « 1 IN 3 » ; montée du meilleur tirage : 7,5 / 32 / 100. Les autres zones suivent le même calcul, multiplié par 100 à chaque zone.

**Paliers de couleur (`LuckTiers`, 13 `Tier_NN` de Clément)** : en B, les `MinLuck` V0 de Clément (1, 10, 100… 1T) tombent juste. Chaque zone a deux paliers, et l'arc-en-ciel n'apparaît qu'au meilleur tirage de la zone 6. En A, il faudrait des paliers tous les √10 (1 ; 3,2 ; 10 ; 32… 1M) ; en C, tous les 10^1,5 (1 ; 32 ; 1K ; 32K… 1Qi). Dans les deux cas, Clément retouche ses 13 `MinLuck`.

## 3. Le lien entre l'affiché et le réel

- **Luck** : on garde `s`, la luck que le code calcule aujourd'hui (le ×N tiré avec les gains des coups, sans la luck achetée). La position dans la zone vaut `u = ln(s) / ln(40)`, bornée entre 0 et 1. La luck affichée vaut `bas_z × (haut_z / bas_z)^u × luck achetée`.
- **Cote** : on garde `N`, la vraie cote du plan du serveur. La position vaut `v = ln(N) / ln(10⁹)`, bornée entre 0 et 1, et la cote affichée vaut `bas_z × (haut_z / bas_z)^v`. La référence 10⁹ est fixe : changer le catalogue ne décale pas l'échelle.
- **Montée pendant l'ouverture** : on garde les tics, leurs sons et leur nombre. Seuls la valeur montrée et le rythme changent : `bas_z × (final / bas_z)^(1 − (1 − t)²)`, avec `t` la part de l'ouverture déjà faite (0,44 à 25 %, 0,75 à 50 %). Le « 1 IN N » fait de même sur les silhouettes, de `bas_z` à sa valeur finale. La cote finale de `BB_Reveal.Odds` passe par la même fonction, sinon elle retomberait à « 1 IN 7 ».
- **Garanties** : les deux fonctions sont **croissantes**, donc un meilleur tirage et un objet plus rare donnent toujours un plus gros nombre. Elles sont **bornées à la plage de la zone**. Comme `bas_(z+1) = haut_z`, aucune valeur d'une zone ne passe sous une valeur de la zone d'en dessous. Le seul cas d'égalité est la frontière : le plafond de Z1 vaut le plancher de Z2.
- **Ce qui ne change pas** : le tirage (`LuckTable`, `BoxRarityOdds`, `ShelfStepUp`, `ItemWeight`, `OpenLuck`), les vrais nombres dans les journaux et la télémétrie, et `Formulas.UnboxOdds`.
- **Robux, à exclure (vraies cotes)** :
  1. la **caisse exclusive** : les `Odd_n` en % de la boutique, et sa scène d'ouverture, où « 1 IN N » vaut 100 / sa chance (`Monetization.Crate.Reveal`, `ShopId` « ExclusiveCrate ») ;
  2. la **roue** : ses tours en plus seront en Robux (`Wheel.ExtraSpin`, pas encore branché), et son lot ZoneBox s'ouvre dans la scène de la caisse ;
  3. **Server Luck ×2/×4/×8 et ×3 Luck** : leurs cartes ne changent pas. Leur facteur multiplie la luck affichée **sans être remis à l'échelle** : ×2 achetée double vraiment le nombre montré. C'est la seule façon de dépasser le plafond d'une zone, et elle est honnête.

  **V0** : on remet à l'échelle **seulement l'ouverture d'un colis de rayon de magasin PNJ**. La caisse, la roue, les cadeaux de 15 et 60 min, le camion et la Fortune Tower gardent leurs vraies valeurs. Le socle de l'objet le plus rare (`BB_RarestDisplay.Odds`, « 1 in 5,300,000,000 ») garde aussi la vraie cote : c'est l'endroit où un joueur qui achète de la luck peut lire la vraie chance.

## 4. Où ça se code (à faire par Ironix)

- **Nouveau module pur `src/shared/ZoneLuckScale.luau`** : `luck(zone, s, bought)`, `odds(zone, N)` et `ease(t)`, avec un banc. Les réglages vont dans `Config/ShelfOpen.ZoneDisplay` (`LuckBounds`, `OddsBounds`, `LuckRef` = 40, `OddsRef` = 1e9, `Ease` = 2).
- **Interrupteurs `Features`** : `ZoneLuckScale = false` (PROD, règle C2) et `ZoneLuckScaleDev = true`.
- **Serveur** : dans `StoreHeistService.startReveal`, seulement pour un rayon de magasin PNJ, ajouter au `RevealStarted` un champ `ScaleZone` (1 à 6). Sans ce champ, rien n'est remis à l'échelle (caisse, roue, cadeaux).
- **Client** : dans `Controllers/Reveal/Unbox.luau`, il faut changer `showOdds`, `rollLuck` et `rollOdds` (point de départ au bas de la zone) ; côté plan de colis, `UnboxPlan` (`luckHit`, `climb`, `climbSilhouette` et `startOdds` pour l'adoucissement ; `formatOdds` gagne T, plus Qa et Qi en C) ; à la révélation, `RevealController` (`BB_Reveal.Odds`) ; puis `ShelfOpen/Logic.luckText` et `ShelfOpenController` (`BB_ShelfOpen.Row`). Pour la variante C, `LuckTiers.Suffixes` gagne aussi Qa et Qi. `LuckTierStyle` reçoit déjà la valeur affichée.
- **Lien avec L-537** : la remise à l'échelle ne change que le nombre du compteur au trèfle et, par lui, la couleur du palier. Elle n'ajoute aucun texte, et la petite « bulle » de chaque tic reste. Les textes qui jaillissent au-dessus du colis (« +0.2 LUCK », « x2 STREAK », « SUPER LUCK! ») deviendraient absurdes à côté de « ×31B LUCK ». **L-537 doit donc passer avant ou en même temps.**
- **Risque, en C seulement** : au-dessus de 2^53 (environ 9Qa), les nombres ne sont plus des entiers exacts. Ça ne gêne pas l'affichage, arrondi à 2 chiffres, mais aucun de ces nombres ne doit revenir dans un calcul.

## 5. La question pour Cantin

**Quelle échelle d'affichage pour la luck et la cote par zone : A prudente (×10 par zone, jusqu'à 1M), B celle de Clément (×100 par zone, jusqu'à 1T, colle aux 13 paliers de Clément ; V0 proposée) ou C spectaculaire (×1 000 par zone, jusqu'à 1Qi, nouveaux suffixes Qa et Qi et paliers à refaire) ?**
