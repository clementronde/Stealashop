# Lot barrezone8 (23/12) : barre de zone v8 (L-1016)

**Statut** : Codé · Vérifié auto (9 bancs verts, typecheck 28 / 1 sans différence) · pas joué en jeu · pas en PROD.

## Ce qui change pour le joueur
- Sur le tapis, la barre montre sa vitesse devant celle à atteindre (« 1.2K / 3K SPEED »), sa tête qui avance avec la barre et le monument de la zone visée (Zone2 à Zone12).
- Zone atteinte : « ZONE 2 » et « OPEN! », tête au bout, monument de la zone ouverte, 4 s, puis la zone suivante.
- Hors du tapis, la barre disparaît. Seule l'arrivée dans une zone s'y montre encore (4 s).
- Sur PC : échelle 1,57 (1,27 dans le code d'avant, une fois la pose L-1005 faite). Téléphone 1, tablette 1,2, console 1,27 : inchangés.

## Première minute
Le tuto ne montre jamais cette barre, même sur le tapis (étape en cours = cachée, déjà avant ce lot). Rien ne change pour lui : interrupteurs à true des deux côtés.
Juste après le tuto, la petite barre permanente disparaît hors du tapis. C'était le point 2 de L-977 (retenir les nouveaux joueurs, 21/12) ; la demande de Clément du 23/12 le remplace. En DEV, la consigne d'après le tuto (`TutoAfterGuide`) envoie au tapis puis à la zone 2 ; en PROD elle est coupée, donc rien ne rappelle le but hors du tapis.

## Interrupteurs (Config/Features, lus toutes les 0,25 s)
- `NextZoneBarV8` / `…Dev` = true : vitesse, tête, monument, arrivée, taille sur PC.
- `NextZoneOffMatHidden` / `…Dev` = true : la barre seulement sur le tapis. À false : partout, comme le 22/12. Sans effet si `NextZoneAlways` est coupé.
- Coupés, ou ancien modèle : même résultat que le contrôleur d'avant, comparé pas à pas.

## Noms lus (place DEV, Edit, 23/12)
`BB_TreadmillGoal` 352 × 107 px ; `Panel.GoalRow` (`UIListLayout`, `RowScale`, `Current`, `Goal`) ; `Panel.Progress.PlayerHead` (`MinX` 0,1886, `MaxX` 0,9174) ; `Monuments.Zone2` à `Zone12` ; `BandOpen`. `BandNext` n'existe plus (déjà facultatif). `UI_HUD.NextZoneGoal` n'est pas posé dans la place : le code le copie du modèle. Contrat : 4 entrées facultatives ajoutées (`Panel.Current`, `Panel.GoalRow.RowScale`, `Panel.Progress.PlayerHead`, `Monuments`).

## V0 prises
- La tête et la barre glissent en 0,25 s (le temps entre deux passages) ; à la première apparition, elles sont déjà en place.
- Portrait raté ou pas prêt : pas de tête, nouvel essai après 5 s, puis 10, 20, 40, 60 s au plus, seulement pendant que la barre est à l'écran. La barre n'attend jamais.
- « 3K SPEED » est caché sous « OPEN! ». `UI_HUD` classe les ZIndex de tout l'écran (Global), le modèle ceux de ses enfants (Sibling) : l'ordre n'est donc pas garanti une fois la barre copiée dans le HUD.
- La pose du HUD par appareil (L-1005) n'est pas faite dans la place (pas de `PhonePosition` sur `BottomLeft`). Sans elle, la barre prend la largeur du bandeau d'achat, comme avant, mais jamais plus de 1,57 (sinon 1,73 à 1920 px : le bandeau a grandi).

## Preuves
- `barrezone8` (neuf) : 139 vérifications et 12 mutants rouges.
- `hudappareil`, section 7 ajoutée : aux 5 tailles du banc, plus PC 1366 × 768 et 1280 × 720, la barre ne recouvre aucun élément du HUD, avec les nombres les plus larges. Un mutant rouge. Cette mesure suppose la pose L-1005 faite.
- Bandeaux, alerte de vol, bloc POLICE, annonces, sondage : la barre se cache pendant qu'ils sont là (`hud2212`, sur le tapis aussi). `UI_Wanted` et les annonces façon chat passent par la même liste que le sondage, pas de cas à elles. L'écran du score de la colline (`UI_Hill`) n'est pas dans la place : pas vérifiable.
- `hud2212` : `NextZoneOffMatHidden` y est coupé, il garde la règle d'avant.
- Lancement `20261223-123343-37df45bf`, validé pour le commit 37df45bf : barrezone8, treadmillgoal, hud2212, hudappareil, bandeaux, panneaux1612, petitsecrans, dixminutes, bandeau2212 : 9 SUCCES.

## Coût
Hors du tapis : 4 passages par seconde, sans lire les autres écrans (avant : une quinzaine de lectures à chaque passage), ni portrait, ni glissement. Sur le tapis : 4 passages par seconde. Rien à chaque image.

## Pour Clément
- Grands nombres : largeurs relevées par TextService, donc `RowScale` 0,90 pour « 899Qa / 900Qa SPEED » et 0,94 pour « 59.9Qa / 60Qa SPEED » ; sa note disait 0,87 et 0,91. Le code mesure le vrai texte en jeu.
- Tout ouvert : la barre garde « ALL ZONES OPEN », « OPEN! » et le compte à rebours, sans monument.

## À regarder en jeu
Sur le tapis, PC puis téléphone : la tête posée sur la barre, « OPEN! » lisible sans texte dessous, puis la zone 3. Descendre : la barre part.
