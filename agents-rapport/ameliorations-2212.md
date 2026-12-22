# L-1001 : écran Améliorations à la planche de Clément (22/12)

Statut : Codé, vérifié auto. Pas de Studio, pas de Play, pas de push. Base dad05bb7, code a5bfbb3c (arbre src 233da669).

## Fait

- Icônes (sans interrupteur) : Door Breaker, Reinforced Door, Door Repair, Lock (`Config/SkillTree`).
- `UpgradesBoardLook` / `…Dev` = true (nouveau) : lignes d'ATTACK violettes et de MONEY orange (couleur du `UIGradient` copiée des exemples de Clément au moment de l'affichage) ; noms en capitales ; « DOOR HP », « LOCK TIME » ; « OPENS AFTER DOOR HP LV 1 » ; prix sans « $ » ; textes courts de Luck Pick.
- `UpgradesBestTag` / `…Dev` = false ; `BestTag`, `BestTag.BestLabel`, `BestOutline` retirés du contrat ; deux lignes facultatives ajoutées (les deux `UIGradient` d'exemple).
- Prix, effets, achats, déblocages, ordre des lignes : inchangés. Les noms et textes partagés (autres écrans, messages serveur) ne changent pas : l'affichage change dans `UI_Upgrades` (et son repli) seulement.
- Écart à la consigne : « MORE UPGRADES COMING SOON » dépendait de l'interrupteur de BEST et serait parti avec lui. Il est maintenant montré sans interrupteur (moins de 4 lignes), comme aujourd'hui.

## V0

- Luck Pick : « Locked → Open », « Open → Big zone », « Big zone → Bigger », « Bigger → Huge », « Huge → Max zone », puis « Max zone ».
- « LUCK PICK » (nom choisi par Cantin le 17/12) à la place du « BOX LUCK » de la planche.
- Toutes les lignes en capitales, pas seulement les deux citées.

## Fichiers

`UpgradesListController`, `Config/SkillTree`, `Config/Features`, `Contract/UI`, `tools/ironix/bancs/l1001-banc/` (neuf). `UpgradeController` et `Config/Upgrades` : pas touchés (autre écran). Hors liste : `docs/claude/RESERVE-prochaines-MAJ.md` (une ligne BEST) et `l801b-banc` (« coming soon » reste montré quand BEST est coupé).

## Vérifications

- `l1001` : 203 vérifications, 0 échec (allumé, exemples absents, coupé). 16 mutants, tous rouges (4 icônes, couleur absente, couleurs croisées, BEST par le fichier, BEST par le code, « $ », nom de la porte, capitales, motif, Luck Pick, interrupteur ignoré, « coming soon » relié à BEST ; et couleur écrite dans l'exemple).
- Verts : l801b, upgclic, alertclic, fideliteui, ui1412, doorbreaker, shoplockbouton, recicones, chancesvraies.
- Rouges à l'identique de la base (tous sur le verrou ou l'inventaire) : l801 (3), lockplus5 (33), longlock (59), a61 (2), a84 (5), a85 (1).
- `sansv1cand` (hors lanceur) : déjà rouge sur la base (119), 120 ici : `UpgradesBestTagDev` éteint exprès.
- Typecheck A/B : 28 / 1 des deux côtés, 0 require inconnu, aucune différence.

## À faire par le chef

Inscrire `l1001` dans le lanceur (hors dépôt, pas modifié) : `"l1001:$REPO/tools/ironix/bancs/l1001-banc/run.sh:$REPO"`.
