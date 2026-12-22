# « WANTED » : les intrus présents dans ma boutique (Cantin 21/12, lancé le 22/12, lot G)

Base `a51521b2`, branche `worktree-agent-af73edf143086252b`, rien poussé. Interrupteurs `WantedList = false`, `WantedListDev = false`
tant que l'écran `UI_Wanted` manque : coupé, ni message ni écran touché.

## Fait

1. **Serveur** (`src/server/Services/WantedService.luau`, neuf). Cinq passages par seconde. Entre dans la liste : un autre joueur DANS
   la boutique (volume `Bounds`, étage compris) pendant que la fenêtre de vol est ouverte (attribut `StealOpen`, posé à la casse de
   la porte). Il y reste tant qu'il est dedans, même porte refaite ou verrouillée derrière lui. Il en sort dès qu'il n'est plus
   dedans : porte, vitre, éjecté, mort, déconnecté. `PvPService.IsInside` ajouté pour réutiliser sa détection.
2. **Réseau** : un seul remote, `Wanted(userId, name, inside, holding)`, au propriétaire seulement, un message par changement.
3. **Client** (`src/client/Controllers/WantedController.luau`, neuf) : une copie de `List.Template` par intrus ; à la sortie, croix
   en coup de tampon, puis la ligne part. Revenu avant : la croix s'enlève. Film d'ouverture : masqué par `HudMask` comme le reste
   du HUD, rendu à la fin avec les intrus du moment. Sans l'écran : rien.
4. **Contrat** : `UI_Wanted` facultatif dans `Contract/UI`.

## Amis et visiteurs

Le vol entre joueurs n'a aucune exception pour les amis : un ami entré après une casse est un intrus, il est donc WANTED. Quelqu'un
qui se trouve dedans sans casse n'est pas listé (V0) ; il l'est si la porte est cassée pendant qu'il est dedans.

## Avec l'alerte actuelle (`UI_TheftAlert`, inchangée)

- `UI_TheftAlert` = l'événement : bandeau, sirène, flèche, contour. Part à la casse, à l'entrée, à la prise d'un objet, et suit le
  voleur jusqu'à la fin du vol, même loin de la boutique.
- `UI_Wanted` = l'état de la boutique : qui est dedans. Sans son ni flèche. Le casseur resté devant la porte est dans l'alerte, pas
  dans la liste.
- Voleur sorti avec un objet : croix sur WANTED (il n'est plus dans la base), l'alerte continue. Les deux écrans sont donc
  visibles ensemble : ils ne doivent pas se recouvrir. Pendant une poursuite par un vigile et sous un film, WANTED est masqué ;
  l'alerte ne l'est jamais par la poursuite (`HeistFeel.NeverMask`).
- La refonte de l'alerte (Réserve, « Refaire l'UI quand on se fait braquer ») est à dessiner avec cet écran.

## V0 à confirmer

| Valeur | V0 | Raison |
| --- | --- | --- |
| Croix visible avant le départ de la ligne | 2,5 s | le temps de la lire |
| Tampon de la croix | de 1,8 fois sa taille à 1 en 0,18 s | effet « contrat signé » en attendant les valeurs de Clément |
| Sortie comptée | 2 studs hors du volume | pas de croix qui clignote sur le seuil |
| Rythme | 0,2 s | invisible à l'œil, peu de calcul |
| Sorti avec mon objet | croix quand même | mots de Cantin : « quand l'intrus est sorti de la base » |
| Nom | nom affiché (DisplayName) | comme les autres messages de vol |

## Preuves (vérifié auto, rien joué)

- Banc neuf `wanted2212` (vrais services et contrôleur ; écran simulé d'après le contrat) : 61 vérifications, 0 échec : allumé 44,
  coupé 9, 8 mutants tous rouges. Ajouté au tableau du lanceur : son script n'existe dans le dépôt principal qu'après la fusion.
- Voisins verts : pvp2112, vitresortie, verroupiege, alerttapis, publicationpaires, reseau2112. wanted2212, pvp2112 et l898 ont été
  relancés sur le commit final ; les autres datent du commit d'avant, qui ne diffère que par des types dans `WantedController`.
- **l898** rouge (3), mêmes échecs sur la base. Cause : le banc regarde l'alerte une image après la casse, alors que PvPService la
  revoit dix fois par seconde. Avec 0,15 s d'attente sur une copie de la base : 70 sur 70. Non corrigé ici (banc hors du lot) :
  `frame()` à remplacer par `advance(0.15)` après « porte d'Ada cassée par Bob », dans `l898-banc/tests.alert.luau`.
- **a312** rouge ancien : 2 échecs sur la base, 3 ici. Le troisième est à moi : `UI_Wanted` est absent de sa référence figée, comme
  `UI_LockTrap` et `UI_GiftPicker`. À ajouter à cette référence avec les deux autres.
- Typecheck : 28 / 1 des deux côtés, aucune erreur ajoutée.
- Pas prouvé : la vignette réelle, le rendu, le téléphone, la hauteur réelle de l'étage dans la place (même volume que le vol
  d'objets de l'étage, qui s'en sert déjà).

## Reste

1. Clément livre l'écran (demande ci-dessous). 2. `WantedList` et `WantedListDev` passent à `true`. 3. Cantin regarde en jeu à deux
comptes. Le remote `Wanted` est à ajouter à la section 9.4 du doc partagé.

## Demande à Clément, prête à coller dans la liaison (numéro à donner par le chef)

> **L-NNN | Clément | Écran `UI_Wanted` : les joueurs présents dans ma boutique (Cantin 21/12)**
>
> **But.** Quand des joueurs ont cassé ma porte et sont chez moi, je vois leur affiche « WANTED ». Quand l'un d'eux sort, une croix
> rouge façon « contrat signé » tombe sur son affiche, puis l'affiche s'en va.
>
> Référence visuelle : à créer par toi · Contrat : `Contract/UI`, `UI_Wanted` · Racine : `StarterGui/UI_Wanted` (ScreenGui, une
> seule), `Enabled = false` · Remplace : rien, `UI_TheftAlert` reste.
>
> | Nom exact | Classe | Au repos | Qui l'écrit |
> | --- | --- | --- | --- |
> | `List` | Frame ou ScrollingFrame, avec un UIListLayout trié par `LayoutOrder` | visible | toi |
> | `List.Template` | Frame (une affiche) | `Visible = false` | le code la copie, une par intrus (`Wanted_<id>`) |
> | `Template.Avatar` | ImageLabel, carré | image neutre | le code : portrait du joueur (150 × 150) |
> | `Template.PlayerName` | TextLabel, jusqu'à 20 caractères | texte d'exemple | le code : son nom |
> | `Template.Holding` | Frame ou ImageLabel : « il a un de mes objets » | `Visible = false` | le code : visible ou caché |
> | `Template.Cross` | ImageLabel : la croix rouge, par-dessus l'affiche | `Visible = false` | le code : visible à la sortie |
>
> Le reste (titre « WANTED », papier, clous, fond) est libre. Le code n'écrit rien d'autre que `Enabled`, le nom et le
> `LayoutOrder` des copies.
>
> **États** : personne chez moi (écran éteint) · un intrus · il porte mon objet (`Holding`) · il sort (`Cross`, avec ou sans
> `Holding`) · revenu avant la fin (croix enlevée) · cinq intrus à la fois, le maximum.
>
> **Croix** : une image à part, trait rouge à la main, fond transparent, `AnchorPoint` 0,5 / 0,5 et sans `UIScale` dedans (le code
> en pose un pour le tampon). Animation actuelle, à régler par toi : elle arrive à 1,8 fois sa taille et se pose en 0,18 s, reste
> 2,5 s, puis l'affiche part d'un coup. Donne tes durées, ta courbe, ta sortie et un son si tu en veux un.
>
> **Place** : visible en même temps que le bandeau `UI_TheftAlert` (et son bloc POLICE), donc jamais dessous ; rien d'important en
> haut de l'écran ; pas sur la barre d'objets, les colonnes de boutons, le joystick ni le bouton de saut.
> **Téléphone** : 844 × 390, cinq affiches lisibles sans couvrir le centre ; tailles en Scale avec `UIAspectRatioConstraint`. Aucun
> bouton dans cet écran.
>
> Actions : aucune · Décision ouverte : croix aussi pour celui qui sort avec mon objet (V0 : oui).
