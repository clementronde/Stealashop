# Vue des chances (« Odds ») fausse : caisse exclusive et offres de Luck (Cantin, 18/12)

Statut : **Codé · Vérifié auto** (commit `c991006d`, base `9e9460b8`, rien poussé). Validé T- : sans objet (à jouer, plus bas).

## Cause (reproduite sur la place DEV, lecture seule par MCP)

L'écran `StarterGui.UI_ChanceDetails` de Clément (version F2R) contient, à côté de chaque `Template`, des lignes d'exemple
**`Preview_*` visibles** : 3 onglets (COMMON, UNCOMMON, RARE), 3 raretés (RARE 0.94 % → 3.19 %…), 5 objets de Noël
(Decorated Tree, Golden Reindeer, Crystal Snowflake, Santa's Sleigh, Snow Globe). Ses sections n'ont **aucun UIListLayout** (lignes
posées à la main) et pas de `Shelf`. `RobuxShop/ChanceView` ne retirait jamais ces exemples et clonait ses lignes à la position du
`Template` : tous les clones s'empilaient sous `Preview_1` (ZIndex plus bas). Le joueur voyait donc **les exemples de Clément**
au lieu des vrais chiffres :
- caisse ×1 / ×3 / ×10 : les 5 objets de Noël (aucun n'est dans la caisse), et une section de raretés d'exemple ;
- ×2 / ×4 / ×8 Server Luck et ×3 Luck : la même liste d'objets de démonstration (« ça parle d'items »), plus 3 raretés d'exemple.
`ChanceDetails.ForOffer` renvoyait les bons nombres (aucune erreur de calcul ni de sorte d'offre) ; la vue n'affichait juste
pas ses propres lignes. Le ×2 Luck permanent est un gamepass : pas de bouton Odds (`OfferKind` nil), inchangé.

## Correctif (`Features.OddsViewFix = true`, `OddsViewFixDev = true` ; coupé = comme avant)

`src/client/Controllers/RobuxShop/ChanceView.luau` seulement (ni `ChanceDetails`, ni `RobuxShopController`, ni l'UI de Clément) :
- `Preview_*` retirées de la copie du joueur (onglets, Shelf, Rarities, Items), une fois par écran, comme les autres contrôleurs ;
- sans UIListLayout, chaque clone posé sous le précédent au pas des exemples de Clément (Preview_2 − Preview_1), à partir du
  `Template` ; si les lignes dépassent le cadre, pas et hauteur resserrés d'autant (caisse : 6 objets pour 5 places, × 0,83 ;
  zone 6 : 5 onglets pour 3 places) ;
- **caisse** : section Items seule = les 6 objets de `Monetization.Crate.Items` à 30, 30, 25, 10, 4, 1 % (mêmes nombres que les
  `Odd_n`) ; section Rarities cachée ; titre `ColAfter` caché ;
- **Server Luck et ×3 Luck** : section Rarities seule (rareté de l'objet du colis choisi dans les onglets, zone du joueur,
  Now → After), aucune ligne d'objet clonée ; section Items cachée.

## Vérifié automatiquement

- Banc neuf **oddsfix** (`tools/ironix/bancs/oddsfix-banc`, inscrit au lanceur) : copie fidèle de l'écran DEV (positions,
  exemples, ColNow / ColAfter). **on** 46 vérif. 0 échec : caisse = 6 lignes, les 6 objets et chances en littéraux, 0 rareté,
  0 `Preview_`, 0 nom de démonstration, lignes sans chevauchement dans le cadre ; ×2 Server Luck et ×3 Luck = lignes de rareté
  dont Now et After égalent `ChanceDetails.Box` sans puis avec le facteur (calculé à part), la plus haute rareté monte, 0 ligne
  d'objet, autre colis et zone 6 (5 onglets, 5 raretés) rangés. **off** 12 vérif. 0 échec (exemples restés, objets sur les
  offres de Luck : le défaut d'aujourd'hui). Lanceur : SUCCES, arbre `src` identique au commit `c991006d`.
- **Mutants** (`mutants.sh`, copies temporaires) : 4/4 rouges (objets montrés sur la Luck, exemples gardés, objets empilés,
  chance d'un objet de la caisse faussée).
- Bancs voisins : **l885** SUCCES (649 vérif. ; attentes adaptées à OddsViewFix : plus de lignes d'objet sur la Luck ni de raretés
  sur la caisse, copies `.avant-oddsfix` ; son faux écran reçoit Position / Size / LayoutOrder comme tout GuiObject),
  **lotd1612** SUCCES. **chancesvraies** ECHEC_JEU **déjà rouge avant** (9 mêmes échecs sur la base `9e9460b8`, rouge aussi sur
  `9431b080` : attentes de la Config du 13/12, EventLuck et recalage de la chance ; sans lien, `ChanceDetails` non touché).
- Typecheck A/B : ancien solveur 27 / 27, nouveau 0 / 0, require inconnus 0, aucune différence.
- `bancs.sh planifier oddsfix` dira `[OK]` une fois fusionné (il cherche le script dans `C:\StealAShop`).

## Supposé, et ce que Cantin joue (DEV publié, ~2 min, PC puis téléphone)

Préparer : DEV publié avec ce commit. Faire : boutique Robux → Odds de la caisse ; puis Odds du ×2 Server Luck, changer
d'onglet de colis et de zone. Observer : caisse = Disco Ball, Golden Gramophone, Golden Rocket, Crystal Skull, Neon Jukebox,
Golden Planet à 30/30/25/10/4/1 %, rien d'autre ; Server Luck = raretés NOW → AFTER, aucun objet. Problème si : un objet de
Noël, une ligne superposée ou coupée. Le rendu des lignes resserrées est à juger par Clément.

## Pour Clément (proposition, rien touché)

- Sections Rarities / Items / BoxTabs en `ScrollingFrame` + `UIListLayout` (le code les respecte déjà : plus de placement ni de
  resserrement) ; sa fausse barre ScrollTrack / ScrollThumb deviendrait réelle.
- Une section `Shelf` (« prochain colis en rayon ») : la Server Luck change aussi la rareté des colis mis en rayon, chiffre
  calculé (`ForOffer.Shelf`) mais sans place sur son écran.
- `Pill` des raretés blanche : la teinte par rareté est à lui (le code ne la pose pas).
- Ne plus laisser de `Preview_*` visibles serait sans effet maintenant (retirées), mais un `ColWhenActive` serait utile pour la
  Server Luck en file (« When your ×N is active »).
