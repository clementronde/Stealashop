# Lot N, 22/12 : caisse exclusive à 5 objets (L-985)

Base `18423989`, branche `worktree-agent-a25f39676135055bb`, rien poussé, aucun Play, aucune écriture dans Studio (place DEV lue en Edit).
Statut : **Codé, Vérifié auto, éteint partout** (`ExclusiveCrateFive = false`, `ExclusiveCrateFiveDev = false`).

## Ce qui change quand on l'allume

| Case | Objet | Rareté | Chance | À l'ouverture |
| --- | --- | --- | --- | --- |
| 1 | Disco Ball | Épique | 60 % | 1 IN 2 |
| 2 | Golden Gramophone | **Légendaire** (avant : Épique) | 25 % | 1 IN 4 |
| 3 | Crystal Skull | Mythique | 10 % | 1 IN 10 |
| 4 | Neon Jukebox | Secret | 4 % | 1 IN 25 |
| 5 | Golden Planet | Divin | 1 % | 1 IN 100 |

- La fusée n'est plus tirée, ni par la caisse ni par un colis. Sa ligne d'objet reste : celles déjà possédées gardent revenu, poids et cote.
- **Les gramophones déjà possédés rapportent 25 fois plus** (environ 494 M $/s → 12,35 Md $/s) dès l'allumage. Éteindre l'interrupteur les
  remet à l'ancien revenu : une fois allumé pour les joueurs, mieux vaut ne plus l'éteindre.
- Chances selon la chance du joueur (règle de Luck actuelle) : ×2 : 20 / 50 / 20 / 8 / 2 ; ×3 : 0 / 55 / 30 / 12 / 3 ; ×5 : 0 / 25 / 50 / 20 / 5.
  L'étude disait 62,5 % de Gramophone dès ×2,5 : juste à ×2,5, mais au-delà il baisse au profit des plus rares.
- Lu au chargement : pris au prochain serveur, jamais en cours de partie. Client et serveur lisent la même valeur.

## Achat payé avant la bascule, traité après

Le reçu ne dit que « 1, 3 ou 10 caisses » : le serveur qui le traite tire dans **sa** caisse. Donc le bon nombre d'objets, tirés parmi les 5
nouveaux. Le joueur qui avait vu la fusée à 25 % a 25 % de chances d'avoir le gramophone, de même rareté et de même revenu. Prouvé avec le vrai
code : dette ×3 d'un ancien serveur (3 objets donnés, une seule fois), reçu ×10 arrivé en retard (10 objets), reçus rappelés (rien de plus), fusée
et gramophone d'avant relus du profil avec leur poids et leur cote.

## Fichiers

- `src/shared/Config/Items.luau` (rareté du gramophone), `src/shared/Config/Monetization.luau` (`Crate.Odds`, `Crate.Items`),
  `src/shared/Contract/UI.luau` (note d'`Odd_6`, qui reste facultative), `src/shared/Config/Features.luau` (bloc de fin).
- **Accroches hors du lot, 3 et 4 lignes** : `src/client/Controllers/RobuxShopController.luau` et
  `src/client/Controllers/ExclusiveShowcaseController.luau` cachent une `Odd_6` oubliée quand la caisse a 5 objets. Éteint : aucun effet.
- `MonetizationService`, `ChanceDetails` et le film d'ouverture ne changent pas : ils lisent déjà la liste de `Config`.

## Preuves

| Contrôle | Résultat |
| --- | --- |
| `caisse5` (neuf) | SUCCES : 283 vérifications, 7 passes |
| `caisse5mut` | SUCCES : 13 mutants, 13 rouges (chance décalée, fusée encore tirable, listes de longueurs différentes, ligne de la fusée supprimée…) |
| `caisse5voisins` | SUCCES : 1 566 vérifications ; `robuxcrate`, `odds2`, `luckp3`, `v29selection`, `l894` (caisse), `oddsfix` (caisse) rejoués à 5 objets |
| Voisins, interrupteur éteint | `robuxcrate`, `odds2`, `luckp3`, `v29selection`, `a413`, `caisseraccords` : SUCCES |
| `oddsfix`, `l894`, `a285` | rouges, échecs identiques à la base `18423989` rejouée |
| Lancement final | `.lancements-bancs/20261222-160439-76b1bb3b`, arbre `src` `bb075925` identique au commit (`a413`, `caisseraccords`, `a285` : lancement `20261222-154654-6eed0b41`, même arbre) |
| Typecheck A/B (`scratchpad/tc-N`) | 28 / 1 des deux côtés, aucune erreur nouvelle |

Passes de `caisse5` : allumé, éteint, `…Dev` seul dans un jeu vu comme la PROD (= éteint) ; boutique et caisse du hub avec des écrans à 6 et à 5
cases. Chances écrites = tirées, à ×1, ×2, ×2,5, ×3 et ×5 ; vrais achats à ×1 et ×3 (1 000 tirages chacun).
Bancs alignés : `robuxcrate`, `odds2`, `oddsfix`, `v29selection`, `luckp3` (oublié par l'étude) choisissent leurs attentes, écrites à la main, selon
l'interrupteur ; `l894` prend le Crystal Skull au lieu de la fusée dans un lot d'exemple. `a413` : rien à changer. `a294` (hors dépôt, déjà
rouge) aura des échecs de plus le jour de l'allumage : ses attentes sont celles des 6 objets.

## Le jour de l'allumage (tout dans la même publication)

1. Écran v33 et `BB_ExclusiveShowcase` à 5 cases posés et vérifiés dans la place.
2. `ExclusiveCrateFive = true` et `ExclusiveCrateFiveDev = true`.
3. Relancer `caisse5`, `caisse5mut`, `robuxcrate`, `odds2`, `luckp3`, `v29selection`.
4. Achat réel d'une caisse par Cantin dans le DEV (décision C2 : achat Robux).

**Ni l'un sans l'autre** : interrupteur allumé avec les anciens écrans, les cases 3 à 5 ont le bon nom mais l'icône et la rareté d'un autre objet ; écran à
5 cases avec l'interrupteur éteint, le Golden Planet à 1 % n'est plus affiché. Dans les deux cas l'information d'achat est fausse.

## V0 et reste

- V0 : aucune valeur de jeu inventée. Seul choix : une `Odd_6` oubliée est cachée, pour ne pas montrer une chance fausse.
- Avant fusion : relecture profonde (règle des achats Robux), par le chef.
- À ajouter à la Réserve par le chef : `ExclusiveCrateFive`, attend les deux écrans de Clément.

## Demande à Clément, prête à coller

> **L-985, caisse exclusive à 5 objets : le code est prêt et éteint, il attend tes deux écrans.** On allume dans la même publication que toi : préviens-nous quand
> ils sont prêts, sans les publier seuls.
>
> **Ordre des cases, le même dans les deux écrans** : `Odd_1` Disco Ball, EPIC, 60 % · `Odd_2` Golden Gramophone, **LEGENDARY**, 25 % · `Odd_3` Crystal Skull,
> MYTHIC, 10 % · `Odd_4` Neon Jukebox, SECRET, 4 % · `Odd_5` Golden Planet, DIVINE, 1 %.
>
> **1. Boutique v33**, `UI_RobuxShop_v2`, `Crate.Odds` : `Odd_1` à `Odd_5`, chacune avec `Icon`, `Chance`, `Rarity`, `ItemName`, `Income` (mêmes noms qu'aujourd'hui).
> Retire `Odd_6` **et** `F2R_Shadow_Odd_6`.
>
> **2. Caisse du hub**, `ReplicatedStorage/Assets/UI/BB_ExclusiveShowcase`, `Root.Odds` : `Odd_1` à `Odd_5`, chacune avec `Icon`, `Chance`, `RarityLabel`, `RarityFill` et
> `Tooltip` (`ItemName`, `Income`). Retire `Odd_6`, et replace les `Star` et `RarityGlow` posées à côté des cases.
>
> **Le code écrit** le nom, le revenu et la chance (elle bouge avec la chance du joueur : « 62.5% » doit tenir dans la case). **À toi** : l'icône, le texte et la couleur de
> rareté, y compris le Gramophone en Légendaire.
>
> **3. Images et textes** : vérifie si la fusée se voit encore sur la page du jeu, les miniatures, les icônes des produits Crate 1, 3 et 10, ou leurs descriptions.
>
> **Ne supprime pas** le modèle `ITM_Exclusive_GoldenRocket` ni son icône : des joueurs en possèdent.
>
> **À savoir** : les gramophones déjà possédés passent Légendaires aussi, leur revenu est multiplié par 25. Les fusées ne changent pas.

## Ce que Cantin regarde en jeu

Rien maintenant : éteint, la caisse est celle d'aujourd'hui. Le jour de l'allumage : les 5 cases (boutique et hub), puis un vrai achat.
