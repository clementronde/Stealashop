# Vue des chances, suite : ×3 Luck « maintenant = après », et caisse exclusive liée à la chance (Cantin, 18/12)

Statut : **Codé · Vérifié auto** (commits `cd0d6836` et `b7e65a67`, base `d4edb8e3`, rien poussé). Validé T- : à jouer (plus bas).

## En tête : constat d'argent (règle d'équilibrage, NON changée, à trancher par Cantin)

**Sur la meilleure caisse de chaque zone, le ×3 Luck, la Server Luck ×2 / ×4 / ×8 et le ×2 Luck permanent ne changent pas la
rareté de l'objet. La vue disait vrai : 63 % → 63 % est exactement ce que fait le jeu.**

- Cause : `ShelfOpen.LuckBoost = "AboveBox"` (règle de Cantin du 13/11, vague 32). Dans `ShelfBoxes.ContentWeights`, la chance
  ne multiplie que les raretés **au-dessus de la caisse**, limitées aux raretés de la zone. La meilleure caisse d'une zone
  (zone 1 Peu commun, 2 et 3 Rare, 4 Épique, 5 Légendaire, 6 Secret) n'a aucune rareté de la zone au-dessus d'elle : rien à
  multiplier, quelle que soit la chance.
- Preuve (banc `odds2`) : zone 6, caisse Secret = Secret 63,45 %, Mythique 22,34 %, Légendaire 8,63 %, Épique 3,55 %, Rare
  2,03 %, identiques dans les 8 situations (sans bonus, ×3, Server ×2 / ×4 / ×8, ×2 permanent, ×2 + ×3, Server ×2 + ×3) : dans
  le calcul fait à part, dans la vue, ET dans 25 000 vrais tirages par situation (`drawLuckV2` + `drawShelfContent` extraits
  de `StoreHeistService`). Pareil pour les 6 zones.
- Ce n'est pas un achat sans effet partout : la caisse juste en dessous change bien (zone 6, caisse Mythique : Secret 0,84 %
  → 2,86 % avec ×3 ; zone 4, caisse Rare : Épique 0,87 % → 2,94 %), vue et tirage d'accord. Et sur la meilleure caisse la
  chance joue toujours sur le **poids** de l'objet (`ItemWeight.Roll`, donc le revenu), que la vue ne montre pas.
- Autre cas qui donne « maintenant = après » partout : une dose ×3 déjà en cours (un rachat ajoute 30 min, pas de chance).
- Pas corrigé : c'est une règle, pas un bug. Options pour Cantin : **A** garder (la vue est honnête) ; **B** faire agir la
  chance dans la meilleure caisse (par exemple prendre aux raretés du dessous pour donner à celle de la caisse) : valeur de
  jeu, à simuler ; **C** montrer aussi l'effet sur le poids dans la vue (demande une place sur l'écran de Clément).

## Point 1 : ce qui était faux dans la vue (`Features.OddsBoostFix` / `…Dev` = true ; coupé = avant)

- Hypothèses écartées : ×3 absent des `Parts` de la colonne After (il y est, part Personal, au même endroit que
  `drawLuckV2`) ; recalage `LuckRecalLockpick` oublié (il ne joue qu'après une série de crochetage incomplète ; la vue
  montre le cas sans crochetage, égal à toutes les réussites).
- Défaut trouvé : avec le gamepass **×2 Luck permanent**, le tirage fait dose × gamepass = ×6 (`OpenLuck.PersonalFactorOf`),
  mais After posait la dose seule (×3) ; et After passait SOUS Now pour qui avait déjà les deux. Corrigé dans
  `Shared/ChanceDetails` : `Parts.Pass`, After = dose × Pass. `ChanceView` non touché.
- Server Luck ×2 / ×4 / ×8, ×2 Luck permanent (compris dans Now, pas de bouton Odds : gamepass), bonus additifs, file
  d'attente (3e colonne) : vue = tirage, rien à corriger.

## Point 2 : caisse exclusive à la chance du joueur (`Features.CrateLuck` / `…Dev` = true ; coupé = chances fixes)

- Chance de la caisse = bonus du joueur comme pour un colis, sans ×N tiré ni crochetage : Server Luck + ×3 Luck (× gamepass
  ×2) additifs, × cadeau du groupe (`OpenLuck.Combine`). **V0 à confirmer** : événement LUCK et méga tirage d'admin non
  comptés ; compte restreint : pas de Server Luck (comme les colis).
- Règle reprise, aucune formule neuve : `OpenLuck.StockOdds` (celle des colis mis en rayon) sur les raretés de la caisse.

| Chance | Disco Ball | Gramophone | Rocket | Crystal Skull | Neon Jukebox | Golden Planet |
| --- | --- | --- | --- | --- | --- | --- |
| ×1 | 30 | 30 | 25 | 10 | 4 | 1 |
| ×1,5 | 20 | 20 | 37,5 | 15 | 6 | 1,5 |
| ×2 | 10 | 10 | 50 | 20 | 8 | 2 |
| ×2,5 et plus | 0 | 0 | 62,5 | 25 | 10 | 2,5 |

  La règle plafonne à ×2,5 (les Épiques tombent à 0 %) : ×3, ×5 ou ×8 donnent la même ligne. **Valeur de jeu à valider.**
- Tirage : `MonetizationService.grantCrate` passe à `drawCrate` les poids de `ChanceDetails.CrateWeights`, lus par les mêmes
  fonctions que l'affichage. Affichage : vue des chances de la caisse, cases `Odd_n.Chance` de la boutique Robux
  (`RobuxShopController`) et du hub (`ExclusiveShowcaseController`), relues chaque seconde / à chaque pas.
- Inchangé : la cote « 1 IN N » de l'ouverture (`crateOdds`, et l'Index du film V29 dans `ShelfOpen/`, non touché) reste
  celle de l'objet, comme pour les colis.

## Vérifié automatiquement (lanceur, commit `cd0d6836`, arbre `src` identique au commit)

- **odds2** (neuf, inscrit au lanceur avec `odds2mut`) : SUCCES, on 472 + off 479 vérif., 0 échec. Attentes calculées à part
  (`tools/ironix/bancs/odds2-banc/attentes.py` : tables recopiées à la main, règle réécrite, ni `ChanceDetails` ni `OpenLuck`).
  6 zones × toutes leurs caisses × 8 situations : vue = attentes ; vrai tirage = attentes (meilleure caisse : 8 situations ;
  caisse en dessous : 4) ; Now = After et tirage inchangé sur la meilleure caisse, différents en dessous ; caisse : ×1
  exactement 30 / 30 / 25 / 10 / 4 / 1, 10 états du joueur, textes des cases, vue d'achat, 200 000 vrais `drawCrate` avec les
  poids du vrai bloc de `grantCrate`. Passe coupée : After = dose seule, caisse fixe, `CrateTexts` nil.
- **Mutants odds2** : 7 / 7 rouges (After sans gamepass, vue sans chance perso, caisse affichée fixe, tirage de la caisse
  fixe, cadeau ignoré, part par objet fausse, chance appliquée à la rareté de la caisse dans le tirage).
- **robuxcrate** SUCCES (108 vérif. ; section neuve : vrai don par reçu à ×3, 300 tirages, aucun Épique), **oddsfix** SUCCES
  et ses 7 mutants rouges, **catalogue950**, **l885**, **lotd1612**, **luckrecal**, **caisseraccords** SUCCES.
  **chancesvraies** SUCCES : attentes refaites pour la Config du 18/12 (elle était rouge avant ce travail).
- Typecheck A/B : ancien solveur 27 / 27, nouveau 0 / 0, require inconnus 0.

## Supposé, non prouvé

- L'écriture des cases `Odd_n.Chance` avec une chance > ×1 dans les deux contrôleurs n'a pas de banc propre (leurs bancs
  passent à ×1 ; le texte vient de `ChanceDetails.CrateTexts`, lui vérifié). Place d'un texte comme « 62.5% » dans la case
  de Clément : à voir en jeu.
- Chance qui finit entre l'affichage et le reçu : le tirage prend la chance au moment du don (l'affichage suit à 1 s).

## À jouer par Cantin (achats : catégorie obligatoire ; DEV publié avec ces commits, ~4 min)

Préparer : compte permis, une dose ×3 Luck active (ou Server Luck). Faire : regarder les cases de la caisse du hub et de la
boutique, ouvrir Odds de la caisse, acheter ×3 ou ×10. Observer : cases et vue à 0 / 0 / 62,5 / 25 / 10 / 2,5 ; aucun Disco
Ball ni Gramophone reçu ; retour à 30 / 30 / 25 / 10 / 4 / 1 quand le boost finit. Problème si : cases restées à 30 %, un
Épique reçu sous ×3, texte coupé. Déjà vérifié auto : nombres, tirage, compte d'objets, sauvegarde.

## Hors périmètre, à signaler

- `.claude/rules/colis.md` dit « une caisse à chances fixes ne laisse pas croire qu'un boost améliore son contenu » : la
  caisse exclusive n'est plus à chances fixes ; `Contract/UI.luau` cite encore `Monetization.Crate.Odds` comme source des
  cases. Non touchés.
- Lanceur des bancs (hors dépôt) : deux lignes ajoutées en fin de tableau, `odds2` et `odds2mut`.
- Ligne `Co-Authored-By` : Claude Fable 5.2 (le modèle qui a écrit), pas Opus 5.5 comme le demandait le brief.
