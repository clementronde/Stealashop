# Annonces du haut d'écran : version unique (25/12)

Remplace TOUT ce qui a été écrit avant sur l'entrée de zone, le haut d'écran, le glissement et les pastilles : `docs/claude/notes/2026-12-25_haut_ecran_braquage_transitions.md` (partie transitions), les points 2 et 5 du texte admin abuse, le point 3 du texte événements/disco. Restent valables : tremblement, PV de la météorite, boutique braquée.
Les écrans peuvent être posés avant ce code.

**1. Entrée de zone (`UI_ZoneBanner.Banner`)**
- `ZoneName.Look.Color` = attribut `Name_Zone<n>` (ColorSequence).
- `ZoneShadow` : même texte que `ZoneName`, `Visible = true`.
- **Couleurs (Clément, 25/12) : une valeur que le joueur n'a pas est rouge, l'autre reste verte.** Ton `recolor` le fait déjà, en direct, avec `AdvicePanel.Colors`. Il manque la règle de `StoreInfoNear` (plus d'orange sur les chiffres). Dans `recolor`, APRÈS le calcul de `worst`, avant d'écrire les couleurs :
```lua
damageLevel = if damageLevel == "Orange" then "Red" else damageLevel
speedLevel = if speedLevel == "Orange" then "Red" else speedLevel
```
  `worst` ne change pas : Easy = les deux chiffres verts ; Medium = il manque quelque chose, mais au moins la moitié de chaque ; Hard = moins de la moitié. « Easy » n'est donc jamais à côté d'un chiffre rouge.
- Visible après 0,25 s dans la zone, jamais deux fois la même en 10 s. Pas de file : la dernière gagne.

**2. Annonce d'événement (`UI_EventTop.StartEvent`)**
- `EventTitle` = `Looks.<Id>.AnnounceTitle`, sa couleur = dégradé `Announce` (pas `Title`, gardé pour les cartes). `TitleShadow` : même texte, même place et largeur, `Visible = true`.
- `ActionText` = attribut `Action`, `Visible = true`. `%d` = la zone.
- `BoostList` : bord gauche = attribut `BoostLeft` de `Looks.<Id>`, sur la même ligne ; n'écrire que « ×1.5 », sans le nom du boost ; largeur de chaque copie 54.
- Largeur du panneau = `AnnounceWidth`. Sans mutation, tout descend de 8 px.
- `AnnounceTime` 3 → 6 ; `AnnounceScale` à 1920 : 1,75 → 1,6.
- Trois annonces en plus : `Truck` (à la fin de la scène du camion), `Van`, `Vault` (`FortuneTower.Zone`). `Van` remplace alors `UI_EventBanner`.

**3. Après 6 s, une seule petite icône par événement, avec son temps dessous**
- Les textes s'effacent en 0,16 s ; l'emblème file en arc jusqu'à sa place en 0,55 s en rapetissant, petit rebond 0,18 s, puis le temps apparaît. Plus aucune carte en haut ensuite.
- Téléphone, depuis le coin bas droit : icône 36,5 px, centre à (−121 ; −58) ; temps dessous, 12 px. « Night in » passe au-dessus : `Config/Hud` `Night.OffsetX` −6 → −103, `OffsetY` 6 → −79.
- Ordinateur (1920 x 1080) : icône 57,7 px, centre à (−86 ; −148), temps dessous, au-dessus de « Night in » qui ne bouge pas.
- Les boosts du joueur se rangent à gauche, pas de 42,5 px, trois cases au plus puis « +N ». Écran de moins de 750 px de large, ou à encoche : garder 8 px avec la barre d'outils, sinon seulement l'événement et « +N ».
- Temps d'une heure ou plus : écrire court (« 1h »).
- Le bouton de saut est calculé (70 px, à 95 et 90 px du coin), pas mesuré en Play : lire `JumpButton.AbsolutePosition` et garder 8 px.

**4. Passer d'une annonce à l'autre (zone, événement, fourgon)**
- L'ancienne monte hors de l'écran : 0,28 s, Quad In. La nouvelle descend 0,12 s plus tard : 0,36 s, Back Out léger.
- Ce qui est dessous glisse en 0,22 s, Quad Out. Mouvements réduits : simple fondu de 0,15 s.
