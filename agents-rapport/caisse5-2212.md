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
- **Les gramophones déjà possédés rapportent 25 fois plus** (environ 494 M $/s → 12,35 Md $/s) dès l'allumage : confirmé
  par Cantin le 22/12 (« Oui, eux aussi »). Éteindre l'interrupteur les remettrait à l'ancien revenu : une fois allumé, ne plus l'éteindre.
- Chances selon la chance du joueur (règle de Luck actuelle) : ×2 : 20 / 50 / 20 / 8 / 2 ; ×3 : 0 / 55 / 30 / 12 / 3 ; ×5 : 0 / 25 / 50 / 20 / 5.
  L'étude disait 62,5 % de Gramophone dès ×2,5 : juste à ×2,5, mais au-delà il baisse au profit des plus rares.
- Lu au chargement : pris au prochain serveur, jamais en cours de partie. Client et serveur lisent la même valeur.

## Écran et caisse vont ensemble

- **La caisse ne se vend que si l'écran a exactement une case `Odd_<n>` par objet** (ni trop, ni trop peu), à la boutique comme au hub. Sinon la
  section ou le billboard disparaît, marcher sur la caisse du hub ne fait rien, et chaque écran écrit **un seul** avertissement dans la console.
  Aujourd'hui (6 cases, interrupteur éteint) : comme avant. Place DEV lue en Edit : 6 cases exactement dans les deux écrans
  (`F2R_Shadow_Odd_6` ne compte pas comme une case).
- **Réglé par le fichier seulement** : la clé Configs `Feature_ExclusiveCrateFive` (et `…Dev`) est refusée, avec une ligne dans la console
  (`Config/LiveFeatures.FileOnly`).
- **Retour arrière sans republier** : `Feature_RobuxCrate = false`, pris au prochain serveur (jeu DEV : `Feature_RobuxCrateDev = false` aussi). La
  caisse disparaît ; un achat déjà payé mais pas encore livré attend dans le profil ou chez Roblox que la caisse soit rallumée (règle existante).

## Achat payé avant la bascule, traité après

Le reçu ne dit que « 1, 3 ou 10 caisses » : le serveur qui le traite tire dans **sa** caisse. Donc le bon nombre d'objets, tirés parmi les 5
nouveaux. Le joueur qui avait vu la fusée à 25 % a 25 % de chances d'avoir le gramophone, de même rareté et de même revenu. Prouvé avec le vrai
code : dette ×3 d'un ancien serveur (3 objets donnés, une seule fois), reçu ×10 arrivé en retard (10 objets), reçus rappelés (rien de plus), fusée
et gramophone d'avant relus du profil avec leur poids et leur cote.

## Fichiers

- `src/shared/Config/Items.luau` (rareté du gramophone), `src/shared/Config/Monetization.luau` (`Crate.Odds`, `Crate.Items`),
  `src/shared/Contract/UI.luau` (note d'`Odd_6`, qui reste facultative), `src/shared/Config/Features.luau` (bloc de fin).
- Règle des cases : `src/shared/Contract/Find.luau` (`Find.numbered`), `src/client/Controllers/RobuxShopController.luau` (`crateShown`),
  `src/client/Controllers/ExclusiveShowcaseController.luau` (`shown`). Les lignes qui cachaient une `Odd_6` en trop sont retirées, inutiles.
- Clé Configs refusée : `src/shared/LiveFeatures.luau` (3 lignes), `src/shared/Config/LiveFeatures.luau` (`FileOnly`).
- `MonetizationService`, `ChanceDetails` et le film d'ouverture ne changent pas : ils lisent déjà la liste de `Config`.

## Preuves

| Contrôle | Résultat |
| --- | --- |
| `caisse5` (neuf) | SUCCES : 415 vérifications, 10 passes |
| `caisse5mut` | SUCCES : 21 mutants, tous rouges (dont : écran faux mais caisse vendue, avertissement répété, fusée sans prix, clé Configs acceptée) |
| `caisse5voisins` | SUCCES : 1 566 vérifications ; `robuxcrate`, `odds2`, `luckp3`, `v29selection`, `l894` (caisse), `oddsfix` (caisse) rejoués à 5 objets |
| Voisins, interrupteur éteint | `robuxcrate`, `caisseraccords`, `vitrine1712`, `boutique1612`, `a442` (interrupteurs à chaud) : SUCCES |
| `a208`, `boutiquev26`, `oddsfix` | rouges, journaux identiques à la base `18423989` rejouée (`20261222-163003-18423989`) |
| Lancements | `20261222-162501-7d04d36d`, puis `caisse5` et `caisse5mut` : `20261222-163135-0b1511aa` ; même arbre `src` `ed14611a` |
| Avant ces compléments (arbre `bb075925`) | `odds2`, `luckp3`, `v29selection`, `a413` : SUCCES ; `l894`, `a285` : rouges comme la base ; pas rejoués depuis, interrupteur éteint |
| Typecheck A/B (`scratchpad/tc-N`) | 28 / 1 des deux côtés, aucune erreur nouvelle |

Passes de `caisse5` : allumé, éteint, `…Dev` seul dans un jeu vu comme la PROD (= éteint), `…Dev` seul dans le vrai jeu DEV (GameId et Ids du DEV
= 5 objets) ; boutique et caisse du hub avec des écrans à 6 et à 5 cases : 5 et 5 ou 6 et 6 = vendue avec les bonnes chances, sinon pas vendue. Chances
écrites = tirées, à ×1, ×2, ×2,5, ×3 et ×5 ; vrais achats à ×1 et ×3 (1 000 tirages chacun). Fusée possédée, avec les vrais services : posée, encaissée
(10 s = 123,5 Md $), vendue (1 482 Md $) une seule fois.
Bancs alignés : `robuxcrate`, `odds2`, `oddsfix`, `v29selection`, `luckp3` (oublié par l'étude) choisissent leurs attentes, écrites à la main, selon
l'interrupteur ; `l894` prend le Crystal Skull au lieu de la fusée dans un lot d'exemple. `a413` : rien à changer. `a294` (hors dépôt, déjà
rouge) aura des échecs de plus le jour de l'allumage : ses attentes sont celles des 6 objets.

## Le jour de l'allumage (tout dans la même publication)

1. Écran v33 et `BB_ExclusiveShowcase` à 5 cases posés et vérifiés dans la place.
2. `ExclusiveCrateFive = true` et `ExclusiveCrateFiveDev = true`, dans le fichier.
3. Relancer `caisse5`, `caisse5mut`, `robuxcrate`, `odds2`, `luckp3`, `v29selection`.
4. **Fermer les anciens serveurs** juste après la publication : sinon des serveurs à 6 objets et à 5 objets tournent ensemble, avec deux caisses
   et deux revenus du gramophone.
5. Achat réel d'une caisse par Cantin dans le DEV (décision C2 : achat Robux).

**Ni l'un sans l'autre** : si l'écran et l'interrupteur ne vont pas ensemble, la caisse n'est pas vendue du tout.

## V0 et reste

- V0 : aucune valeur de jeu inventée. Un billboard introuvable compte comme 0 case : caisse du hub pas proposée.
- Avant fusion : relecture profonde (règle des achats Robux), par le chef.
- Pas fait : la ligne « nombre de cases = nombre d'objets » de `publication-paires-banc`. Ses tables ne savent dire que « présent ⇒ allumé » : il
  faudrait changer le relevé, le détecteur, ses données figées et ses comptes. La règle en jeu couvre déjà le risque.
- À ajouter à la Réserve par le chef : `ExclusiveCrateFive`, attend les deux écrans de Clément.

## Demande à Clément, prête à coller

> **L-985, caisse exclusive à 5 objets : le code est prêt et éteint, il attend tes deux écrans.** On allume dans la même publication que toi : préviens-nous quand
> ils sont prêts, sans les publier seuls.
>
> **Ordre des cases, le même dans les deux écrans** : `Odd_1` Disco Ball, EPIC, 60 % · `Odd_2` Golden Gramophone, **LEGENDARY**, 25 % · `Odd_3` Crystal Skull,
> MYTHIC, 10 % · `Odd_4` Neon Jukebox, SECRET, 4 % · `Odd_5` Golden Planet, DIVINE, 1 %.
>
> **1. Boutique v33**, `UI_RobuxShop_v2`, `Crate.Odds` : `Odd_1` à `Odd_5`, chacune avec `Icon`, `Chance`, `Rarity`, `ItemName`, `Income` (mêmes noms qu'aujourd'hui).
> Retire `Odd_6` **et** `F2R_Shadow_Odd_6` (supprimées, pas seulement cachées : une case en trop, même cachée, retire la caisse de la vente).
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
