# Film V29 : ease in / ease out et murs entre la caméra et l'objet (Cantin 18/12, retour de Clément)

Base `1102463e`. Commit `443ab5f6` (rien poussé). Statut : **Codé · Vérifié auto** (rendu à juger en jouant : Clément).

## Ce qui est fait

- **Interrupteur** `FilmEaseWalls = true` / `FilmEaseWallsDev = true` en fin de `Config/Features` (lu au départ de chaque
  crochetage V29 et de chaque film V29). Coupé = coupes sèches et murs visibles, exactement comme avant (passe `off`).
- **Module neuf** `src/client/Controllers/ShelfOpen/FilmEaseWalls.luau` ; branchements dans `ShelfOpen/CinemaV29Scene`
  et 3 retouches de `RevealController` (v22Land, begin, beginV29Pick).
- **Ease in** : 0,35 s Sine InOut de la caméra du joueur vers le plan du crochetage V29, ou du film quand il n'y a pas de
  crochetage (tuto, colis offerts). Après un crochetage, le film part du même plan : pas de fondu (Raccord.md).
  L'hôte écrit le mélange après chaque image du film ; le film avance à son heure.
- **Ease out** : à la fin normale du film, l'image garde le dernier plan puis glisse en 0,35 s vers la caméra du jeu.
  Le joueur reprend la main tout de suite. Même principe que le retour f70c4 : la caméra du jeu reçoit son propre CFrame
  avant de calculer (Camera − 1), le mélange s'écrit après elle et après CameraWallController (Camera + 3).
  `v22Land` ne repose plus la caméra d'avant quand ce retour tourne (`state.easeOut`). Arrêt, mort, départ ou erreur :
  coupe sèche comme avant. Nouvelle ouverture pendant le retour (`CinemaV29Scene.EndEase` dans `begin`), autre caméra
  scriptée, mort : le retour finit tout de suite.
- **Murs** : chaque image du crochetage, du film et du retour, ce qui coupe la vue entre la caméra montrée et le colis,
  puis l'objet (point visé sur l'axe, pied + 1,2, milieu de l'objet ; au retour, la tête du perso) est caché en local par
  `UI/LocalHide` (une clé par séance). Les murs, leurs décalques et leurs textures sont remis exactement à la fin, à
  l'annulation, à la mort, au départ et à la fin du retour.
  - Deux recherches : un rayon (≤ 6 pièces traversées par ligne, ≤ 18 rayons par image) et un test de segment contre les
    pièces visibles du magasin, mesurées une fois par séance.
  - Pourquoi le test de segment : lu dans la place DEV en lecture seule, **754 pièces visibles des magasins Z2 et 28 grands
    murs des Z4 ont CanQuery coupé**, invisibles pour un rayon.
  - Jamais cachés : perso, PNJ (Humanoid), scène du film (objet, colis), colis du rayon, dossiers `StoreSmash_*` (débris,
    ouvriers), pièces transparentes (≥ 0,5), pièces déjà cachées par un autre système.
  - Les meubles restent à Reveal/HideShelves : ceux qu'il reconnaît et ceux qu'il tient à chaque image (`Look`).
  - Au plus 40 pièces par séance. Aucune collision, aucun remote, rien côté serveur, map inchangée.
- **Non touchés** : `ShelfOpen/V29/*`, `V29Avant/*`, `StoreSmash*`, `StoreHeistService`, `Lockpick*`.

## Vérifié automatiquement

- Lancement `.lancements-bancs/20261218-091835-443ab5f6` : **Validation OUI pour l'arbre src 03d674c5 = commit
  443ab5f6**, 4 SUCCES.
  - filmease : 106 vérifications, 0 échec.
  - v29qte : 82 vérifications, 0 échec.
  - crochetfilm : 41 vérifications, 0 échec.
  - l953casse : 609 vérifications, 0 échec.
- **Banc neuf `filmease`** (vrais CinemaV29Scene, FilmEaseWalls, Rendu de Clément, HideShelves, LocalHide ; v22Land
  extraite) :
  - Courbe : 0,1464 au quart, 0,5 à mi-course.
  - Entrée : caméra du joueur à t = 0, 14,6 % du chemin à 0,0875 s, mi-chemin à 0,175 s, plan exact du film à 0,40 s,
    crochetage compris (champ de vision 70 → 44).
  - Durée 4,00 s, révélation 2,64 s, fin à la même image et mêmes sons aux mêmes instants que le film sans fondu.
  - Sortie : dernier plan gardé, puis mélange à mi-chemin à 0,175 s. La caméra du jeu repart de son propre CFrame, fin à
    0,375 s.
  - Murs (CanQuery coupé ou non) cachés, puis remis à 0, Transparency et collisions intacts. Remise vérifiée aussi à
    l'arrêt, sur nouvelle ouverture, sur une autre caméra scriptée, si la caméra n'est jamais rendue (0,5 s) et à la mort.
  - Jamais cachés : perso, vigile, débris, sol, vitre, objet, colis. Le meuble reste à HideShelves, une pièce déjà cachée
    ailleurs (0,4) reste intacte.
- **Passe off** : coupes sèches, aucun mur, aucun rayon, v22Land repose la caméra comme avant.
- **Mutants** (deux, rouges comme attendu) :
  - courbe linéaire : 2 échecs ;
  - PNJ non protégés : 2 échecs, le vigile est pris.
- **Typecheck A/B** : ancien solveur 27 / 27, nouveau 0 / 0, require inconnus 0.
- `l953film` (hors liste du brief) a les mêmes 25 rouges sur la base `1102463e` (attentes d'avant DEV = PROD, tutocoupe…).
  Rien n'y est dû à ce lot.

## Supposé, à voir en jouant (pas de fiche : visuel)

- **Pendant le fondu d'entrée**, le flou de profondeur du film (DepthOfField de Rendu, réglé sur la distance du film) peut
  flouter un peu le colis 0,35 s.
- **Au retour**, la scène du film est déjà retirée (comme aujourd'hui à la coupe) et les meubles de HideShelves
  reviennent en fondu pendant que la caméra glisse.
- **Mouvements réduits** : le fondu est gardé (V0).
- **Coût** : premier passage d'une séance = un parcours des pièces du magasin (~1 200 au plus en Z2), puis tests de boîtes
  par image. À regarder sur téléphone si un à-coup se voit au départ du film.
- **Ordre du moteur** : RenderStepped et BindToRenderStep ne sont pas prouvés par le banc (faux Roblox). Le code tient
  dans les deux ordres : le dernier plan est gardé tant que la caméra n'est pas rendue.

## Pour Clément (son Rendu, non modifié)

Aucune trajectoire de caméra n'est linéaire : distance, cadrage, champ de vision et montée de la révélation passent par
`ease` (smoothstep) et le balancement par un cosinus. Un seul mouvement peut paraître sec :

- `V29/Rendu.luau` l. 103 (`pose`) : `lift = 1.28*(1-sat(t/.32)^2)`, une courbe quadratique **en accélération seule**.
- Le point visé suit cette valeur (l. 330 : `target = origin + V(0, 1.22+.45*open+.47*sample.lift, 0)`).
- La caméra descend donc avec le colis en accélérant et s'arrête net à 0,32 s, suivie du petit rebond en sinus de la
  l. 104.
- À lui de dire s'il veut un ease out sur cette chute de caméra (ou découpler la caméra du `lift`).

## À faire par le chef

- Fusionner.
- Après fusion, `bash tools/ironix/bancs/lanceur/bancs.sh planifier filmease` : le banc est inscrit au lanceur (ligne
  1128), mais `planifier` ne lit que `/c/StealAShop`, qui n'a pas encore le script.
- Prévenir Clément pour le rendu (fondus, murs) et pour la remarque sur `lift`.
