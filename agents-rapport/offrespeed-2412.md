# Offre de Speed à la capture : le palier suivant (L-977 point 7, 24/12)

Statut : **Codé · Vérifié auto**, pas joué, rien poussé. PROD : rien ne change (`SpeedOfferNextTier = false`, DEV seul).

## Ce que voit le joueur
Attrapé de jour en zone 2 sans la vitesse du panneau, une fois par séance :

| Il possède | L'offre | Prix |
| --- | --- | --- |
| rien | Get ×2 Speed! | 19 |
| ×2 | Get ×4 Speed! | 49 |
| ×4 | Get ×8 Speed! | 99 |
| ×8 | Get ×16 Speed! | 199 |
| ×16 | Get ×32 Speed! | 399 |
| ×32 | Get ×64 Speed! | 799 |
| ×64 | aucune offre, ni carte ni boutique | |

- Le bouton achète le palier **affiché**. Acheté entre-temps, ou devenu inutile : la carte se ferme, aucune fenêtre d'achat.
- Un seul palier sans réponse de Roblox : pas d'offre cette fois, elle vient à la capture suivante.
- Sans offre, le conseil gratuit « Invite a friend » reste, comme aujourd'hui, ×64 compris.

## À poser par Clément, dans `UI_HelpInvite.Card` (absent de la place DEV, relue en Edit le 24/12)
- `SpeedButton` (bouton, **invisible**), avec `Price` (cadre) qui contient `Amount` et `F2R_Shadow_Amount` (textes).
- Sur `Price`, les attributs UDim2 `Place19`, `Place49`, `Place99`, `Place199`, `Place399`, `Place799`. Un attribut absent : le prix reste où il est posé.
- `SpeedOffer` (Frame, **invisible**), avec `OfferIcon` (ImageLabel), `OfferTitle` et `OfferLine` (TextLabel). Le code n'écrit jamais `OfferTitle`.
- Le logo Robux de `Price` ne doit pas s'appeler `Icon` : ce nom est celui de l'image de la carte, que l'offre cache.
- Les six images `UI_Icon_GP_x2Training` à `UI_Icon_GP_x64Training` existent déjà.

En attendant : sans `SpeedButton`, la boutique Robux s'ouvre sur Gamepasses. Avec lui mais sans `SpeedOffer`, l'offre s'écrit dans `Message`. Le ContractChecker dit en orange ce qui manque (facultatif, jamais rouge).

## Essai de Cantin (dans Studio, 5 min)
1. **Préparer** : Play dans Studio, place DEV, tuto fini, Speed sous 15K. Pas dans le DEV publié : les achats Robux y sont coupés, donc aucune offre.
2. **Faire** : de jour, se faire attraper par un vigile de la zone 2. Relancer Play, se donner ×2 Speed (panneau Admin, Gamepass), se refaire attraper.
3. **Observer** : ×2 à 19, puis ×4 à 49 ; au clic, la fenêtre de Roblox montre le même palier et le même prix (achat de test, aucun Robux pris).
4. **Problème si** : un palier déjà possédé est proposé, ou le prix de Roblox n'est pas celui de la carte.
5. **Déjà vérifié auto** : les six paliers, ×64, l'achat entre l'affichage et le clic, les replis.

## Choix faits, à corriger si besoin
- **Essai gratuit de ×2 en cours** : il compte comme possédé, comme aujourd'hui. L'offre est donc ×4 (avant : aucune).
- Image d'un palier introuvable : l'icône reste vide, plutôt que celle d'un autre palier.

## Preuves
- **Commits** `849a82fc` (code, banc) et `c6c07263` (banc `a312`), même arbre `src`. `Validation : OUI pour l'arbre src 437e7a48… = commit c6c07263 (3 SUCCES)` : `offrespeed2412` 137, `retour2212` 442, `a312` 235, dossier `.lancements-bancs/20261224-143626-c6c07263`.
- **Bancs voisins**, 14 autres succès sur le même arbre, dossier `.lancements-bancs/20261224-142443-849a82fc` : `offrespeed2412mut`, `correctifsecrans`, `dixminutes`, `p1tuto`, `manette1812`, `l467offres`, `tierbtn`, `l821`, `l821tier`, `controle1612`, `lotl1612`, `publicationpaires`, `recicones`, `l1001`. Ce premier lancement dit NON à cause de deux bancs, repassés verts dans le second : `a312` (les 8 éléments neufs du contrat n'y étaient pas déclarés) et `retour2212` (délai dépassé, machine chargée).
- **Mutants** : 20 sur 20 rouges, au moins un par règle.
- **Typecheck** : 28 / 1 avant comme après, aucune différence.
- `offrespeed2412` joue le vrai contrôleur, de la capture au clic, avec `Config/Features` tel quel : allumé dans le jeu DEV, coupé dans le jeu PROD. Le DEV publié et le jeu TEST ne proposent rien.
- **Attente changée exprès** dans `p1tuto` : le clic achète le palier gardé à l'affichage, au lieu de le recalculer (copie `pure.luau.avant-offrespeed2412`).
