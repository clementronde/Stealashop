# Boutique braquée, une carte par voleur (L-1050 points 1 et 5, note du 25/12 points 5, 6, 7 et 9)

Base `c0f0f2d6d`. Statut : **Codé · Vérifié auto**, pas vu en jeu : le nouvel écran n'existe pas encore dans la place, ses tailles sont supposées dans le banc. Rien poussé, aucune action dans Studio.

Interrupteur `RobbedCards` = true / true (affichage seul). Il faut aussi `RobbedOneDisplay` (déjà allumé), et `WantedList` pour les cartes. Le code reconnaît le nouvel écran à `UI_TheftAlert.Banner.TimerPlate` ; sans elle, ou coupé, comme cette nuit.

## Ce qui change, avec le nouvel écran
1. **Cartes** (`WantedController`) : 6 px sous le bandeau, qu'elles suivent, et seulement avec lui. Une par voleur, y compris le casseur resté à la porte, que `UI_Wanted` ne montrait pas. Sorti avec l'objet ou les mains vides : la carte part sans croix. Frappé : barrée. Le dernier frappé : l'alerte se ferme, sa carte barrée finit à la même place, puis REVENGE peut venir.
2. **Décompte** (`LockTrapController`) : « 12s » dans `TimerPlate.Timer`, plaque éteinte hors de Hunt. `UI_LockTrap` n'est jamais montré au propriétaire pendant Hunt.
3. **Ligne de l'enfermé** (point 7) : tout en haut si rien n'y est, sinon sous sa propre boutique braquée ou l'événement. `UI_LockTrap.Banner` si l'écran est posé, sinon la ligne de repli.
4. **Nom long** (point 9) : `MinTextSize` à 90 % de la hauteur de `PlayerName`, coupé « … ».
5. **Contrat** : `Banner.TimerPlate` et `Banner.TimerPlate.Timer`, facultatifs. `ThiefName`, `Arrow`, `Hint`, `ItemChip`, `Holding.ItemRate` l'étaient déjà.

## Ce que Clément peut poser, dans cet ordre
1. `UI_Wanted` (petites cartes) : sans risque tout de suite, l'ancien bandeau continue comme cette nuit.
2. `UI_TheftAlert` : `Banner` ancré en haut (`AnchorPoint` Y = 0), `TimerPlate` avec `Visible = false`, `Timer` en TextLabel. C'est lui qui allume le nouvel affichage. `UI_Wanted.List` ancrée en haut aussi.
3. `UI_LockTrap` quand il est prêt : un `Banner` enfant direct de l'écran, qui contient `Message`.

L'ordre inverse (bandeau d'abord, cartes d'aujourd'hui) marche aussi : vu au banc.
Pour le nom coupé, `PlayerName` doit garder un `UITextSizeConstraint`.

## V0
- Le casseur encore à la porte a une carte ; il la garde s'il ressort sur le pas de la porte (l'alerte l'annonce toujours).
- Une annonce à tout le serveur ou le chrono du braquage à la hauteur des cartes : les cartes passent dessous le temps qu'ils sont là.
- Un voleur en fuite avec l'objet, seul : le bandeau reste, sans carte ni nom. Il reste surligné.
- Les tailles du nouvel écran dans le banc : bas du bandeau à 47 px au téléphone et 92 sur ordinateur, cartes de 42 et 60 px.

## Limites
- **PROD** : `WantedList` y est coupé. Le nouvel écran y montrerait le bandeau et le décompte, sans aucun nom : allumer `WantedList` (et `WantedFade`) dans la même publication.
- Propriétaire poursuivi par un vigile : le masque de la poursuite (`Config/HeistFeel.ChaseMask`) cache `UI_Wanted`, pas le bandeau. Il ne lit donc plus qui le vole pendant RUN!, alors que `ThiefName` le disait. Remède possible : `UI_Wanted` dans `KeepScreens` (pas mon fichier).
- Verrou posé sur quelqu'un entré sans casse, donc sans alerte : ni ligne ni décompte pour le propriétaire (demande suivie à la lettre).
- ITEM SECURED et l'offre d'achat croisent le bloc 0,2 à 0,4 s en entrant ou en partant, comme cette nuit avec l'ancien bandeau.

## Pour l'équipe L-1053 (je n'ai rien touché chez elle)
- `UI_Announce.Banner` (67 à 111 px sur ordinateur) passe sur le bandeau d'alerte pendant 3 s : c'était déjà le cas cette nuit.
- Le bandeau change de place d'un coup, les cartes aussi. Si l'équipe le fait glisser par `Position`, les cartes suivent seules (signal `AbsolutePosition`).
- `TopSpace.CARDS` ne connaît pas `UI_LockTrap.Banner`.

## Risque et preuves
Affichage seul, P2 ; P1 si les noms manquaient. Aucune fiche de test : rien dans les catégories obligatoires.

Commits `6a1b80280` (code, contrat, banc) et `9d2671b3c` (banc) ; arbre `src` `010ffe19`, le même pour les deux lancements.
- `.lancements-bancs/20261225-112559-9d2671b3` : 12 SUCCES, `robbedcards2512` (670 vérifications), `robbedcards2512mut` (32 mutants rouges), `ecransvol`, `wanted2212`, `hautecran`, `hautlibre`, `barrezone9`, `verroupiege`, `duel2412`, `scenes2412`, `lockchase`, `l898`. `braquee2512` y a dépassé 600 s (machine chargée).
- `.lancements-bancs/20261225-113936-9d2671b3` : `braquee2512` SUCCES. **`a312` ROUGE, un seul contrôle** : il compare le contrat à une liste figée et voit mes deux lignes facultatives en plus (`Banner.TimerPlate`, `Banner.TimerPlate.Timer`), rien de perdu. L'attente change exprès ; banc pas modifié, à mettre à jour par le chef (`tools/ironix/bancs/notes/bancs-rouges-2212/a312.pl`).
- Typecheck : 28 / 1 des deux côtés.

Ce que `robbedcards2512` montre, téléphone et ordinateur, image par image :
- un, trois et cinq voleurs, les 36 ordres d'entrée et de sortie, chaque fin (vide, objet, frappé) : une carte chacun, 6 px sous le bandeau, aucune l'une sur l'autre, croix seulement sur un frappé ;
- décompte juste pendant 15 s, `UI_LockTrap` jamais montré, écran de duel, ligne de l'enfermé ;
- le bloc avec neuf autres cartes du haut, dans les deux ordres ;
- les vrais services : casseur à la porte, vols, coups, retour une minute après ;
- écran d'avant, et nouvel écran avec l'interrupteur coupé : 3 180 images identiques à cette nuit, chaque fois ;
- vrai ContractChecker : aucune ligne rouge sur l'ancien et le nouvel écran, une sur un écran abîmé. Les lignes orange changent (éléments facultatifs absents).

Un défaut d'avant corrigé au passage, avec le nouvel écran seulement : une carte qui s'élargissait pendant que sa voisine glissait la recouvrait 0,1 s.

Pas démontré : le rendu, la fluidité, un vrai téléphone, les vraies tailles du nouvel écran.

À regarder en jouant, une fois l'écran posé, à trois : casser une porte, entrer, verrouiller, frapper l'un des deux voleurs.

Un premier typecheck, vers 10 h 55, a été faussé par l'effacement des dossiers communs `scratchpad/A` et `B` ; refait dans mon dossier.
