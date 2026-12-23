# Objet convoité : le feu sort du chiffre (L-1007, visuel du 23/12), lot convoite2

Statut : `Codé`, `Vérifié auto`. Commit de code b2e0910f, base c9476eb3. Reste le rendu, à juger par Clément une fois ses modèles posés.

## Ce qui change pour le joueur

Rien aujourd'hui : les modèles FX_Coveted et les textes ne sont pas dans la place (lu en Edit dans le DEV le 23/12). Une fois posés, sous l'interrupteur existant `CovetedItems` (DEV seul), sans interrupteur neuf :

- le feu est au-dessus du point de l'étiquette, à la hauteur demandée, toujours droit ; il suit le flottement, le tour à l'encaissement et l'objet penché en main ;
- le texte montre « x3 » (le vrai nombre) dans `StolenLabel` et `StolenFront`, aux couleurs du palier ;
- au plus 4 feux à la fois, les plus proches de la caméra ; les autres objets gardent le texte seul.

## Noms lus (CovetedFxController)

- Sur un Attachment enfant direct de `Root` : `SurEtiquette` (booléen) et `Hauteur` (studs) ; ou `CoteObjet` (studs, signé) et `HauteurObjet` (0 à 1). Sans attribut : autour du centre de l'objet, comme avant.
- Sur le modèle FX_Coveted : `TexteHaut`, `TexteMilieu`, `TexteBas`, `TexteContour` (Color3), `Grandeur` (nombre, facultatif). `ReferenceSize` reste lu s'il existe ; Clément ne le met pas.
- Dans l'étiquette : Folder `Convoite`, `StolenLabel`, `StolenFront`, UIGradient `Degrade`, son UIStroke, un UIScale dans StolenLabel.

## V0 prises

- `Hauteur` est multipliée par l'agrandissement de l'étiquette. Elle grandit avec le poids (×2,4 à 134 kg, ×6,7 à 1 000 kg) : sans ça, le feu resterait sous le chiffre.
- `SurEtiquette` : la position de l'Attachment dans Root ne compte pas, seulement `Hauteur` et sa rotation.
- `CoteObjet` : positif d'un côté, négatif de l'autre, la valeur est l'écart avec le bord de la boîte de l'objet. Dès Peu commun, la boîte d'un objet exposé compte aussi le volume du halo (0,3 stud de plus de chaque côté).
- `TexteMilieu` est au milieu du dégradé (0,5).
- Tout ce qui est dans `Convoite` est montré et caché avec le chiffre (un Folder n'a pas de Visible) : « STOLEN » ne reste pas sur un objet jamais volé.
- Un objet prend la place d'un feu allumé seulement s'il est plus proche d'1 stud (`Coveted.FireSwapMargin`) : sinon le flottement ferait clignoter deux objets voisins.
- Étiquette éteinte (objet en main sous antivol) : pas de feu.
- `StolenLabel` sans `StolenFront` : « STOLEN x3 », comme avant.

## Coût téléphone

4 effets au plus, soit 28 particules au pire (7 par objet, chiffre de Clément) ; avant, aucune limite. Tri 4 fois par seconde, seulement sur les objets à 3 vols ou plus. Par image : rien pour un objet qui flotte ; seulement si sa pièce porteuse tourne (encaissement, Spin_, Wave_), et pour 4 objets au plus.

## Réponse à Clément (vérifiée dans le code, prête à coller)

> **L-1007 : tu peux poser.** `SurEtiquette` est dans le contrôleur, ton script ne refusera plus. Tes quatre points sont repris, plus ta limite de 4 feux, les plus proches.
>
> **Le compteur ne change pas.** Il suit l'objet quand un joueur le vole. Il n'y a pas d'échange d'objets entre joueurs dans le jeu ; les cadeaux Robux donnent un achat de la boutique, jamais un objet de l'inventaire. Une copie rachetée après un vol repart à 0. La renaissance est éteinte aujourd'hui ; si on la rallume, un objet gardé garde son nombre.
>
> **À savoir avant la pose** :
> 1. Mets `Hauteur` sur l'Attachment, pour une étiquette à sa taille normale. L'étiquette grandit avec le poids de l'objet : le feu monte avec elle, mais ne grossit pas, comme tu l'as demandé. Sur un objet de 134 kg, le chiffre est 2,4 fois plus grand et le feu garde sa taille. Regarde un objet lourd et dis-nous si ça te va.
> 2. `BB_Carry` a une partie en pixels (61 px de haut) : de loin, son texte monte et le feu paraît trop bas. Il tombe juste sur `BB_Item`. Si ça se voit sur un objet porté, une taille en Scale seule le règle.
> 3. Livre `StolenLabel` caché. Tout ce que tu ranges dans « Convoite » est montré et caché avec lui.
> 4. Chaque effet doit être un Attachment directement sous `Root` ; le reste n'est pas copié.

Où c'est dans le code : vol, `PvPService.deposit` (`Coveted = entry.Coveted`) ; copie rachetée, `RevengeService.grant` (champ absent) ; renaissance, `RebirthService.commit` (l'objet gardé est repris tel quel), `Rebirth = false` et `RebirthBT = false` ; cadeaux, `GiftService` (consommables et gamepasses). Aucun service d'échange.

## Hors de mes fichiers

Une ligne dans `Contract/Attributes.luau` (liste `Read`, `SurEtiquette`). Documentation seulement : le ContractChecker ne la vérifie pas.

`Contract/Models` : `Root` est maintenant attendue dans un modèle livré, facultative (orange si elle manque). Modèles absents : comme avant.

## Preuves

- **Banc `convoite`** : 312 vérifications, 0 échec, par le lanceur sur le commit b2e0910f. Passe neuve `feu` (40 vérifications, vrais CovetedFxController et ItemIdleController, positions en littéraux) : place du feu et des braises, flottement mesuré à chaque image, encaissement, pièce qui tourne, objet penché, texte, couleurs, 4 feux qui changent quand la caméra se déplace, modèles absents, porté puis exposé, VISUAL EFFECTS sur OFF, étiquette éteinte ou absente. 14 mutants neufs et les 28 d'avant, tous rouges sur la vérification attendue.
- Dans l'ancienne passe `client`, le faux BillboardGui reçoit `Enabled = true` (valeur par défaut de Roblox, absente du faux monde) ; cinq mutants client suivent les nouvelles lignes, mêmes vérifications attendues.
- **Bancs voisins** : `etiquettetaille`, `tenuinfos`, `loti`, `a436`, `l748`, `vitrepresentoir` SUCCES. `a312` rouge (1 échec), exactement le même sur la base c9476eb3 : les éléments `BoxCard` de `UI_Announce` ajoutés par L-1013 (080dbbdc) ne sont pas dans son attente. La ligne « Validation » du lanceur dit donc NON à cause de lui ; il est à mettre à jour côté L-1013.
- **Typecheck A/B** : 28 / 1 des deux côtés, aucune différence.

## Pas vérifié

- Le rendu réel : aucun modèle ni texte posé, aucun Play.
- La taille réelle du texte et du feu l'un par rapport à l'autre, surtout sur un objet lourd ou porté.

## À regarder en jeu, après la pose (DEV)

Un objet à 3 vols : le feu sort du chiffre, bouge avec l'objet, et l'objet reste visible. Puis le même objet porté, et un objet lourd.
