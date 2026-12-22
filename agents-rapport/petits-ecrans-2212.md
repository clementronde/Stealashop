# Lot petits-ecrans (22/12)

Base : `e163f6cf` (HEAD d'`integration-2212` au lancement). Interrupteur commun `SmallScreens2212` true / true ; `BubbleScreenSize` false / false à part.
Statut : Codé et vérifié auto. Rien n'a été joué ni vu à l'écran.

## À trancher (Cantin) : la taille de la bulle (L-456 point 2)

Le titre demande une bulle « plus grande au téléphone », mais la recette de la liaison (diamètre × 1,5, 11,8 % de la hauteur, 48 px au moins) la rend **plus petite** au téléphone : disque de 100 px aujourd'hui (modèle de 150 px), 48 px avec la recette à 390 px de haut. Sur PC en 1080, il passe de 100 à 127 px. Le code est prêt derrière `BubbleScreenSize`, éteint partout. Recommandation : le laisser éteint, sauf si Clément veut vraiment la recette.

## Ce que le joueur verra

1. **L-801, Upgrades** : le prix n'est plus jamais assombri. Au clic sans assez d'argent, le message rouge du serveur « Not enough cash » et son son d'erreur. Au plus une demande par seconde tant que le serveur n'a pas répondu (attente existante). Une ligne au cadenas ne demande toujours rien. `UpgradesListController.luau:194, 344, 386` ; refus : `SkillTreeService.luau:470` (inchangé).
2. **L-930, Index** : la hauteur du défilement suit le contenu réel, 6 ou 7 zones. `IndexController.luau:2483`.
3. **L-337, caisse exclusive** : plus de saut toutes les 4 s. Dans le DEV, `Rays` porte `FigmaSpin` : `FramewispFx` et `CrateLoop` écrivaient tous deux sa rotation. `CrateLoop` la lui laisse ; sans `FigmaSpin`, il tourne en continu. `UI/CrateLoop.luau:77, 191, 302`.
4. **L-456 point 3, bulle ×10 et plus** : le dégradé de `Shine` tourne, plus celui du disque. `BubbleController.luau:297`.
5. **L-607, achat de l'étage** : plus de contour autour du présentoir 8, déjà occupé ; reste celui du panneau, déjà suivi (`OutlineController.luau:398`). `UpgradeController.luau:1124`. Choix : renvoyer le point de l'étage aurait entouré tout le sol de la boutique.
6. **L-489 point 1, fourgon** : `TitleShadow` reçoit le texte de `Title`. `ArmoredVanService.luau:777, 793`.
7. **L-927, GIVE de l'admin** : le nom de plusieurs mots passe sur deux lignes, l'étiquette montant jusque sous l'icône, sur la copie seulement. `AdminController.luau:853`.
8. **L-350 c, roue** : la part gagnante clignote 3 fois à l'arrêt ; fermer ou relancer l'éteint. `WheelController.luau:636-690`.
9. **L-898, alerte de vol** : l'objet volé en 3D dans `ItemViewport`, présent dans l'écran du DEV. Pas d'emplacement ou pas de modèle : l'icône, si l'écran en a une. `TheftAlertController.luau:477, 605`.

Demande annulée par une décision plus récente : L-337 point 2 (titres qui brillent en boucle), refusé par Clément le 13/12 (`docs/claude/taches/UI-023.md:49`). À savoir : la Réserve prévoit de refaire tout l'écran de l'alerte de vol (`docs/claude/RESERVE-prochaines-MAJ.md:102`).

## Valeurs V0

| Valeur | Où |
| --- | --- |
| 3 clignotements, 0,2 s allumé, 0,15 s éteint | `WheelController.luau:637-639` |
| Texte du nom jusqu'à 6 px (8 dans l'écran), interligne 1 | `AdminController.luau`, `FULL_NAME_MIN_TEXT` |

Écart à la règle 6 : ces deux V0 sont dans le contrôleur, `Config/Wheel` et `Config/Admin` n'étant pas à ce lot. La caméra 3D reprend `Config/SecuredCard.Preview`. Aucune valeur existante ne change.

## Lignes à poser par le chef

- **Lanceur** (`BANCS=(`) : `"petitsecrans:$REPO/tools/ironix/bancs/petitsecrans-banc/run.sh:$REPO"`
- **`src/shared/Contract/UI.luau`, après la ligne 111** : `{ Path = "ItemViewport", Class = "ViewportFrame", Optional = true, Note = "pas d'objet volé en 3D (L-898)" },`
- **Même fichier**, facultatifs aussi : `Wheel.Segment_NN.WinGlow` (Frame, boucle de la ligne 1790) et `TitleShadow` (TextLabel) de `BB_VanGauge`.
- **`src/client/Controllers/RobuxShopController.luau:2470`**, même saut pour les rayons sans `FigmaSpin` : `local turn = if smooth then (spec.RaysTurn * t / spec.RaysPeriod) % 360 else spec.RaysTurn * (t % spec.RaysPeriod) / spec.RaysPeriod`, avec `smooth` = `SmallScreens2212`. Non testé.

## Clément

Noms à confirmer : `ItemViewport` (`UI_TheftAlert`), `WinGlow` (`UI_Wheel`), `TitleShadow` (`BB_VanGauge`), `Shine` / `ShineFill` (`BB_TrainBubble`). Ils existent dans le DEV, lus en Edit le 22/12. Rien à livrer.

## Preuves

- **Banc neuf `petitsecrans`** : 155 vérifications, 0 échec. Sur la base : 40 échecs, tous dans les passes allumées ; passes coupées vertes des deux côtés. La zone 7 est jouée avec le vrai `Zone7` allumé.
- **Mutants** (`petitsecrans-banc/mutants.sh`) : 14 sur 14 attrapés, au moins un par correctif.
- **Typecheck** contre la base : 28 / 1 des deux côtés, 0 require inconnu, aucune différence.
- **Bancs voisins** (40, reçus `.lancements-bancs/20261222-211846-0b17dc0d`) : 36 verts, 4 rouges, **aucun nouveau**. `l801` (3 échecs), `lockplus5` (33), `p1boutique` (3) et `adminprod` (8) donnent exactement les mêmes lignes d'échec sur la base (`.lancements-bancs/20261222-215930-e163f6cf`).

## Ce que le banc ne prouve pas

- Index : le faux Roblox ne met rien en page ; la hauteur du contenu y est posée à la main. Qu'on atteigne au doigt la dernière carte reste à voir.
- GIVE : deux lignes de 8 px demandent 16 px ; calcul 20,9 px à 844 × 390, 16,5 px à 667. Le rendu réel de Roblox n'est pas mesuré.
- **Coût au téléphone de la 3D : pas mesuré.** Par construction : un seul modèle, copié une fois par vol, aucun travail par image, vidé quand l'écran s'éteint. Sur 60 modèles relevés dans le DEV (dossier `_Catalogue_v2`), 3 à 11 pièces.

Risque pour le joueur : faible ; ni prix, ni sauvegarde, ni achat Robux ne changent. L-801 envoie une demande que le serveur refusait déjà. Seul un humain peut juger : le cadrage de l'objet en 3D, le rythme du clignotement, la lisibilité des noms de GIVE. Aucune fiche T- proposée.

## Incident : fichiers temporaires d'autres agents

Je n'ai pas suivi « dossier temporaire à ton nom » : j'ai travaillé à la racine du scratchpad commun `C:/Users/ironi/AppData/Local/Temp/claude/s/768745428082/scratchpad`.

- `A` existait déjà (créé à 18:27) : j'ai extrait le `src` d'`e163f6cf` par-dessus vers 20:58. Un autre agent l'a réécrit à 21:00.
- `B` : j'ai extrait dedans, puis fait `rm -rf` à 21:16 sans vérifier s'il était à quelqu'un. Contenu d'avant inconnu, perdu.
- `tc` effacé et refait par le typecheck ; `edit2.py`, `tc.txt` et `lancement.txt`, plus anciens que ce lot, écrasés.

**À faire** : un agent de ce scratchpad qui compare avec `A`, `B` ou `tc` depuis 20:55 doit refaire ses copies et son typecheck. Le dépôt et les worktrees ne sont pas touchés. Mes propres comparaisons ont été refaites sur une base propre, dans un dossier à part ; ce sont celles de ce rapport.
