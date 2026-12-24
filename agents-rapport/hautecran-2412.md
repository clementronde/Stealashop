# Tout en haut de l'écran, un seul bandeau à la fois ; cartes WANTED en fondu (24/12, L-1045, L-1042)

Statut : **Codé · Vérifié auto**, pas joué, rien poussé. `TopBannerOrder` et `WantedFade` : éteints en PROD, allumés au DEV. Coupés, tout est comme avant.

## Ce que voit le joueur
- **Entrée de zone** : tout en haut, à la place posée par Clément, avec l'emblème et la couleur de la zone (attributs `Icon_Zone<n>`, `Back_Zone<n>`). Elle grossit depuis son milieu (0 → 1,06 en 0,22 s, puis 1 en 0,12 s), reste 3 s, s'efface en 0,6 s. Les douze emblèmes sont chargés d'avance.
- **RUN!** : grossit jusqu'à 1,10 au lieu de 1,18 ; à la fin, bandeau et bords s'effacent en 0,3 s.
- **Ordre** : RUN!, annonce d'un admin, entrée de zone, fourgon, barre vers la zone suivante. La rangée des événements se cache pour les trois premiers et revient.
  - Annonce d'un admin pendant RUN! : elle attend la fin, puis se voit en entier.
  - Entrée de zone pendant RUN!, une annonce ou une autre carte du haut : perdue.
  - Barre : elle disparaît dès que quelque chose arrive en haut, puis redescend.
- **Alerte de vol pendant RUN!** : toujours visible, juste sous RUN!. Avant, les deux étaient l'une sur l'autre.
- **WANTED** : la croix 1,2 s ; la carte descend d'un quart de sa hauteur en s'effaçant (0,35 s) ; les autres glissent et celles du « +N » arrivent depuis leur milieu (0,25 s). Un voleur qui revient pendant la sortie retrouve une carte normale.
- **L-1042 (8) et (9)**, sous `TopBannerOrder` : une seule ligne d'admin, « Alex: » ; grande annonce « ALEX GOT », « GOLDEN BULL ». Restent (7), fichier du tuto, et (10), onglets : pas touchés.

## Écarts avec la note de Clément, et V0
1. **Entrée de zone coupée** par RUN!, l'alerte de vol, un objet ramené ou le chrono : elle s'éteint net, sans son fondu de 0,6 s. Un fondu laissait deux cartes l'une sur l'autre.
2. **Entrée de zone et WANTED** : WANTED déjà là, l'entrée est perdue ; l'entrée déjà là, WANTED attend sa fin (4,5 s au plus).
3. **Proposition d'achat à l'écran** quand on passe une arche : l'entrée attend qu'elle soit partie (0,6 s au plus).
4. **Annonce d'admin déjà affichée** quand RUN! arrive : cachée, et perdue si la poursuite dure plus qu'elle. Comme avant.
5. **Fourgon** : seul son rang est codé. S'il est rallumé, restent à faire son entrée, son fondu et sa place (`UI_EventBanner` est encore en bas à droite).
6. **WANTED sur PC** : sous la rangée des événements, qui la couvrait en partie.
7. `Peak` reste à 1,18 pour l'interrupteur coupé ; la nouvelle valeur est `RunBanner.TopPeak`, le fondu `RunBanner.FadeOut`.
8. Les cartes WANTED sont placées par le code, aux mêmes places que son `UIListLayout`, retiré de la copie du joueur seulement. L'écran de Clément ne change pas.

## Comment ça marche
- `UI/TopSpace` (la règle « jamais deux cartes ») dit aussi quel bandeau est à l'écran (`Banner`), et prévient dès qu'une carte du haut arrive ou part (`OnChange`).
- `UI/TopSlot` garde l'annonce d'un admin tant que RUN! est là. Une annonce retirée pendant qu'elle attend ne bloque plus la file (défaut déjà possible avant, pendant une entrée de zone).
- Fichiers pris en plus de la liste : `ChaseController` (la sortie de RUN! passe par `UiFeelController`), `TreadmillGoalController` (la barre), `EventBannerController` (le rang du fourgon), `TheftAlertController` (se replace tout de suite), `AdminAnnouncementController` (L-1042 (8)).

## Les quatre écrans à retirer
Rien n'est retiré. Aucun des quatre ne s'affiche aujourd'hui, ni au DEV ni en PROD (interrupteurs lus aussi dans la publication du 20/12, `47120c77`).

| Écran | Ce qui l'allume | DEV | PROD | Si on le supprime de la place |
|---|---|---|---|---|
| `UI_DiamondShop` (diamants) | Rien : aucun code ne l'ouvre. `DiamondBalance` y écrit seulement le solde, écran fermé | jamais vu | jamais vu | Aucun effet pour le joueur. Facultatif au contrat |
| `UI_FittingRoom` (cabine) | `DisguiseController`, si `FittingRoom` | éteint | éteint depuis le 10/12 | Aucun effet tant que `FittingRoom` est éteint. Rallumé sans lui : une liste grise du code. Facultatif au contrat |
| `UI_Disguise` (« Disguised ») | Le même interrupteur | éteint | éteint | Pareil : un texte gris du code si on rallume |
| `UI_Tutorial` (bulle et bouton SKIP) | `TutorialController`, si `TutorialV4` est coupé | caché, `TutorialV4` allumé | caché, `TutorialV4` allumé | **Exigé au contrat** : une ligne rouge du ContractChecker tant qu'il n'y passe pas en facultatif. Si on coupait `TutorialV4`, la bulle grise du code le remplacerait |

Les trois premiers peuvent partir. Pour `UI_Tutorial`, passer d'abord sa ligne du contrat en `Optional = true`.

## Lignes de contrat à ajouter (`Contract/UI.luau`)
- Dans `UI_ZoneBanner` :
  - `{ Path = "Banner.ZoneIcon", Class = "ImageLabel", Optional = true, Note = "pas d'emblème de zone (L-1045)" },`
  - `{ Path = "Banner.Band.Body.UIGradient", Class = "UIGradient", Optional = true, Note = "pas de couleur de zone (L-1045)" },`
  - en commentaire : attributs de `Banner` lus par `ZoneBannerController`, `Icon_Zone<n>` (texte `rbxassetid://…`) et `Back_Zone<n>` (ColorSequence), n de 1 à 12 ; sans `Icon_Zone1`, l'entrée d'avant.
- Dans `UI_Chase` : `{ Path = "RunBanner", Class = "GuiObject", Optional = true, Note = "RUN! ne compte pas dans l'ordre des bandeaux (L-1045)" },`
- `UI_Tutorial` : `Optional = true`, seulement si on supprime l'écran.

## Vérifié
- **Banc neuf `hautecran`** (1 881 contrôles) : vrais contrôleurs, écrans relevés dans la place DEV (lecture seule), 844 × 390 et 1920 × 1080.
  - 110 suites de deux cartes, dans les deux ordres, avec et sans la rangée, image par image.
  - Douze zones : nom, emblème, couleur, place, mouvement. Écran d'avant, interrupteur allumé : son entrée d'avant, sans erreur.
  - RUN! : fondu, repéré de nouveau pendant le fondu, capture pendant le fondu, objet ramené au même instant.
  - WANTED : deux cartes barrées à 0,2 s d'écart, retour pendant la sortie, « +1 » à 667 px.
- **Coupé** : 1 482 images du même parcours comparées au commit de base (`fcdc2197`), PC et téléphone : toutes les propriétés des onze écrans identiques.
- **`hautecranmut`** : 40 mutants, un par règle.
- Typecheck : 28 et 1, comme avant.
- Lancements, tous verts sur le commit `ff00651f` : `.lancements-bancs/20261224-192529-ff00651f` (15 SUCCES : `hautecran hautecranmut hautlibre eventtop eventtopmut fileannonces centreui bandeaux ecransvol ecransvolmut hudappareil wanted2212 barrezone8 boxcard adminannonce`) et `.lancements-bancs/20261224-193116-ff00651f` (16 SUCCES : `hud2212 hudmaskintent treadmillgoal dixminutes bandeau2212 fideliteui fidelitechase l851 pillsf2r adminv5 l880 poses2417 correctifsecrans a507 a237`).
- Puis `.lancements-bancs/20261224-193643-ff00651f` (15 SUCCES : `l898 l791 adminannounce rubanachats panneaux1612 petitssons sons1412 l816 l842 coteobjet a521 l794 tutosaut revenge2212 adminabuse`).
- Faux Roblox complétés, sans toucher à une attente : `eventtop` (l'entrée de zone y était allumée au repos ; `TopSpace` chargé), `ecransvol` (`CanvasGroup`).

## Bancs à jouer sur l'ensemble fusionné
Ils chargent au moins un de mes fichiers, pas joués ici :
`grandeannonce argentmanque a68 a77 a99 a120 a151 a217 a225 a250 a252 a263 a269 a276 a277 a278 a280 a281 a289 a295 a299 a301 a304 a306 a307 a308 a400 a406 a410 a414 a420 a421 a433 a472 a477 a481 a508 a515 adminannoncecoupe bouclierbase camion2312 carrynotlost centreuimut chargeprotege colline defenses f70c3 f70c4 f73c1 heistnotimer hud1612 l1001 l1112lock l605 l772 l786 l800 l801 l801b l824 lockbutton lockchase lockfor lockplus5 lockshoprange longlock lotl1612 nightroutes nuitgel offresuncoup p1tuto petitsecrans prime pvp2112 robrules safehide trouexpulsion upgclic verroupiege vigiles2212 vitreferme vitrepresentoir`

## Un banc rouge, exprès
`grandeannonce` : 9 attentes du nom d'avant (« Bob GOT », « Ana GOT », « got a fan GOT », « Cid GOT »), écrites maintenant en capitales au DEV (L-1042 (9)). Pas modifié.

## Vu en passant, d'avant ce travail
Ces cartes se couvrent encore, interrupteur allumé ou coupé : l'annonce à tout le serveur sur l'alerte de vol, sur WANTED et, au téléphone, sur le chrono du braquage ; le chrono sur WANTED et sur l'objet ramené, et sur l'alerte de vol sur PC.

## Risque
P2, visuel seulement. Rien n'est envoyé au serveur.

## À jouer (DEV, 3 min, au téléphone puis sur PC)
- **Préparer** : un boost d'admin en cours, pour avoir la rangée des événements.
- **Faire** : passer une arche ; braquer et se faire poursuivre jusqu'à la zone safe ; envoyer une annonce d'admin pendant la poursuite ; à deux, entrer dans une boutique et en sortir.
- **Observer** : un seul bandeau tout en haut, le bon emblème, la rangée qui revient, l'annonce après RUN!, la carte WANTED qui descend et s'efface.
- **Problème si** : deux cartes l'une sur l'autre, un bandeau sous les boutons de Roblox, ou une rangée qui ne revient pas.
