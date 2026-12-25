# REVENGE à trois voleurs, départ de la disco, panneaux des magasins, sons de la casse (Clément 25/12)

Base `c0f0f2d6d`. Un commit par demande. Rien poussé, ni liaison ni place touchées, aucun Play.

| Demande | Statut | Commit | Interrupteur |
| --- | --- | --- | --- |
| A. L-1052, REVENGE | Codé · Vérifié auto, pas joué | `d42f27ee6` | neuf : `RevengeList = false`, `RevengeListDev = true` |
| B. Disco et contour de la météorite | Codé · Vérifié auto, pas joué | `aa3d1861f` | aucun (défauts sous des interrupteurs déjà là) |
| C. Panneaux des magasins | Codé · Vérifié auto, pas joué | `141c9401e` | l'attribut `ValuesOnly` du modèle de Clément |
| D. Sons de la casse | Codé · Vérifié auto, pas joué | `88d8ff62b` | la présence des sons, sous `LoadingBreak` |

## A. REVENGE jusqu'à trois voleurs
- La plus forte offre en $/s en grand, les deux suivantes dans `Panel/Others`. 18 s à deux ou trois, 12 s seul. Une quatrième attend, même plus forte.
- Chaque bouton n'envoie que le vol écrit à sa place (`onGetBack(place)`). Tant qu'une demande est en cours, les autres boutons n'envoient rien.
- Une place ne change jamais pendant un achat, ni moins d'une seconde après un toucher, ni sous un doigt posé.
- Livré, inventaire ou limite du jour : la ligne part, avec les autres vols du même voleur, celui qui attendait compris. Expiré : elle seule. Annulé, à refaire, occupé : elle reste.
- **Piège évité** : le grand panneau et les lignes ont les mêmes noms. Le prix du grand panneau est rangé dans `GetBackButton` : cherché comme avant, il pouvait s'écrire dans la bande, même éteinte. Le code ne prend plus jamais un élément de la bande pour un élément du panneau, interrupteur coupé compris.
- Coupé, bande absente ou incomplète : une offre après l'autre, 12 s chacune.

V0 :
1. Une place qui vient de changer d'offre ignore les touchers 0,5 s : un doigt déjà parti visait l'offre d'avant.
2. « ONE MOMENT... » d'une ligne s'écrit à la place du nom du voleur : son bouton de 74 px ne contient que le prix.
3. Les autres boutons ne répondent plus pendant un achat, mais gardent leur aspect (aucun visuel changé par le code).
4. Une offre qui entre remet le compte à 18 s ; quand il n'en reste qu'une, 12 s au plus.

`TopSpace` ne compte pas encore la bande (équipe des annonces) : elle est affichée quand `UI_Revenge/Panel/Others.Visible` est vrai.

## B. Disco et météorite
- La scène n'est construite que la soirée tombée (2 s), le ciel change à mi-chemin. Les deux se font à l'instant même, sans attendre le relevé d'une seconde.
- `EventThemeController` suit le décor dès qu'il arrive ou part.
- **Ajout à la note** : telle quelle, sa troisième correction créait un saut de saturation de 0,44 à la fin de la disco. Le serveur retire le décor juste après le thème, qui reprenait l'ancienne teinte pendant son fondu. Un thème qui s'en va garde maintenant sa lumière.
- Il reste un petit saut de moins de 0,12 quand le décor arrive, dans la première demi-seconde (0,21 à 1 s avant) : le serveur publie le décor jusqu'à 0,5 s après le thème.
- Météorite cassée : son `OutlineHighlight` est détruit.
- **Camion, coffre et fourgon ont le même défaut** (lu dans le code, pas vu en jeu, pas corrigé) : le serveur éteint leur contour à la casse, `ShelfBoxController` le rallume au tri suivant (0,25 s) s'il est parmi les 20 plus proches, à moins de 100 studs. Lignes : `TruckEventService.luau:1463`, `FortuneTowerService.luau:619`, `ArmoredVanService.luau:1347`. Même remède : le détruire.

## C. Panneaux des magasins
Avec `ValuesOnly` : le nombre seul, entrée en 0,20 s depuis son centre, sortie en fondu de 0,18 s. L'ancien magasin finit sa sortie à sa place pendant que le nouveau entre. Pendant le tuto, le panneau de loin écrit aussi le nombre seul, sans animation. Sans l'attribut : rien ne change.

V0 : le centre se calcule avec le `SizeOffset` du modèle (0,5 donne la formule de la note).

## D. Sons de la casse
Trois copies préparées dans `SoundService` avant la casse, préchargées à part. À son moment, un son absent, pas chargé ou en erreur ne joue pas. Dans tous ces cas, la casse et l'entrée dans le jeu tombent à la même image que sans son. SKIP : éteint en 0,1 s. Fin normale : le dernier son finit, puis les copies partent.

## Vérifié automatiquement
- Typecheck : 28 / 1, aucune différence avec la base. Je n'étais pas concerné par les dossiers effacés du scratchpad.
- Bancs neufs, inscrits dans le lanceur commun : `revengeliste2512` (101 contrôles), `revengeliste2512mut` (17 mutants, dont le mauvais vol et l'achat double), `disco2512` (38 et 6 mutants), `panneaudoux2512` (29 et 7), `sonscasse2512` (42 et 7).
- `ecransvol-banc/mutant.pl` : deux mutants visent maintenant les lignes neuves ; aucune attente changée.
- Voisins : 51 bancs lancés à 6 au plus, tous verts sur l'arbre `src` du commit `88d8ff62b`. Dossier `20261225-111806-88d8ff62` : 48 verts, 3 délais dépassés (machine chargée). Ces trois, `discovolcan`, `portee` et `braquee2512`, relancés seuls avec un délai de 1 800 s : verts, dossier `20261225-114119-88d8ff62`.

## Après la relecture (REVENGE)
- Une annulation, une reprise ou un délai compte comme un toucher : aucune ligne ne change pendant 1 s, le bouton garde l'offre et le prix d'avant.
- `RevengeBuy` est limité à 1 appel par seconde, l'excédent est jeté sans réponse. Un clic à moins de 1,2 s (V0) de la dernière demande est donc ignoré côté client, sans rien bloquer. Vaut aussi interrupteur coupé : le défaut existait déjà.
- Bande livrée visible, interrupteur coupé ou ligne incomplète : le code l'éteint. Écran détruit : une seule offre perdue.
- Banc : l'essai passe par le vrai `Net` et sa limite, et une partie « chaine » joue le vrai `RevengeService` (trois vols, bonne fenêtre, bon produit, bonne copie). Mutants ajoutés : `annule`, `tropvite`, `detruit`, `allumee`.

## Ce que Clément peut poser
- B : `tools/clement/meteorite_contour_noir_2026-12-25.luau`.
- C : `BB_StoreInfo` rhabillé, avec l'attribut `ValuesOnly` à vrai.
- D : `Loading_GlassHit1`, `Loading_GlassHit2`, `Loading_GlassBreak` dans `Assets/Sounds/UI`.
- A : rien de plus, la bande suffit.

## Risque pour le joueur et passage humain
- A : P0 si un bouton achetait le mauvais objet ; démontré faux par les bancs côté client, le serveur n'a pas changé. Les bancs ne démontrent pas la vraie fenêtre Roblox sur une ligne de la bande. Fiche possible, 5 min, à deux comptes au DEV :
  - Préparer : trois objets différents exposés dans la boutique.
  - Faire : l'autre compte en vole deux ou trois, puis toucher le bouton d'une petite ligne et acheter.
  - Observer : le prix de la fenêtre est celui de la ligne, l'objet reçu est celui de la ligne.
  - Problème si : un autre prix, un autre objet, ou deux fenêtres.
  - Limite : avec un seul voleur, la première copie retire ses autres lignes (une par jour entre deux joueurs) ; trois voleurs demandent quatre comptes.
- B, C, D : aucun risque de ce genre ; rendu et ressenti à regarder en jouant.

## Question
Pendant un achat, les autres boutons ne répondent plus mais ne changent pas d'aspect : Clément veut-il les griser ? (V0 : non.)
