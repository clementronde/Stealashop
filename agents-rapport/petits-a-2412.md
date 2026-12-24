# Vue « Odds » : onglets Lockpick et mutations à leur place, vrais titres de colonnes (L-970, 24/12)

Statut : **Codé · Vérifié auto**, pas joué, rien poussé. Aucun interrupteur. L-533 (inventaire) est abandonnée (Cantin, 24/12) : rien n'a été changé pour elle.

## Ce qui change
- **Titres de colonnes, tout de suite** : l'écran du DEV disait « NOW » et « AFTER » au-dessus de chances « sans » et « avec » le boost. Il dit maintenant « WITHOUT » et « WITH ».
- Tant que Clément n'a rien posé : rien d'autre ne change.
- Dès que `Root.PickTabs.Template` existe, les onglets « Lockpick 0/4 » à « 4/4 » quittent la colonne des caisses et vont dans cette rangée.
- Dès que `Root.Mutations.Template` existe, les mutations et les poids quittent le bas des raretés et vont dans cette section. Les raretés reprennent leur hauteur normale.
- Les deux sont indépendants : l'un peut arriver sans l'autre.
- Les chances affichées sont les mêmes, au même arrondi.

Code : `src/client/Controllers/RobuxShop/ChanceView.luau`. Contrat : douze entrées facultatives dans `UI_ChanceDetails` (`src/shared/Contract/UI.luau`). Les trois titres de `Rarities` sont déjà dans la place ; le ContractChecker signalera les neuf autres en orange jusqu'à la pose, jamais en rouge.

## Pour Clément : quoi poser dans `StarterGui/UI_ChanceDetails/Root`

**`PickTabs`** (Frame), 5 onglets côte à côte
- `Template` : TextButton, `Visible = false`, copie de `BoxTabs.Choices.Template`. Enfants lus : `BoxName` (TextLabel), `Relief` et `Pressed` (Frame).
- Le code écrit « Lockpick 0/4 » dans `BoxName` et montre `Pressed` sur l'onglet choisi, `Relief` sur les autres.
- La rangée se cache seule pour une caisse exclusive et pour un joueur sans la compétence de crochetage.

**`Mutations`** (Frame), **13 lignes** et non 8 : 7 mutations, « No mutation », puis 5 classes de poids
- `Template` : Frame, `Visible = false`, copie de `Rarities.Template`. Enfants lus : `RarityName`, `Now`, `After`, `WhenActive` (TextLabel). `Pill` garde sa couleur, le code ne la teinte pas.
- Sans `RarityName` ou sans `Now`, la section reste cachée et les lignes restent sous les raretés.
- `ColAfter` et `ColWhenActive`, s'ils sont là, sont cachés sans leur colonne. `Heading` n'est jamais réécrit.
- Elle se cache seule pour une caisse exclusive.
- Copier aussi les titres `ColNow`, `ColAfter` et `ColWhenActive` de `Rarities` : le code y écrit les mêmes titres.

**Mise en page, au choix**
- Avec un `UIListLayout` (comme `BoxTabs.Choices` aujourd'hui, un ScrollingFrame) : il place tout, le code ne touche ni position ni taille. Conseillé pour les 13 lignes au téléphone.
- Sans : le code part du `Template` et suit l'écart entre `Preview_1` et `Preview_2`, en largeur pour `PickTabs`, en hauteur pour `Mutations`. Si ça dépasse du cadre, il resserre.
- Les exemples `Preview_*` sont retirés en jeu.

## Titres de colonnes : la règle
- Le code écrit dans `ColNow`, `ColAfter` et `ColWhenActive` de `Rarities`, `Mutations`, `Shelf` et `Items`, seulement si le `Heading` de la section n'a pas `NowTitle`, `AfterTitle` ou `WhenActiveTitle`.
- `OddsWithoutWith` allumé (aujourd'hui) : « WITHOUT » et « WITH ».
- `OddsWithoutWith` coupé : « NOW » et « AFTER » de Clément reviennent, ils sont justes dans ce cas. Troisième colonne : « When your ×2 is active ».
- `ChanceHeadingTitles` coupé, ou caisse exclusive : tous les textes de Clément.

## Preuves
- **Écran d'aujourd'hui** (sans `PickTabs` ni `Mutations`), comparé en entier avant et après, 99 états, avec et sans `OddsViewFix` : seuls les textes de `ColNow` et `ColAfter` changent. Comparaison faite une fois, hors dépôt.
- **Banc `oddsfix`** : 448 vérifications. Onglets et mutations à leur place et dans l'ordre, mêmes chances que sur l'écran d'aujourd'hui (2 offres × 5 résultats), écran à moitié posé, titres selon les deux interrupteurs coupés puis rallumés en route.
- **Mutants** : 20 sur 20 rouges, dont 9 pour les emplacements et 4 pour les titres (`oddsfix-banc/mutants.sh`, sans id au lanceur). Un mutant qui arrête le banc sans vérification ratée compte désormais comme non vu.
- **Typecheck** : 28 / 1 avant et après, aucune nouvelle erreur.
- **Place DEV** lue en Edit, sans rien écrire : `PickTabs` et `Mutations` n'y sont pas encore.
- **Bancs voisins** : 16 bancs verts sur `3519a716`, en deux lancements. Le premier (`C:/StealAShop/.lancements-bancs/20261224-142859-3519a716`) : 14 verts, et a208 et offres984 arrêtés par le délai de 600 s, machine saturée. Les deux relancés avec un délai plus long (`20261224-144105-3519a716`) : « Validation : OUI pour l'arbre src 00b313be… = commit 3519a716 (2 SUCCES) »

**Pas vérifié** : le rendu réel, surtout la lisibilité des 13 lignes au téléphone et des nouveaux titres. C'est à Clément de le juger.
