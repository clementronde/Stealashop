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
- Argent, vitesse et niveaux de tapis achetés partent avec la progression (rien ne les distingue) ; ils sont dans la copie.
- Le joueur doit être sur le serveur de l'admin (reset et restauration).
- Sans accès aux sauvegardes (Studio sans API) : refus, la copie est impossible.

## Avant d'allumer en PROD
- Relecture profonde (sauvegardes), puis test de Cantin sur le DEV publié : RESET d'un compte secondaire, retour, RESTORE, retour.
- Creator Hub, droit à l'effacement : modèle de DataStore `ProfileBackup_{UserId}` (STANDARD) à déclarer.
- La copie garde l'UserId de l'admin dans la DataStore du joueur ; le journal durable, lui, ne nomme pas la cible (`RtbfKeysFix`, règle du 15/12).

## Preuves
Banc `tools/ironix/bancs/prodreset-banc/run.sh` (vrais AdminService, DataService, ProfileStore) : voir le bas de ce fichier. À inscrire au lanceur (hors dépôt, laissé au chef) :
`"prodreset:$REPO/tools/ironix/bancs/prodreset-banc/run.sh:$REPO"`
