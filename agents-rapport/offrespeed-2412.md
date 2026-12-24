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
- Le prix montré est **celui de Roblox**, comme dans la boutique et sur le bouton du tapis. Il est demandé dès la capture ; tant qu'il n'est pas arrivé, la carte écrit « Buy », puis le prix prend sa place. Les prix du tableau sont ceux de `Config/Monetization`.
- Un seul palier sans réponse de Roblox : pas d'offre cette fois, elle vient à la capture suivante.
- Sans offre, le conseil gratuit « Invite a friend » reste, comme aujourd'hui, ×64 compris.

## À poser par Clément, dans `UI_HelpInvite.Card` (absent de la place DEV, relue en Edit le 24/12)
- `SpeedButton` (bouton, **invisible**), avec `Price` (cadre) qui contient `Amount` et `F2R_Shadow_Amount` (textes).
- Sur `Price`, les attributs UDim2 `Place19`, `Place49`, `Place99`, `Place199`, `Place399`, `Place799`. Un attribut absent : le prix reste où il est posé. `PlaceBuy` est possible aussi, pour le mot « Buy ».
- `SpeedOffer` (Frame, **invisible**), avec `OfferIcon` (ImageLabel), `OfferTitle` et `OfferLine` (TextLabel). Le code n'écrit jamais `OfferTitle`.
- Le logo Robux de `Price` ne doit pas s'appeler `Icon` : ce nom est celui de l'image de la carte, que l'offre cache.
- Les six images `UI_Icon_GP_x2Training` à `UI_Icon_GP_x64Training` existent déjà.

En attendant : sans `SpeedButton`, la boutique Robux s'ouvre sur Gamepasses. Avec lui mais sans `SpeedOffer`, l'offre s'écrit dans `Message`. Le ContractChecker dit en orange ce qui manque (facultatif, jamais rouge).

## Essai de Cantin (dans Studio, 5 min)
1. **Préparer** : Play dans Studio, place DEV, tuto fini, Speed sous 15K. Pas dans le DEV publié : les achats Robux y sont coupés, donc aucune offre.
2. **Faire** : de jour, se faire attraper par un vigile de la zone 2. Relancer Play, se donner ×2 Speed (panneau Admin, Gamepass), se refaire attraper.
3. **Observer** : ×2 à 19, puis ×4 à 49 ; au clic, la fenêtre de Roblox montre le même palier et le même prix que la carte (achat de test, aucun Robux pris).
4. **Problème si** : un palier déjà possédé est proposé, le prix de Roblox n'est pas celui de la carte, ou « Buy » reste affiché.
5. **Déjà vérifié auto** : les six paliers, ×64, l'achat entre l'affichage et le clic, les replis.

## Choix faits
- **Essai gratuit de ×2 en cours** : il compte comme possédé, comme aujourd'hui. L'offre est donc ×4 (avant : aucune). Gardé par le chef code.
- Image d'un palier introuvable : l'icône reste vide, plutôt que celle d'un autre palier.

## Interrupteur coupé
Exactement l'offre ×2 d'avant : prix de la Config, aucune demande à Roblox, et ni l'ombre du prix, ni `SpeedOffer`, ni `Icon` ne sont touchés, même une fois posés par Clément.

## Preuves
- **Commits** `849a82fc`, `c6c07263`, puis après la relecture `d3d7c945` et `1d2abcc8`. `Validation : OUI pour l'arbre src 7158d91e… = commit 1d2abcc8 (10 SUCCES)`, dossier `.lancements-bancs/20261224-150939-1d2abcc8` : `offrespeed2412` (227), `offrespeed2412mut`, `retour2212` (442), `correctifsecrans`, `dixminutes`, `p1tuto`, `manette1812`, `l467offres`, `tierbtn`, `a312`.
- Verts avant la relecture seulement, pas relancés (ils ne jouent pas ce contrôleur) : `l821`, `l821tier`, `controle1612`, `lotl1612`, `publicationpaires`, `recicones`, `l1001`, dossier `.lancements-bancs/20261224-142443-849a82fc`.
- **Mutants** : 28 sur 28 rouges, dont deux Ids PROD inversés, le prix de la Config à la place de celui de Roblox, et l'ombre écrite interrupteur coupé.
- **Typecheck** : 28 / 1 avant comme après, aucune différence.
- `offrespeed2412` joue le vrai contrôleur, de la capture au clic : DEV et PROD avec le fichier tel quel, PROD allumée avec ses six Ids en dur. Le prix de Roblox y vient d'une fausse boutique, muette au premier appel comme la vraie : la vraie réponse de Roblox se voit à l'essai.
- **Attente changée exprès** dans `p1tuto` : le clic achète le palier gardé à l'affichage, au lieu de le recalculer (copie `pure.luau.avant-offrespeed2412`).
