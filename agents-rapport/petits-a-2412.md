# Vue « Odds » : onglets Lockpick et mutations à leur place (L-970, 24/12)

Statut : **Codé · Vérifié auto**, pas joué, rien poussé. Aucun interrupteur. L-533 (inventaire) est abandonnée (Cantin, 24/12) : rien n'a été changé pour elle.

## Ce qui change
- Tant que Clément n'a rien posé : rien. L'écran est le même qu'avant.
- Dès que `Root.PickTabs.Template` existe, les onglets « Lockpick 0/4 » à « 4/4 » quittent la colonne des caisses et vont dans cette rangée.
- Dès que `Root.Mutations.Template` existe, les mutations et les poids quittent le bas des raretés et vont dans cette section. Les raretés reprennent leur hauteur normale.
- Les deux sont indépendants : l'un peut arriver sans l'autre.
- Les chances affichées sont les mêmes, au même arrondi.

Code : `src/client/Controllers/RobuxShop/ChanceView.luau`. Contrat : neuf entrées facultatives dans `UI_ChanceDetails` (`src/shared/Contract/UI.luau`). Le ContractChecker les signalera en orange jusqu'à la pose, jamais en rouge.

## Pour Clément : quoi poser dans `StarterGui/UI_ChanceDetails/Root`

**`PickTabs`** (Frame), 5 onglets côte à côte
- `Template` : TextButton, `Visible = false`, copie de `BoxTabs.Choices.Template`. Enfants lus : `BoxName` (TextLabel), `Relief` et `Pressed` (Frame).
- Le code écrit « Lockpick 0/4 » dans `BoxName` et montre `Pressed` sur l'onglet choisi, `Relief` sur les autres.
- La rangée se cache seule pour une caisse exclusive et pour un joueur sans la compétence de crochetage.

**`Mutations`** (Frame), **13 lignes** et non 8 : 7 mutations, « No mutation », puis 5 classes de poids
- `Template` : Frame, `Visible = false`, copie de `Rarities.Template`. Enfants lus : `RarityName`, `Now`, `After`, `WhenActive` (TextLabel). `Pill` garde sa couleur, le code ne la teinte pas.
- Sans `RarityName` ou sans `Now`, la section reste cachée et les lignes restent sous les raretés.
- `ColAfter` et `ColWhenActive`, s'ils sont là, sont cachés sans leur colonne. `Heading` et `ColNow` ne sont jamais réécrits.
- Elle se cache seule pour une caisse exclusive.

**Mise en page, au choix**
- Avec un `UIListLayout` (comme `BoxTabs.Choices` aujourd'hui, un ScrollingFrame) : il place tout, le code ne touche ni position ni taille. Conseillé pour les 13 lignes au téléphone.
- Sans : le code part du `Template` et suit l'écart entre `Preview_1` et `Preview_2`, en largeur pour `PickTabs`, en hauteur pour `Mutations`. Si ça dépasse du cadre, il resserre.
- Les exemples `Preview_*` sont retirés en jeu.

## Preuves
- **Sans les éléments de Clément** : écran entier comparé avant et après le changement (texte, visibilité, position, taille, ordre, couleur de fond, onglet choisi), 99 états dans chacun des 3 réglages du banc : 0 différence. Comprend la version grise du code. Comparaison faite une fois, hors dépôt.
- **Banc `oddsfix`** étendu : 389 vérifications. Variantes `l970` (sans mise en page) et `l970liste` (avec) : les 5 onglets et les 13 lignes sont au bon endroit, dans l'ordre ; un clic change l'onglet choisi ; mêmes chances que sur l'écran d'aujourd'hui pour 2 offres × 5 résultats ; écran à moitié posé : retour à l'affichage d'aujourd'hui.
- **Mutants** : 16 sur 16 rouges, dont 9 pour L-970 (`oddsfix-banc/mutants.sh`, sans id au lanceur).
- **Typecheck** : 28 / 1 avant et après, aucune nouvelle erreur.
- **Place DEV** lue en Edit, sans rien écrire : `PickTabs` et `Mutations` n'y sont pas encore.
- **Bancs voisins** : 18 bancs lancés sur `ae0883d5`, 17 verts et 1 désactivé exprès (a40, remplacé depuis L-910). « Validation : OUI pour l'arbre src e3c29c6d… = commit ae0883d5 ». Dossier : `C:/StealAShop/.lancements-bancs/20261224-140540-ae0883d5`

**Pas vérifié** : le rendu réel, surtout la lisibilité des 13 lignes au téléphone. C'est à Clément de le juger une fois les éléments posés.

## Vu en passant, pas touché
Sur l'écran du DEV, les titres de colonnes disent « NOW » et « AFTER » en dur (`ColNow`, `ColAfter`). Depuis le 18/12 (`OddsWithoutWith`), les chiffres dessous sont « sans » et « avec » le boost. Pour un joueur qui a déjà le boost, « NOW » n'est donc pas sa chance du moment. Le code écrit « WITHOUT » et « WITH » dans `Heading.NowTitle` et `Heading.AfterTitle`, absents de cet écran.
