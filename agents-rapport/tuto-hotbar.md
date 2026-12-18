# Tuto : barre du bas en zone safe (TutoHotbarOnSafe, Cantin 18/12)

Statut : **Codé · Vérifié auto** (banc neuf vert, mutants rouges, bancs du tuto identiques à la base, typecheck A/B sans nouvelle erreur). Validé humainement : non (à observer en jouant au DEV, aucune fiche : changement ordinaire du tuto).

Base : `1fc651df`. Rien poussé.

## Ce qui change (interrupteur `TutoHotbarOnSafe = true` / `TutoHotbarOnSafeDev = true`, fin de `Config/Features`)

- **Barre du bas** : dans le tuto v7, cachée comme avant jusqu'à ce que l'objet du premier braquage soit rangé en zone safe (étape 4, plus porté, indice serveur `PlaceFloorItem`). À ce moment, elle apparaît et reste montrée jusqu'à la fin du tuto (`TutorialV4.V7SafeBar`, mémorisé dans `V7S.SafeBarSeen`, remis à zéro à l'étape 0). Reprise de session : montrée d'office à partir de l'étape 5.
- **Batte cachée** : nouveau masque `"v7safe"` de `HudMask` : mêmes écrans cachés que le masque v7, sauf `UI_Hotbar`, et la case `Slot_Bat` cachée par `HideParts` (`Config/Tutorial.V7.SafeBar.HideSlots`). La case de l'objet et celle de l'outil de casse restent visibles.
- **Apparition** : la même qu'à la fin du tuto aujourd'hui (le masque rend `Enabled` à la barre ; `HotbarController` n'a pas d'animation d'apparition propre). `HotbarController` et `HudMask` non modifiés.
- **Consignes dans sa boutique** : plus de mise en main automatique de l'objet sous antivol quand sa case est à l'écran. Nouvelle consigne `CLICK YOUR ITEM BELOW` (PC) / `TAP YOUR ITEM BELOW` (téléphone) / `PRESS {key} FOR YOUR ITEM` (manette), flèche du tuto (système existant, `Gui = "Item"`) sur la case de l'objet ; une fois en main (mode pose), `PLACE IT ON THE FLOOR` comme avant, puis la suite inchangée (WAIT n SECONDS, TAKE YOUR ITEM…). Coche et tic entre chaque consigne (`Order.SelectItem = 6.5`, entre GoToShop et PlaceFloor).
- Sécurité anti-blocage : case de l'objet absente de l'écran (barre pas encore montrée, plus de 6 objets…) : l'ancienne mise en main automatique et `PLACE IT ON THE FLOOR`.
- Avant la zone safe, rien ne change : `v7` / `v7bar` (barre montrée seulement quand une case est éclairée, ex. BREAK THE WINDOW sans l'outil en main ; la batte n'y est pas cachée, comme aujourd'hui).
- Coupé : exactement comme avant (masque v7/v7bar, mise en main automatique, PLACE IT ON THE FLOOR).

Fichiers : `src/shared/Config/Features.luau`, `src/shared/Config/Tutorial.luau` (`V7.TapItem`, `V7.SafeBar`, `Order.SelectItem`), `src/shared/TutorialV4.luau` (`ctx.tapItem`, `v7Bring`, `V7SafeBar`), `src/client/Controllers/TutorialV4Controller.luau` (interrupteur, masque `v7safe`, mise en main, `hotbarTargets` appelé avant la mise en main), `tools/ironix/bancs/tutohotbar-banc/` (neuf), `tools/ironix/bancs/tutov7-banc/pure.luau` (un contrôle de source mis à jour sur la nouvelle ligne du masque).

## Vérifié automatiquement

- **Banc neuf `tutohotbar`** (`bash tools/ironix/bancs/tutohotbar-banc/run.sh <dépôt>`, pas encore inscrit au lanceur) : 78 vérifications, 0 échec ; passe on 40, passe coupée 38. Couvre : barre cachée étapes 1 à 3 et en courant (objet porté), montrée à l'entrée en zone safe avec l'objet rangé, gardée ensuite, jamais à l'étape 0 ; seule `Slot_Bat` cachée ; CLICK/TAP/PRESS avec flèche sur la case, puis PLACE IT ON THE FLOOR en mode pose, suite inchangée ; ordre des coches ; coupé = consigne d'avant ; branchements du contrôleur.
- **Mutants** (copie de `src`) : condition « objet porté » retirée → 2 échecs ; consigne de la case retirée → 8 ; ordre SelectItem après PlaceFloor → 4. Tous rouges.
- **Bancs voisins** : tutov7, tutov5, tutov4, tutodefend, tutoaudit, tutoguard, tutogift, tutoguide rouges **à l'identique de la base** (listes d'échecs comparées ligne à ligne ; échecs anciens : contrôles « X = false en PROD » dépassés depuis DEV = PROD). tutov7 avait un échec de plus (contrôle littéral de la ligne du masque) : banc mis à jour, retour à l'identique. tutoarrows, tutonight, tutotelemetry, t2tuto/preuves1-tuto : verts.
- **Typecheck A/B** : A et B ancien solveur 28, nouveau 1 (Audio61.luau connu), require inconnus 0, aucune différence.

## Supposé, non vérifié

- Le masque `HideParts` cache `Slot_Bat` aussi sur la mise en page téléphone (il cherche par nom dans tout `UI_Hotbar`, rafraîchi en continu) : logique lue dans `HudMask`, pas joué.
- Une case cachée dans la barre peut décaler visuellement les cases suivantes (UIListLayout) ; le numéro de touche reste celui de la case. À regarder en jouant.
- Manette : `{key}` = la touche « case suivante » (R1), comme l'ancienne consigne SELECT YOUR ITEM.

## Parcours pour Cantin (DEV publié avec ce commit, environ 3 min, compte secondaire en profil neuf)

Préparation : un profil débutant qui commence le tuto.
1. Fais le premier braquage jusqu'à prendre l'objet : la barre du bas reste cachée.
2. Cours jusqu'à la zone safe avec l'objet : à l'entrée, la barre apparaît ; la batte n'y est pas, l'objet oui.
3. Entre dans ta boutique : consigne `CLICK YOUR ITEM BELOW` (téléphone : `TAP YOUR ITEM BELOW`) et la flèche sur la case de l'objet. Touche la case.
4. Consigne `PLACE IT ON THE FLOOR` : pose-le, puis la suite du tuto comme avant (attente, le récupérer, l'exposer…) ; la barre reste visible, batte toujours cachée, jusqu'à la fin du tuto.
Attendu : rien ne bloque, une seule flèche à la fois. Si ça ne plaît pas : `TutoHotbarOnSafe = false` (sans republier) remet l'ancien comportement.
