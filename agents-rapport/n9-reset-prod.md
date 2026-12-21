# N9 : RESET d'un profil en PROD (Cantin 21/12)

Base 6cbd7d10. `ProdProfileReset` = **false** (PROD), `ProdProfileResetDev` = true. Rien poussé.

## Fait
- Même commande `ResetProfile`, même bouton RESET (fenêtre de confirmation du panneau). Allumé : admins de `Admin.UserIds` seulement (jamais le seul rang du groupe), mot tapé et nom de la cible revérifiés par le serveur, une seule commande à la fois par joueur, toujours au journal.
- Copie AVANT l'effacement : DataStore `ProfileBackup_<UserId>`, clé = date UTC (`20261221-183012`), contenu : à qui, par qui, quand, l'ancien profil entier. Copie ratée ou joueur parti pendant la copie : refus, rien n'est effacé.
- L'effacement se fait au départ du joueur, dans la dernière sauvegarde ; le profil neuf porte la clé de sa copie (`ResetBackup`) : une copie qui n'a pas servi n'est jamais rendue (pas d'objets en double).
- Gardés : reçus, gamepasses achetés et offerts, cadeaux en attente, dons à refaire, reçus retenus, bulles et boosts payés, tours de roue achetés, objets de la caisse exclusive, outil du pack de départ.
- Restauration : taper `RESTORE` au lieu de `RESET` dans la même fenêtre. Le profil du moment est copié avant ; les achats restent ceux d'aujourd'hui (une dette déjà livrée ou un objet exclusif volé depuis ne revient pas). Un 2e `RESTORE` annule le premier.
- Coupé : RESET d'avant et refus en PROD, exactement.

## V0 à dire à Cantin
- Une arme ou un trail en vente en Robux est gardé dès que le profil a au moins un reçu : le profil ne dit pas s'il a été payé en Robux ou en $ (garder un objet de trop plutôt qu'effacer un achat).
- Argent, vitesse et niveaux de tapis achetés partent avec la progression (rien ne les distingue) ; ils sont dans la copie. La fenêtre de confirmation le dit.
- Attente maximale de la copie, et de sa lecture : 10 s (`BACKUP_TIMEOUT`).
- Objet vendu au receleur entre la copie et l'effacement (quelques secondes) : pas rendu non plus par RESTORE (la règle ne distingue pas un vol d'une vente).
- Le joueur doit être sur le serveur de l'admin (reset et restauration).
- Sans accès aux sauvegardes (Studio sans API) : refus, la copie est impossible.

## Avant d'allumer en PROD
- Relecture profonde (sauvegardes), puis test de Cantin sur le DEV publié : RESET d'un compte secondaire, retour, RESTORE, retour.
- Creator Hub, droit à l'effacement : modèle de DataStore `ProfileBackup_{UserId}` (STANDARD) à déclarer.
- La copie garde l'UserId de l'admin dans la DataStore du joueur ; le journal durable, lui, ne nomme pas la cible (`RtbfKeysFix`, règle du 15/12).

## Corrections après la relecture profonde
1. Objet volé pendant la copie : au départ, les uid de la copie absents du profil sont notés (`ResetBackupGone`), dans la même sauvegarde que l'effacement, et retirés (objet, présentoir, coffre) au RESTORE. Vol encore en cours : l'objet est toujours dans le profil de la victime, il part avec lui et `PvPService.deposit` refuse le dépôt (objet absent du profil) ; RESTORE le rend une seule fois.
2. Copie sans réponse en 10 s : refus, rien d'effacé, nouvelle commande possible. Une réponse tardive n'écrit pas la copie et ne renvoie personne.
3. `WeeklyBoard.Robux` gardé avec sa semaine ; le reste de `WeeklyBoard` part (RESET) ou vient de la copie (RESTORE).
4. Reçu, cadeau ou dette d'achat livré entre la copie et le renvoi : refus. Au tout dernier moment (joueur déjà renvoyé) : profil gardé tel quel, dit à l'admin et au journal.
5. Journal en deux lignes : « resetting now », puis au départ « reset done », « restore done » ou « NOT changed (raison) ». La copie porte `Action` = RESET ou RESTORE.
6. `ProdProfileReset` PAS ajouté à `LiveFeatures.Hot` : le serveur et la fenêtre le lisent à l'action, mais le bouton RESET et son onglet sont montrés ou cachés à la construction du panneau (`AdminController.applyRules`). Il s'allume donc sans republier, au prochain serveur.

## Fichiers touchés hors du lot
`PanelV5.luau`, `AdminController.luau` (mot, nom de la cible, bouton), `Types/Profile.luau` (2 champs facultatifs), attentes DEV du banc `adminf2r` (copie `.avant-n9`).

## Preuves
- `prodreset` : 187 vérifications, 0 échec (dev 75, prod 78, PROD coupée 4, tout coupé 7, 17 mutants tous rouges, 6 lectures de source). Nouveaux : vol pendant la copie et au dernier instant, objet porté, copie et lecture sans réponse, réponse tardive, rang payé, achat et dette pendant la copie, échec au départ.
- `prodreset-banc/coupe.sh` : 210, 0 échec (fenêtre RESET d'avant, interrupteurs à false).
- Typecheck A/B : 30 / 2 des deux côtés, aucune différence.
- Voisins sur 8fba8b3f, verts : adminf2r, admin1612coupe, adminv5, adminv6, rtbf, a27, pc1712donneesprofilstore. Rouges avec exactement les mêmes échecs sur la base 6cbd7d10 : profils (9), a98 (1), adminjournal (4).
- Voisins sur f7cb8253 (avant les corrections, pas relancés) : 16 verts sur 25 ; l440, echecsilencieux, a08, pc1712donneesachats rouges comme sur la base.
- Non prouvé hors du jeu : le vrai dépôt de PvPService n'est pas joué dans le banc (simulé ; la condition de refus est lue dans le source) ; vrai DataStore ; lisibilité de la fenêtre à 4 lignes sur téléphone.

À inscrire au lanceur (hors dépôt, laissé au chef) :
`"prodreset:$REPO/tools/ironix/bancs/prodreset-banc/run.sh:$REPO"`
`"prodresetcoupe:$REPO/tools/ironix/bancs/prodreset-banc/coupe.sh:$REPO"`
